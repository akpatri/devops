# `kubectl` Operations: How They Work Internally

A visual, command-by-command guide to Kubernetes operations.

This document explains **what each `kubectl` operation does, which Kubernetes components participate, how requests move through the system, what important options change, and what to expect from the result**. It is not intended to be a shell-execution tutorial.

The command names and syntax are based on the official Kubernetes `kubectl` command reference. Exact subcommands and flags can differ between `kubectl` releases and cluster versions. Always check the reference matching the client version in use.

---

## Contents

1. [The mental model: kubectl is an API client](#1-the-mental-model-kubectl-is-an-api-client)
2. [How a command reaches the cluster](#2-how-a-command-reaches-the-cluster)
3. [Command grammar and common options](#3-command-grammar-and-common-options)
4. [Discovering the Kubernetes API](#4-discovering-the-kubernetes-api)
5. [Reading and understanding resources](#5-reading-and-understanding-resources)
6. [Creating and changing resources](#6-creating-and-changing-resources)
7. [Removing resources](#7-removing-resources)
8. [Workload lifecycle and scaling](#8-workload-lifecycle-and-scaling)
9. [Scheduling and node maintenance](#9-scheduling-and-node-maintenance)
10. [Working with running containers](#10-working-with-running-containers)
11. [Networking commands: expose, port-forward, proxy](#11-networking-commands-expose-port-forward-proxy)
12. [Authorization and certificates](#12-authorization-and-certificates)
13. [Metrics and resource usage](#13-metrics-and-resource-usage)
14. [Configuration, plugins, completion and conversion](#14-configuration-plugins-completion-and-conversion)
15. [Waiting, events and troubleshooting](#15-waiting-events-and-troubleshooting)
16. [All operations at a glance](#16-all-operations-at-a-glance)
17. [Official documentation](#17-official-documentation)

---

# 1. The mental model: kubectl is an API client

`kubectl` is not the Kubernetes cluster and it is not a container runtime. It is a client program that translates a user's request into Kubernetes API requests.

A Kubernetes cluster exposes an API through the **kube-apiserver**. The API server authenticates and authorizes requests, validates objects, applies admission controls, and reads or changes the cluster's persisted state. Controllers then observe that state and work to make the cluster match the desired configuration.

```mermaid
flowchart LR
    U["Operator / CI pipeline"] --> K["kubectl"]
    K -->|"HTTPS API requests"| API["kube-apiserver"]
    API --> AUTH["Authentication"]
    AUTH --> RBAC["Authorization"]
    RBAC --> ADM["Admission + validation"]
    ADM --> STORE[("etcd")]
    STORE --> API
    API --> K
    K --> U
    STORE -. "observed by" .-> CTRL["Controllers"]
    CTRL --> SCHED["Scheduler"]
    CTRL --> KLET["kubelet"]
    SCHED --> KLET
    KLET --> CRI["Container runtime"]
```

### The key separation

| Part | Responsibility |
|---|---|
| `kubectl` | Builds API requests, sends them, and formats responses. |
| API server | Front door to the Kubernetes API; enforces API access and object validation. |
| etcd | Durable backing store for Kubernetes API state. |
| Controllers | Reconcile observed state toward desired state. |
| Scheduler | Selects a node for Pods that have not yet been assigned one. |
| kubelet | Makes the Pods assigned to its node run and stay healthy. |
| Container runtime | Creates and runs containers through the CRI interface. |

**Important:** A successful `kubectl apply` means the API request was accepted. It does not necessarily mean the application is already running or ready. That later work is performed asynchronously by controllers, the scheduler, kubelets, and the runtime.

---

# 2. How a command reaches the cluster

## 2.1 Request path

For most commands, the request path follows the same broad pattern. The exact API verb and endpoint depend on the operation.

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant CLI as kubectl
    participant Config as kubeconfig / credentials
    participant API as API server
    participant Auth as AuthN + AuthZ
    participant Admit as Admission + validation
    participant DB as etcd

    User->>CLI: Run an operation
    CLI->>Config: Resolve context, cluster, user, namespace
    Config-->>CLI: API endpoint + credentials + TLS settings
    CLI->>API: HTTPS request
    API->>Auth: Authenticate identity
    Auth-->>API: Identity
    API->>Auth: Authorize verb/resource/scope
    Auth-->>API: Allow or deny
    API->>Admit: Validate / admission (write requests)
    Admit-->>API: Accept or reject
    API->>DB: Read or persist object state
    DB-->>API: Result
    API-->>CLI: API response
    CLI-->>User: Table, YAML, JSON, stream, or status
```

### What kubeconfig contributes

A context ties together:
- A **cluster** entry: API server address and certificate authority information.
- A **user** entry: authentication configuration or credentials.
- A **namespace**: default namespace for namespaced operations.

The default kubeconfig is normally `$HOME/.kube/config`. `--kubeconfig` selects one file; `KUBECONFIG` can specify a path list that is merged according to platform path rules.

```mermaid
flowchart TD
    C["kubectl command"] --> Q{"How is kubeconfig selected?"}
    Q -->|"--kubeconfig specified"| F1["Use that one file"]
    Q -->|"KUBECONFIG set"| F2["Load and merge configured files"]
    Q -->|"Neither set"| F3["Use $HOME/.kube/config"]
    F1 --> CTX["Resolve context"]
    F2 --> CTX
    F3 --> CTX
    CTX --> CL["Cluster endpoint + CA"]
    CTX --> US["User credentials / auth plugin"]
    CTX --> NS["Default namespace"]
    CL --> REQ["Construct authenticated API client"]
    US --> REQ
    NS --> REQ
```

### Authentication is not authorization

- **Authentication:** Who is making the request?
- **Authorization:** Is that identity allowed to perform this action on this resource?
- **Admission:** Should this otherwise-authorized object change be accepted under cluster policy?

A `Forbidden` response commonly means the request reached the API server but authorization denied it. A connection timeout or TLS error happens earlier in the path.

---

# 3. Command grammar and common options

General command shape:

```text
kubectl [global flags] COMMAND [TYPE] [NAME] [command flags]
```

- `COMMAND` is the operation, such as `get`, `apply`, `delete`, or `rollout`.
- `TYPE` is an API resource kind, such as `pods`, `deployments`, or `services`.
- `NAME` identifies a particular object.
- Flags change scope, output, behavior, or the API request.

Resource type aliases are discoverable from the API server. For example, `po` is commonly a short name for `pods`; the available aliases depend on API discovery.

## 3.1 Namespace and scope

```mermaid
flowchart TD
    CMD["kubectl command"] --> TYPE{"Resource scope?"}
    TYPE -->|"Namespaced resource"| NS{"Namespace supplied?"}
    NS -->|"Yes: -n / --namespace"| N1["Use requested namespace"]
    NS -->|"No"| N2["Use context's default namespace"]
    TYPE -->|"Cluster-scoped resource"| CL["Namespace does not apply"]
    N1 --> API["API request"]
    N2 --> API
    CL --> API
```

| Option | Meaning |
|---|---|
| `-n`, `--namespace` | Limit a namespaced request to one namespace. |
| `-A`, `--all-namespaces` | Query namespaced resources across namespaces, when supported by that command. |
| `-f`, `--filename` | Identify objects from a manifest file, directory, or supported URL. |
| `-k`, `--kustomize` | Build resources from a Kustomize directory. |
| `-l`, `--selector` | Select objects by labels. |
| `--context` | Use a particular kubeconfig context for the request. |
| `--kubeconfig` | Select the kubeconfig file. |
| `--as`, `--as-group` | Request identity impersonation, if the caller is authorized to impersonate. |

## 3.2 Output and execution behavior

| Option | Significance |
|---|---|
| `-o wide` | Adds useful columns to the default human-readable table. |
| `-o yaml`, `-o json` | Returns the object representation, including fields omitted from the default table. |
| `-o name` | Prints resource identifiers rather than full objects. |
| `-o jsonpath=...` | Extracts selected fields from the returned object. |
| `-w`, `--watch` | Watches for subsequent changes rather than only returning a snapshot. |
| `--dry-run=client` | Performs local processing without sending a write request to the API server. |
| `--dry-run=server` | Sends a dry-run request to the API server; admission and validation can run, but the change is not persisted. |
| `--field-manager` | Identifies the manager responsible for fields, particularly relevant to server-side apply and managed fields. |
| `--request-timeout` | Sets the timeout for an individual API request. |

A watch is not the same as repeatedly running a command. It uses the Kubernetes API watch mechanism to receive change notifications after an initial list or from a resource version.

---

# 4. Discovering the Kubernetes API

These commands discover what the API server supports. They are especially useful when working with different Kubernetes versions or clusters that install Custom Resource Definitions (CRDs).

## 4.1 `api-resources`

**What it is:** Lists the resource kinds served by the API server.

```text
kubectl api-resources
kubectl api-resources --namespaced=true
kubectl api-resources --api-group=apps
```

**How it works:** `kubectl` queries API discovery endpoints. The API server advertises resource kinds, API groups, versions, supported verbs, short names, and whether each resource is namespaced.

```mermaid
sequenceDiagram
    participant K as kubectl
    participant API as API server discovery
    K->>API: Request API group/version discovery
    API-->>K: Resource kinds + verbs + scope + short names
    K->>K: Filter and format discovered resources
    K-->>K: Display api-resources table
```

**Important options**
- `--namespaced=true|false`: separates namespace-scoped resources from cluster-scoped resources.
- `--api-group`: limits discovery results to one API group.
- `-o wide`: includes additional discovery information.
- `--verbs`: filters by supported API verbs on versions that expose the option.

**Why it matters:** `api-resources` reports what this cluster serves, not a universal list of every possible Kubernetes resource. A CRD installed by an operator can add new resource kinds.

## 4.2 `api-versions`

**What it is:** Lists API group/version combinations available from the API server.

```text
kubectl api-versions
```

Examples of group/version forms include `v1`, `apps/v1`, and `batch/v1`.

**How it works:** It uses API discovery to enumerate served versions. A listed version means the API server serves that group/version; it does not mean every resource kind exists in that group/version.

## 4.3 `explain`

**What it is:** Displays the schema documentation for an API resource and its fields.

```text
kubectl explain pods
kubectl explain pods.spec.containers
kubectl explain deployments --api-version=apps/v1
kubectl explain pods --recursive
```

**How it works:** `kubectl` obtains API schema information from the server's OpenAPI definitions and renders field descriptions, types, and structure.

```mermaid
flowchart LR
    K["kubectl explain"] --> DISC["API discovery"]
    DISC --> OPEN["OpenAPI schema"]
    OPEN --> FIELD["Find requested resource / field path"]
    FIELD --> OUT["Render field names, types, descriptions"]
```

**Important options**
- `--recursive`: expands nested fields.
- `--max-depth`: limits recursion depth where supported.
- `--api-version`: selects a particular API group/version.
- `-o`: chooses the supported schema output format.

**Use it to understand:** which fields exist, where they belong, and what data type or meaning the API assigns to them. It is schema documentation, not a report of a live object's current values.

## 4.4 `cluster-info`

**What it is:** Displays endpoint information for the Kubernetes control plane and selected cluster services.

```text
kubectl cluster-info
kubectl cluster-info dump
```

**How it works:** It queries cluster service and endpoint information through the API. The dump form gathers a broader diagnostic snapshot and can produce a large amount of data.

**Interpretation:** It is a connectivity and endpoint overview, not a complete health certification of every node, Pod, or application.

## 4.5 `version`

**What it is:** Reports client and server version information.

```text
kubectl version
kubectl version --client
```

**How it works:** `--client` reports the local executable's version without needing server access. Without that restriction, `kubectl` also contacts the API server to retrieve server version details.

**Why compare them:** `kubectl` and the cluster have compatibility expectations. A version mismatch can affect available flags, API behavior, and feature support.

---

# 5. Reading and understanding resources

## 5.1 `get` — retrieve object state

**What it is:** Retrieves one or more resources and prints a concise view or a chosen representation.

```text
kubectl get pods
kubectl get pod web -o yaml
kubectl get pods -l app=web -o wide
kubectl get pods -A
kubectl get pods -w
```

**How it works:** `kubectl` sends a list or get request to the API server. The server returns API objects. `kubectl` then formats those objects as a table, YAML, JSON, JSONPath, or another output form.

```mermaid
sequenceDiagram
    participant K as kubectl get
    participant API as API server
    participant ETCD as etcd
    K->>API: GET collection or named resource
    API->>ETCD: Read stored API objects
    ETCD-->>API: Object data
    API-->>K: API response
    K->>K: Apply output formatter
    K-->>K: Table / YAML / JSON / selected fields
```

**Important options**
- Resource name: requests one object; omitting it usually lists the collection.
- `-n` / `-A`: changes namespace scope.
- `-l`: filters by labels.
- `--field-selector`: filters by supported object fields.
- `-o`: controls the representation.
- `--sort-by`: sorts the displayed result by a field path.
- `-w`: continues watching for changes.
- `--chunk-size`: controls pagination for large lists.

**Key distinction:** the default table is a presentation view, not the full resource. Use YAML or JSON when inspecting fields that are not shown in the table.

## 5.2 `describe` — human-oriented diagnostic summary

**What it is:** Shows a detailed view of a resource, often including related information and recent events.

```text
kubectl describe pod web
kubectl describe node worker-1
kubectl describe deployment frontend
```

**How it works:** `kubectl` retrieves the target object and, depending on the resource and command behavior, gathers related data such as events or controller information. It formats these into a diagnostic report.

```mermaid
flowchart TD
    A["kubectl describe resource"] --> B["Resolve resource identity"]
    B --> C["Read target object"]
    C --> D["Gather related information"]
    D --> E["Events / conditions / references"]
    E --> F["Format diagnostic summary"]
```

**Important options**
- `-f`: identify the resource through a manifest.
- `-l`: describe resources selected by labels.
- `-A`: inspect across namespaces for namespaced resource types.
- `--show-events`: controls event display where supported.

**`get` versus `describe`:** `get` is optimized for concise state and machine-readable output. `describe` is optimized for human diagnosis. It does not repair the resource.

## 5.3 `events` — inspect recorded cluster events

**What it is:** Lists Event objects generated by Kubernetes components and applications.

```text
kubectl events
kubectl events -A
kubectl events --for pod/web
kubectl events --types=Warning
kubectl events --watch
```

**How it works:** Components such as the scheduler, kubelet, controllers, and workload operators publish Events to the API. `kubectl events` retrieves and formats those records.

```mermaid
flowchart TD
    S["Scheduler"] --> E["Event objects"]
    L["kubelet"] --> E
    C["Controllers"] --> E
    O["Operators / other components"] --> E
    E --> API["API server"]
    API --> K["kubectl events"]
    K --> U["Operator sees reason + message + involved object"]
```

**Important options**
- `--for TYPE/NAME`: limits events to a particular object.
- `--types`: filters event types such as `Warning` or `Normal`.
- `-A`: searches all namespaces.
- `--watch`: streams newly observed events.

**Interpretation:** Events are useful clues, not a complete audit log. They are generally time-limited and may be aggregated or expired. Correlate them with object status, logs, and monitoring data.

## 5.4 `wait` — wait for a state condition

**What it is:** Waits until resources satisfy a condition, are created, or are deleted.

```text
kubectl wait --for=condition=Ready pod/web
kubectl wait --for=condition=Available deployment/frontend
kubectl wait --for=delete pod/web
kubectl wait --for=jsonpath='{.status.phase}'=Running pod/web
```

**How it works:** `kubectl` observes resource state through API requests and watch behavior, then exits when the requested condition is met or the timeout expires.

```mermaid
flowchart TD
    A["Start wait"] --> B["Read target resource(s)"]
    B --> C{"Requested condition true?"}
    C -->|"Yes"| D["Return success"]
    C -->|"No"| E{"Timeout reached?"}
    E -->|"Yes"| F["Return timeout / failure"]
    E -->|"No"| G["Wait for API change"]
    G --> B
```

**Important options**
- `--for=condition=...`: waits for a status condition.
- `--for=create` / `--for=delete`: waits for object existence or disappearance.
- `--for=jsonpath=...`: waits for a selected field to match a value.
- `--timeout`: bounds the wait.
- `-l` / `--all`: targets a set of resources.

**Why it matters:** Resource creation and application readiness are asynchronous. `wait` synchronizes automation with a condition rather than assuming that an accepted API request means the workload is ready.

---

# 6. Creating and changing resources

## 6.1 `apply` — declarative desired state

**What it is:** Creates or updates resources from configuration files or standard input. It is the standard declarative workflow for managing Kubernetes objects.

```text
kubectl apply -f app.yaml
kubectl apply -k ./overlays/production
kubectl apply -f -
kubectl apply --server-side -f app.yaml
kubectl diff -f app.yaml
```

**How it works:** The manifest describes the desired object. `kubectl` submits that intent to the API server. The API server validates and persists the accepted object. Controllers observe the changed desired state and reconcile the live system.

```mermaid
sequenceDiagram
    autonumber
    participant File as YAML / Kustomize
    participant K as kubectl apply
    participant API as API server
    participant Store as etcd
    participant Ctrl as Controllers
    participant Node as Scheduler / kubelet

    File->>K: Desired object definition
    K->>K: Parse, build, identify resource
    K->>API: Create or patch request
    API->>API: Authenticate, authorize, validate, admit
    API->>Store: Persist accepted object
    Store-->>API: Stored state
    API-->>K: Accepted object / status
    Store-->>Ctrl: State becomes observable
    Ctrl->>API: Reconcile dependent resources
    API-->>Node: Pod objects become available
    Node->>Node: Schedule / start containers
```

**Important options and concepts**
- `-f`: one file, multiple files, a directory, URL, or `-` for standard input.
- `-k`: builds a Kustomize target before applying it.
- `--dry-run=client`: local preview; does not exercise server admission.
- `--dry-run=server`: sends a non-persisting request through server validation/admission.
- `--server-side`: uses Server-Side Apply and API-server field ownership.
- `--field-manager`: names the manager that owns fields.
- `--force-conflicts`: takes ownership of conflicting fields in Server-Side Apply; use carefully.
- `--prune`: removes selected resources not present in the applied set; behavior and safety depend on the supported pruning mechanism and selectors.

### Client-side apply versus Server-Side Apply

**Client-side apply** historically uses the `kubectl.kubernetes.io/last-applied-configuration` annotation to compare the previously applied configuration with the new one and the live object.

**Server-Side Apply (SSA)** sends declarative intent to the API server. The server tracks field ownership in `metadata.managedFields`. If two field managers attempt to manage the same field with different values, the API server can report a field conflict.

```mermaid
flowchart TD
    M["Manifest intent"] --> APPLY["kubectl apply"]
    APPLY --> MODE{"Apply mode"}
    MODE -->|"Client-side"| CLIENT["Client calculates patch using last-applied state"]
    MODE -->|"Server-side"| SSA["API server calculates field changes"]
    CLIENT --> PATCH["API patch request"]
    SSA --> OWN["Track managedFields ownership"]
    OWN --> CONFLICT{"Field owned by another manager with different value?"}
    CONFLICT -->|"No"| PERSIST["Persist new object state"]
    CONFLICT -->|"Yes"| ERR["Report field conflict"]
    PATCH --> PERSIST
    PERSIST --> CTRL["Controllers reconcile actual resources"]
```

**Critical point:** `apply` changes API objects; it does not directly create containers. The reconciliation loop performs the downstream work.

## 6.2 `create` — create an object once

**What it is:** Sends a create request for an object defined in a file or generated by an imperative subcommand.

```text
kubectl create -f object.yaml
kubectl create deployment web --image=nginx
kubectl create namespace team-a
```

**How it works:** `kubectl` constructs an object and sends a Kubernetes API `POST` create request. The API server validates and stores it. If an object with the same identity already exists, creation normally fails with an `AlreadyExists` response.

```mermaid
sequenceDiagram
    participant K as kubectl create
    participant API as API server
    participant DB as etcd
    K->>K: Build object from flags or manifest
    K->>API: POST resource collection
    API->>API: Validate + admission
    API->>DB: Store new object
    DB-->>API: Created
    API-->>K: Created object
```

**Important options**
- `-f`: create from YAML/JSON.
- `--dry-run=client|server`: preview without persistence.
- `-o yaml|json`: print the generated or returned object.
- `--save-config`: saves last-applied configuration annotation for later client-side apply workflows.
- `--edit`: opens the generated resource for editing before creation, where supported.

**`create` versus `apply`:** `create` expresses “this object must not already exist.” `apply` expresses “make the object match this declared configuration.”

## 6.3 `run` — imperative Pod creation

**What it is:** Creates a Pod from an image and selected options.

```text
kubectl run test-pod --image=busybox
kubectl run test-pod --image=busybox --restart=Never
kubectl run test-pod --image=busybox --dry-run=client -o yaml
```

**How it works:** The command builds a Pod object and submits it to the API server. The scheduler assigns it to a node; that node's kubelet asks the container runtime to create and start the container.

```mermaid
flowchart TD
    R["kubectl run"] --> POD["Construct Pod specification"]
    POD --> API["API server stores Pod"]
    API --> SCHED["Scheduler selects eligible node"]
    SCHED --> BIND["Pod bound to node"]
    BIND --> KL["Node kubelet observes Pod"]
    KL --> CRI["Container runtime creates container"]
    CRI --> RUN["Container process starts"]
    RUN --> STATUS["Pod status reported to API"]
```

**Important options**
- `--image`: container image reference.
- `--env`: environment variables for the container.
- `--port`: records a container port in the Pod specification; it does not itself create a Service or open a firewall.
- `--restart`: controls the Pod restart policy selected by the generated object; supported values depend on the command version.
- `--command`: treats following arguments as the container command rather than arguments.
- `--attach`, `-i`, `-t`: control attachment and interactive streams.
- `--dry-run`: generates a preview without persisting it.

**Important limitation:** `kubectl run` is not a replacement for a Deployment. A bare Pod does not provide Deployment-managed replica sets, rolling updates, or automatic replacement after deletion of the Pod object.

## 6.4 `expose` — create a Service for selected Pods

**What it is:** Creates a Service using a Pod or workload's selector and port information.

```text
kubectl expose deployment web --port=80 --target-port=8080
kubectl expose pod web --port=80
```

**How it works:** `kubectl` reads the selected resource and generates a Service object. The Service selector identifies matching Pods. Kubernetes Service and EndpointSlice controllers maintain the backend endpoint set as matching Pods appear, disappear, or change readiness.

```mermaid
flowchart TD
    D["Deployment / Pod"] --> SEL["Read workload labels and selector"]
    SEL --> SVC["kubectl generates Service"]
    SVC --> API["API server stores Service"]
    API --> SC["Service / EndpointSlice controllers"]
    SC --> MATCH["Find Pods matching selector"]
    MATCH --> READY{"Pod eligible / ready?"}
    READY -->|"Yes"| EP["Add endpoint to EndpointSlice"]
    READY -->|"No"| SKIP["Endpoint not ready for normal traffic"]
    EP --> DATAPLANE["kube-proxy or replacement data plane"]
    DATAPLANE --> CLIENT["Service traffic routed to backend"]
```

**Important options**
- `--port`: Service port clients connect to.
- `--target-port`: destination port on selected Pods; can be numeric or a named container port.
- `--protocol`: transport protocol, commonly TCP, UDP, or SCTP depending on Service support.
- `--type`: Service type such as `ClusterIP`, `NodePort`, or `LoadBalancer`.
- `--name`: explicit Service name.
- `--selector`: overrides or specifies the selector, where supported.

**Port distinction:** `port` is the Service-facing port. `targetPort` is the port on the selected Pod. They do not have to be the same.

## 6.5 `edit` — modify the live object interactively

**What it is:** Fetches an existing resource, opens it in a local editor, then submits the modified object.

```text
kubectl edit deployment web
```

**How it works:** `kubectl` reads the current object, starts the configured editor, then attempts to update the resource after the editor closes. The API server checks the update against the current object version. If another writer changed the object in the meantime, the update can conflict.

```mermaid
sequenceDiagram
    actor User
    participant K as kubectl edit
    participant API as API server
    participant Editor as Local editor
    K->>API: GET current object
    API-->>K: Object + resourceVersion
    K->>Editor: Open editable representation
    User->>Editor: Modify fields and save
    Editor-->>K: Updated document
    K->>API: Update object with concurrency metadata
    alt No conflicting update
        API-->>K: Updated object
    else Object changed concurrently
        API-->>K: Conflict response
        K-->>User: Re-open / resolve latest state
    end
```

**Important options**
- `-o json`: edit JSON rather than the default YAML representation.
- `--field-manager`: identifies the manager for the update.
- `--subresource`: targets a supported subresource when available.

**Caution:** This is a direct edit of live cluster state. It can be overwritten later by GitOps or another declarative manager if the source of truth is not updated too.

## 6.6 `patch` — change selected fields

**What it is:** Updates part of an object without resubmitting the full resource definition.

```text
kubectl patch deployment web --type=merge -p '{"spec":{"replicas":4}}'
kubectl patch deployment web --type=json -p='[{"op":"replace","path":"/spec/replicas","value":4}]'
```

**How it works:** `kubectl` sends an HTTP PATCH request to the API server. The patch type defines how the server interprets the payload.

```mermaid
flowchart TD
    P["kubectl patch"] --> TYPE{"Patch type"}
    TYPE --> SM["Strategic merge patch"]
    TYPE --> JM["JSON merge patch"]
    TYPE --> JP["JSON Patch operations"]
    SM --> API["API server applies patch"]
    JM --> API
    JP --> API
    API --> VALID["Validate updated object"]
    VALID --> STORE[("Persist new state")]
```

| Patch type | Behavior | Important consideration |
|---|---|---|
| Strategic merge patch | Merges fields using Kubernetes type-specific merge rules. | Not supported for Custom Resources. |
| JSON merge patch | Merges JSON object fields; arrays are generally replaced as values. | A partial object can replace an entire list field. |
| JSON Patch | Ordered operations such as `add`, `remove`, `replace`, `move`, `copy`, and `test`. | Paths are explicit and array indexes matter. |

**Important options**
- `--type`: chooses `strategic`, `merge`, or `json`.
- `-p`, `--patch`: inline patch content.
- `--patch-file`: reads patch content from a file.
- `--subresource`: updates a supported subresource, such as `scale`.
- `--dry-run`: previews or validates without persisting.
- `--field-manager`: identifies the manager.

**When to prefer it:** small targeted changes. For a fully managed workload definition, declarative `apply` is often easier to review and reproduce.

## 6.7 `replace` — replace an existing object

**What it is:** Replaces an existing resource using the supplied object representation.

```text
kubectl replace -f object.yaml
kubectl replace --force -f object.yaml
```

**How it works:** Normal replace is an update-style operation: the supplied representation must describe the resource sufficiently, and resource-version concurrency checks can prevent overwriting a newer change.

`--force` has materially different semantics: it deletes the existing object and creates it again. That can interrupt workloads, change generated identity details, and trigger dependent-resource behavior.

```mermaid
flowchart TD
    R["kubectl replace"] --> F{"--force?"}
    F -->|"No"| PUT["Update existing object"]
    PUT --> RV["Check resourceVersion / concurrency"]
    RV --> STORE["Persist replacement"]
    F -->|"Yes"| DEL["Delete old object"]
    DEL --> CREATE["Create object again"]
    CREATE --> STORE
```

**Replace versus patch:** replace supplies a full object representation; patch supplies a partial change. Avoid force replacement unless delete-and-recreate behavior is explicitly intended.

## 6.8 `set` — update common workload fields

**What it is:** A family of convenience commands for changing specific fields on existing resources.

Common subcommands include:
- `set image`: update container images.
- `set resources`: update resource requests and limits.
- `set env`: change environment variables.
- `set selector`: update a selector where the resource supports it.
- `set subject`: update subjects in supported authorization objects.
- `set serviceaccount`: change a Pod template's ServiceAccount.
- `set probe`: configure probes where supported.

```text
kubectl set image deployment/web web=nginx:1.27
kubectl set resources deployment/web --requests=cpu=100m,memory=128Mi
kubectl set env deployment/web LOG_LEVEL=info
```

**How it works:** `kubectl set` reads the target object, modifies the requested fields client-side, and sends an update/patch to the API server. If the target is a workload controller, the changed Pod template causes its controller to create a new rollout.

```mermaid
flowchart TD
    SET["kubectl set subcommand"] --> GET["Read target object"]
    GET --> MUTATE["Change selected field(s)"]
    MUTATE --> API["Submit update / patch"]
    API --> PERSIST[("Persist new object")]
    PERSIST --> CTRL{"Pod template changed?"}
    CTRL -->|"Yes"| RS["Workload controller creates new revision"]
    CTRL -->|"No"| DONE["Object updated without Pod-template rollout"]
    RS --> PODS["Pods converge to new template"]
```

**Important distinction:** updating a Deployment's Pod template generally triggers a rollout; changing metadata or a field outside that template may not.

## 6.9 `label` and `annotate` — attach metadata

**What they are:** Update metadata on Kubernetes objects.

```text
kubectl label pod web tier=frontend
kubectl annotate pod web owner=platform-team
```

**Labels** are identifying key/value pairs intended for selection, grouping, and controller matching. Services and workload controllers commonly use selectors to associate with Pods.

**Annotations** store non-identifying metadata such as descriptions, tool configuration, build details, or structured metadata. They are not used by label selectors.

```mermaid
flowchart TD
    OBJ["Kubernetes object metadata"] --> LAB["Labels"]
    OBJ --> ANN["Annotations"]
    LAB --> SELECT["Selectors match objects"]
    SELECT --> SVC["Services / controllers / policy selection"]
    ANN --> TOOL["Tools, operators, humans read metadata"]
```

**Important options**
- `--overwrite`: permits replacing an existing key's value.
- `--all`: targets all resources of the selected type where supported.
- `--resource-version`: applies an update only if the expected object version matches.
- A trailing `-` after a key removes that label or annotation, e.g. `tier-`.

**Caution:** Changing labels used by a Service or controller selector can change which Pods are associated with that resource.

---

# 7. Removing resources

## 7.1 `delete` — request object deletion

**What it is:** Requests deletion of API objects by name, type, label selector, or manifest.

```text
kubectl delete pod web
kubectl delete -f app.yaml
kubectl delete pods -l app=web
```

**How it works:** `kubectl` sends a DELETE request. The API server normally sets deletion metadata such as `deletionTimestamp`; finalizers and graceful termination can delay final removal. Controllers and garbage collection handle dependent objects according to ownership and deletion propagation.

```mermaid
sequenceDiagram
    participant K as kubectl delete
    participant API as API server
    participant DB as etcd
    participant GC as Garbage collector
    participant Ctrl as Controllers / kubelet

    K->>API: DELETE object
    API->>DB: Set deletionTimestamp / record deletion
    DB-->>API: Updated object
    API-->>K: Deletion accepted
    API->>GC: Observe owner/dependent relationships
    GC->>API: Delete dependents according to policy
    API->>Ctrl: Object is terminating / removed
    Ctrl->>Ctrl: Graceful shutdown / cleanup
    Note over API,DB: Final removal can wait for finalizers
```

**Important options**
- `-f`: identifies resources through manifests.
- `-l`: deletes objects matching a label selector.
- `--all`: selects all objects of the specified type in scope.
- `--wait`: controls whether the command waits for deletion completion.
- `--grace-period`: controls the requested graceful termination period for supported resources.
- `--cascade`: controls deletion propagation for dependents (`background`, `foreground`, or `orphan`).
- `--force`: can bypass normal waiting/grace behavior in certain cases; it is not a safe default.

**Deletion propagation**
- **Background:** owner deletion proceeds; dependents are cleaned up asynchronously by garbage collection.
- **Foreground:** owner remains in a deleting state until blocking dependents are removed.
- **Orphan:** dependents are left behind rather than garbage-collected with the owner.

**Important:** Deleting a Pod managed by a Deployment does not normally reduce the Deployment's desired replica count. The ReplicaSet controller creates a replacement Pod.

---

# 8. Workload lifecycle and scaling

## 8.1 Controller reconciliation: the common mechanism

Many commands do not directly manipulate the running container. They change a Kubernetes API object watched by a controller.

```mermaid
flowchart TD
    DES["Desired state in API object"] --> CTRL["Controller observes change"]
    CTRL --> COMPARE["Compare desired and observed state"]
    COMPARE --> DIFF{"Difference exists?"}
    DIFF -->|"No"| WAIT["Wait for next event / resync"]
    DIFF -->|"Yes"| ACT["Create, update, or delete dependent objects"]
    ACT --> API["Write changes through API server"]
    API --> OBS["New observed state"]
    OBS --> COMPARE
```

This control loop is the central reason Kubernetes is declarative: the system repeatedly works toward the declared state rather than relying on a one-time imperative action.

## 8.2 `scale` — change desired replica count

**What it is:** Changes the desired number of replicas on supported scalable workloads.

```text
kubectl scale deployment/web --replicas=5
kubectl scale statefulset/database --replicas=3
```

**How it works:** The command updates the workload's scale subresource or equivalent replica field. The workload controller compares desired replicas with existing Pods and creates or deletes Pods until the counts converge.

```mermaid
flowchart TD
    K["kubectl scale --replicas=5"] --> API["API server: update scale"]
    API --> SPEC["Workload desired replicas = 5"]
    SPEC --> CTRL["Deployment / ReplicaSet / StatefulSet controller"]
    CTRL --> COUNT["Compare desired count with current count"]
    COUNT --> MORE{"Current < desired?"}
    MORE -->|"Yes"| ADD["Create Pods"]
    MORE -->|"No"| LESS{"Current > desired?"}
    LESS -->|"Yes"| REMOVE["Scale down Pods"]
    LESS -->|"No"| DONE["Replica count converged"]
    ADD --> COUNT
    REMOVE --> COUNT
```

**Important options**
- `--replicas`: desired replica count.
- `--current-replicas`: precondition; fail if the observed count differs.
- `--resource-version`: precondition against concurrent object updates.
- `-f`: identify the scalable object from a manifest.

**Scale versus autoscale:** `scale` sets a desired count directly. An HPA continuously adjusts the count based on observed metrics and its configured target.

## 8.3 `autoscale` — create a HorizontalPodAutoscaler

**What it is:** Creates an HPA object that adjusts the replica count of a supported scalable workload.

```text
kubectl autoscale deployment/web --min=2 --max=10 --cpu-percent=70
```

**How it works:** `kubectl autoscale` creates an HPA resource. The HorizontalPodAutoscaler controller periodically reads metrics and the target workload's current scale, calculates a desired replica count, and updates the scale subresource.

```mermaid
sequenceDiagram
    participant HPA as HPA controller
    participant Metrics as Metrics API
    participant API as API server
    participant Workload as Deployment / Scale subresource
    participant RC as ReplicaSet controller

    loop Reconciliation interval
        HPA->>Metrics: Read Pod / resource metrics
        Metrics-->>HPA: Current measurements
        HPA->>API: Read target scale + HPA spec
        API-->>HPA: Current replicas + target values
        HPA->>HPA: Calculate desired replica count
        HPA->>Workload: Update scale subresource
        Workload-->>API: New desired replicas
        API->>RC: Desired count changed
        RC->>RC: Create or remove Pods
    end
```

**Important options**
- `--min`: lower replica bound.
- `--max`: upper replica bound.
- `--cpu-percent` / CPU target options: target average CPU utilization relative to requested CPU, depending on API/client version.
- Current Kubernetes HPA supports richer metrics through `autoscaling/v2`, including memory and custom/external metrics when configured. The CLI command's flags are less expressive than a full HPA manifest.

**Prerequisites and caveats**
- Resource metrics require a working Metrics API provider for CPU/memory metrics.
- CPU utilization is calculated relative to container resource requests; missing requests can make utilization-based scaling unavailable or behave unexpectedly.
- HPA decisions are periodic and subject to stabilization, tolerance, and scaling policies.
- `kubectl autoscale` creates an HPA; it does not itself run the autoscaling control loop.

## 8.4 `rollout` — manage workload revisions

**What it is:** A command family for observing and controlling rollout history for Deployments, DaemonSets, and StatefulSets.

Common subcommands:
- `rollout status`
- `rollout history`
- `rollout undo`
- `rollout restart`
- `rollout pause`
- `rollout resume`

```text
kubectl rollout status deployment/web
kubectl rollout history deployment/web
kubectl rollout undo deployment/web
kubectl rollout restart deployment/web
```

**How a Deployment rollout works:** A change to the Pod template creates a new ReplicaSet. The Deployment controller gradually scales the new ReplicaSet up and the old one down according to the update strategy and availability constraints.

```mermaid
flowchart TD
    A["Deployment Pod template changes"] --> B["Deployment controller detects new template"]
    B --> C["Create new ReplicaSet"]
    C --> D["Scale up new ReplicaSet"]
    D --> E["New Pods scheduled and started"]
    E --> F{"New Pods become Ready?"}
    F -->|"Yes"| G["Continue rollout"]
    F -->|"No"| H["Progress stalls / failure observed"]
    G --> I["Scale down old ReplicaSet"]
    I --> J["Desired revision becomes active"]
```

**Subcommand significance**
- `status`: observes whether the rollout has completed or stalled.
- `history`: displays stored rollout revisions and change details.
- `undo`: restores a previous Pod template revision.
- `restart`: changes the Pod template annotation to trigger replacement Pods.
- `pause`: pauses a Deployment rollout so multiple changes can be grouped.
- `resume`: allows a paused Deployment rollout to continue.

**Important options**
- `--revision`: selects a particular revision for history or rollback.
- `--to-revision`: chooses the rollback target.
- `--timeout`: bounds how long status waits.
- `--record`: legacy behavior; do not rely on it for modern change tracking.

**Caution:** A successful rollout means the workload controller's rollout criteria were satisfied. It does not prove every business function or downstream dependency is healthy.

## 8.5 `kustomize` — build a customized manifest set

**What it is:** Builds Kubernetes resources from a directory containing a `kustomization.yaml` file.

```text
kubectl kustomize ./overlays/production
```

**How it works:** Kustomize composes a base and overlays, applies declared transformations such as name prefixes, labels, patches, image substitutions, and namespace changes, then emits final Kubernetes resource YAML. It does not persist resources unless the output is passed to a separate operation such as `apply -k`.

```mermaid
flowchart TD
    BASE["Base manifests"] --> BUILD["Kustomize build"]
    OVER["Overlay kustomization.yaml"] --> BUILD
    PATCH["Patches / images / labels / namespace"] --> BUILD
    BUILD --> OUT["Rendered Kubernetes YAML"]
    OUT --> REVIEW["Review output"]
    REVIEW --> APPLY["kubectl apply -k or apply rendered output"]
    APPLY --> API["API server"]
```

**Important concepts**
- **Base:** reusable common configuration.
- **Overlay:** environment-specific changes layered on top of a base.
- **Patch:** targeted modifications to resources.
- **Transformer:** applies common metadata or image/name transformations.

**Distinction:** `kustomize` renders configuration. `apply -k` builds and submits it to the cluster.

---

# 9. Scheduling and node maintenance

## 9.1 `cordon` and `uncordon` — change schedulability

**What they are:**
- `cordon` marks a Node as unschedulable for new ordinary Pod placement.
- `uncordon` clears that scheduling restriction.

```text
kubectl cordon worker-1
kubectl uncordon worker-1
```

**How it works:** These commands update the Node's `spec.unschedulable` state. The scheduler avoids placing new Pods on a cordoned node. Existing Pods are not evicted and continue running unless another action affects them.

```mermaid
stateDiagram-v2
    [*] --> Schedulable
    Schedulable --> Unschedulable: cordon
    Unschedulable --> Schedulable: uncordon
    note right of Unschedulable
      Existing Pods remain.
      New ordinary scheduling is blocked.
    end note
```

**Important distinction:** `cordon` does not drain the node. It changes scheduling eligibility only.

## 9.2 `drain` — evict workloads before maintenance

**What it is:** Safely evicts eligible Pods from a Node and marks the node unschedulable as part of the process.

```text
kubectl drain worker-1
kubectl drain worker-1 --ignore-daemonsets
```

**How it works:** Drain cordons the node, lists Pods assigned to it, and attempts to evict eligible Pods through the Eviction API. The Eviction API respects PodDisruptionBudgets. DaemonSet-managed Pods are not removed by drain; unmanaged Pods and local storage can require explicit decisions.

```mermaid
flowchart TD
    D["kubectl drain NODE"] --> C["Cordon node"]
    C --> LIST["List Pods assigned to node"]
    LIST --> FILTER["Classify mirror / DaemonSet / managed / unmanaged Pods"]
    FILTER --> EVICT["Request Pod eviction"]
    EVICT --> PDB{"PodDisruptionBudget permits?"}
    PDB -->|"Yes"| TERM["Pod terminates gracefully"]
    PDB -->|"No"| WAIT["Wait / retry / report blocked eviction"]
    TERM --> REPL["Controller recreates replacement elsewhere if possible"]
    REPL --> CHECK["Check remaining Pods"]
    CHECK --> DONE["Drain completes"]
```

**Important options**
- `--ignore-daemonsets`: permits drain to proceed while leaving DaemonSet Pods in place.
- `--delete-emptydir-data`: acknowledges that Pods using `emptyDir` local data may lose that data.
- `--force`: permits proceeding with certain unmanaged Pods; it does not make the workload safe to disrupt.
- `--grace-period`: controls the requested Pod termination grace period.
- `--timeout`: limits the overall wait.
- `--disable-eviction`: uses deletion rather than the Eviction API; this bypasses PodDisruptionBudget protection and should be treated as a high-impact option.

**Operational meaning:** Wait for drain to complete before performing maintenance on the machine. Re-enable scheduling with `uncordon` when the node is ready.

## 9.3 `taint` — repel or evict Pods through scheduling policy

**What it is:** Adds or removes a scheduling constraint on a Node.

```text
kubectl taint nodes worker-1 dedicated=database:NoSchedule
kubectl taint nodes worker-1 dedicated-
```

**How it works:** A taint is stored on the Node. The scheduler checks Pod tolerations against Node taints. A Pod without a matching toleration is rejected or discouraged according to the taint effect.

```mermaid
flowchart TD
    NODE["Node has taint key=value:effect"] --> POD["Pod considered for scheduling"]
    POD --> TOL{"Pod has matching toleration?"}
    TOL -->|"Yes"| ALLOW["Taint does not repel this Pod"]
    TOL -->|"No"| EFFECT{"Taint effect"}
    EFFECT --> NS["NoSchedule: do not schedule"]
    EFFECT --> PNS["PreferNoSchedule: avoid if possible"]
    EFFECT --> NE["NoExecute: do not schedule and evict non-tolerating Pods"]
```

| Effect | Meaning |
|---|---|
| `NoSchedule` | New Pods without a matching toleration are not scheduled there. |
| `PreferNoSchedule` | Scheduler tries to avoid the node but may still place Pods there. |
| `NoExecute` | Non-tolerating Pods are evicted; new non-tolerating Pods are not scheduled. |

**Taint versus cordon:** a cordon marks the entire node unschedulable. A taint expresses a policy that can be selectively tolerated by Pods.

---

# 10. Working with running containers

These operations interact with containers after a Pod has been created. They use API subresources and streaming connections rather than changing the desired workload template.

## 10.1 `logs` — retrieve container output

**What it is:** Retrieves the stdout/stderr log stream exposed by the container runtime through the kubelet.

```text
kubectl logs pod/web
kubectl logs pod/web -c app
kubectl logs pod/web --previous
kubectl logs -f pod/web
```

**How it works:** The API server routes the log request to the kubelet on the node where the Pod runs. The kubelet obtains container logs from the runtime's log files and streams or returns them to `kubectl`.

```mermaid
sequenceDiagram
    participant K as kubectl logs
    participant API as API server
    participant KL as Node kubelet
    participant CR as Container runtime / log files
    K->>API: Request Pod log subresource
    API->>KL: Proxy log request to Pod's node
    KL->>CR: Read container log stream
    CR-->>KL: stdout / stderr records
    KL-->>API: Log bytes
    API-->>K: Log response / stream
```

**Important options**
- `-c`: select a container in a multi-container Pod.
- `-f`, `--follow`: stream new log lines.
- `--previous`, `-p`: read the previous terminated container instance when available.
- `--since`, `--since-time`: limit by time.
- `--tail`: limit number of recent lines.
- `--all-containers`: include all containers in the Pod.
- `--timestamps`: include timestamps.
- `--prefix`: identify the Pod/container before each line.

**Limitations:** `kubectl logs` is not a centralized log platform. It depends on node/runtime log availability and retention. It does not automatically retrieve arbitrary application log files written elsewhere in the container filesystem.

## 10.2 `exec` — start a new process inside a container

**What it is:** Runs a command in an already-running container.

```text
kubectl exec pod/web -- date
kubectl exec -it pod/web -c app -- sh
```

**How it works:** `kubectl` requests the Pod `exec` subresource. The API server connects to the kubelet on the node, and the kubelet asks the container runtime to start a process in the selected container. Input/output streams are carried back to the client.

```mermaid
sequenceDiagram
    participant U as User
    participant K as kubectl exec
    participant API as API server
    participant KL as kubelet
    participant CRI as Container runtime
    participant C as Container

    U->>K: Request command + container
    K->>API: POST /pods/{name}/exec
    API->>KL: Stream exec request to node
    KL->>CRI: Exec in container
    CRI->>C: Start requested process
    C-->>CRI: stdout / stderr / exit status
    CRI-->>KL: Process streams
    KL-->>API: Stream output
    API-->>K: Stream output
    K-->>U: Display result
```

**Important options**
- `-c`: select the target container.
- `-i`: keep stdin open and pass input.
- `-t`: allocate a pseudo-terminal (TTY).
- `--`: separates `kubectl` flags from the command and arguments inside the container.

**`exec` versus `attach`:** `exec` starts a new process. `attach` connects to the main process that is already running in the container.

## 10.3 `attach` — connect to the existing container process

**What it is:** Attaches to the running process's input/output streams, usually the container's main process.

```text
kubectl attach pod/web -c app
kubectl attach -it pod/web -c app
```

**How it works:** Like `exec`, the request is streamed through the API server and kubelet to the node runtime. Unlike `exec`, it does not start a new shell or process; it attaches to the existing process streams.

**Important options**
- `-c`: select a container.
- `-i`: pass stdin.
- `-t`: request a TTY.
- `--pod-running-timeout`: how long to wait for a Pod to be running.

**Use carefully:** Attaching stdin to the main process can affect the application if that process reads interactive input.

## 10.4 `cp` — copy data to or from a container

**What it is:** Copies files between the local machine and a container filesystem.

```text
kubectl cp ./local.txt pod/web:/tmp/local.txt
kubectl cp pod/web:/var/log/app.log ./app.log
```

**How it works:** `kubectl cp` uses the Pod exec/streaming mechanism and typically invokes `tar` inside the container to package or unpack the data. It is not a direct mount of the container filesystem.

```mermaid
flowchart LR
    LOCAL["Local file / directory"] --> TAR1["Local tar stream"]
    TAR1 --> K["kubectl cp"]
    K --> API["API server streaming path"]
    API --> KL["kubelet"]
    KL --> CR["Container runtime exec"]
    CR --> TAR2["tar in container"]
    TAR2 --> FS["Container filesystem"]
```

**Important limitation:** The container image usually needs `tar`. Minimal images may not include it, causing `cp` to fail. Copying files into a container is usually temporary; container replacement can discard changes unless the destination is backed by persistent storage.

---

# 11. Networking commands: expose, port-forward, proxy

These commands solve different networking problems and should not be treated as interchangeable.

## 11.1 `port-forward` — local TCP tunnel to a Pod

**What it is:** Opens a local listening port and forwards connections to a port on a selected Pod.

```text
kubectl port-forward pod/web 8080:80
kubectl port-forward deployment/web 8080:80
kubectl port-forward service/web 8080:80
```

**How it works:** `kubectl` resolves the selected Pod, establishes a streaming connection through the API server to the kubelet on the Pod's node, and forwards TCP traffic to the Pod port.

```mermaid
sequenceDiagram
    participant App as Local client
    participant K as kubectl port-forward
    participant API as API server
    participant KL as kubelet
    participant Pod as Pod network namespace

    App->>K: TCP connect localhost:8080
    K->>API: Establish port-forward stream
    API->>KL: Forward stream to node
    KL->>Pod: Connect to Pod port 80
    App->>K: Send application bytes
    K->>API: Tunnel bytes
    API->>KL: Tunnel bytes
    KL->>Pod: Deliver bytes
    Pod-->>App: Response returns through tunnel
```

**Important options**
- `LOCAL_PORT:REMOTE_PORT`: local listening port and destination Pod port.
- `--address`: local addresses to bind; default is localhost.
- `--pod-running-timeout`: wait for a selected Pod to become running.
- Resource target can be a Pod or a workload/Service from which a Pod is selected.

**Limitations**
- It is a debugging/development tunnel, not a production ingress design.
- The session ends if the selected Pod terminates.
- It forwards TCP, not arbitrary UDP application traffic.
- Exposing the local listener on `0.0.0.0` makes it reachable from other interfaces and has security implications.

## 11.2 `proxy` — local HTTP gateway to the Kubernetes API

**What it is:** Runs a local HTTP proxy that forwards API requests to the Kubernetes API server using the credentials and connection configuration available to `kubectl`.

```text
kubectl proxy
kubectl proxy --port=8001
```

**How it works:** A local process listens for HTTP requests. Requests to the configured API path are forwarded to the remote API server. `kubectl` handles the upstream cluster connection and authentication.

```mermaid
sequenceDiagram
    participant Client as Local HTTP client
    participant Proxy as kubectl proxy
    participant API as Kubernetes API server
    participant Auth as AuthN / AuthZ
    participant Store as etcd

    Client->>Proxy: HTTP request to localhost proxy
    Proxy->>API: Forward API request over configured connection
    API->>Auth: Authenticate + authorize
    Auth-->>API: Decision
    API->>Store: Read or write requested object
    Store-->>API: Result
    API-->>Proxy: API response
    Proxy-->>Client: HTTP response
```

**Important options**
- `--port`: local listening port.
- `--address`: local bind address.
- `--api-prefix`: URL prefix used for forwarded API paths.
- `--www` and `--www-prefix`: optionally serve static content.
- `--accept-hosts`: controls accepted Host headers; review this carefully when changing defaults.

**Security:** Treat this as a privileged local gateway. Do not expose it to untrusted networks. Requests made through it are evaluated using the credentials of the `kubectl` identity.

## 11.3 `proxy` versus `port-forward` versus environment proxy

| Mechanism | What it forwards | Typical path | Main purpose |
|---|---|---|---|
| `kubectl proxy` | HTTP requests to Kubernetes API endpoints | Local HTTP client → kubectl proxy → API server | API access through a local gateway |
| `kubectl port-forward` | TCP traffic to a Pod port | Local app → tunnel → Pod port | Reach an application port for debugging |
| `HTTP_PROXY` / `HTTPS_PROXY` | Outbound HTTP(S) requests from the kubectl process | kubectl → corporate proxy → API server | Reach the API server through an enterprise network proxy |
| `--proxy-url` | API-server connection through a configured proxy URL | kubectl transport → proxy → API server | Per-command/API transport proxy selection |

A shell environment proxy does not start `kubectl proxy`, and it does not configure proxy settings inside Pods.

---

# 12. Authorization and certificates

## 12.1 `auth` — inspect authorization decisions

**What it is:** A command family for checking authorization and, in supported subcommands, inspecting policy.

```text
kubectl auth can-i get pods
kubectl auth can-i create deployments -n team-a
kubectl auth can-i --list
```

**How it works:** `kubectl auth can-i` sends a SubjectAccessReview request to the API server. The API server evaluates the requested verb, resource, namespace, and user identity against configured authorization mechanisms, commonly RBAC.

```mermaid
sequenceDiagram
    participant K as kubectl auth can-i
    participant API as API server
    participant AuthZ as Authorization layer
    participant RBAC as RBAC policy

    K->>API: SubjectAccessReview (user + verb + resource + scope)
    API->>AuthZ: Evaluate request
    AuthZ->>RBAC: Evaluate applicable bindings and rules
    RBAC-->>AuthZ: Allow / deny / no opinion
    AuthZ-->>API: Authorization decision
    API-->>K: yes / no / error
```

**Important concepts**
- **Verb:** `get`, `list`, `watch`, `create`, `update`, `patch`, `delete`, etc.
- **Resource:** API object kind, such as `pods` or `deployments`.
- **Namespace:** scope for namespaced resources.
- **Subresource:** a specific endpoint such as `pods/log` or `pods/exec`.
- **Non-resource URL:** an API endpoint that is not a Kubernetes object resource.

**Important options**
- `--list`: displays permissions visible to the identity.
- `--as` / `--as-group`: checks as an impersonated identity, if authorized.
- `-n`: selects the namespace for the authorization question.
- `--subresource`: checks a resource subresource where supported.

**Interpretation:** `can-i` answers an authorization question at the time of the review. It does not guarantee that the resource exists or that admission policies will accept a future write.

## 12.2 `certificate` — work with CertificateSigningRequest objects

**What it is:** A specialized command family for approving or denying Kubernetes CertificateSigningRequest (CSR) objects.

```text
kubectl certificate approve <csr-name>
kubectl certificate deny <csr-name>
```

**How it works:** A requester creates a CSR object containing a certificate request. An authorized approver reviews it and updates its approval condition. A signer/controller may then issue a certificate and populate the CSR status.

```mermaid
sequenceDiagram
    participant Requester
    participant API as API server
    participant Approver as Cluster approver
    participant Signer as Certificate signer

    Requester->>API: Create CertificateSigningRequest
    Approver->>API: Read CSR and inspect request
    Approver->>API: Approve or deny CSR
    API-->>Signer: Approved CSR becomes eligible for signing
    Signer->>API: Publish issued certificate in CSR status
    Requester->>API: Retrieve CSR status / certificate
```

**Important distinction:** Approving a CSR is not the same as issuing the certificate. The relevant signer must exist and be configured. Approval is security-sensitive because it can grant a certificate identity.

---

# 13. Metrics and resource usage

## 13.1 `top` — display recent CPU and memory metrics

**What it is:** Displays recent CPU and memory usage for Nodes or Pods.

```text
kubectl top nodes
kubectl top pods
kubectl top pods -A
kubectl top pod web --containers
```

**How it works:** `kubectl top` queries the Kubernetes Metrics API. In a typical cluster, Metrics Server collects resource usage from kubelets and exposes aggregated measurements through the API.

```mermaid
flowchart TD
    CON["Containers"] --> RUNTIME["Container runtime / cAdvisor sources"]
    RUNTIME --> KL["kubelet resource metrics endpoint"]
    KL --> MS["Metrics Server"]
    MS --> MA["metrics.k8s.io API"]
    MA --> TOP["kubectl top"]
    TOP --> OUT["CPU / memory summary"]
    MA --> HPA["HPA controller can consume resource metrics"]
```

**Important options**
- `node` or `pod`: choose the resource category.
- `-A`: show Pods across namespaces.
- `--containers`: display per-container metrics.
- `--sort-by`: sort by CPU or memory where supported.
- `--sum`: aggregate metrics for selected Pods where supported by the client version.

**Limitations**
- Metrics Server must be installed and healthy.
- Values are recent samples, not long-term historical monitoring.
- They are optimized for autoscaling and operational spot checks, not precise billing or profiling.
- `kubectl top` does not display resource requests and limits; inspect the Pod spec for those.

---

# 14. Configuration, plugins, completion and conversion

## 14.1 `config` — manage local kubeconfig

**What it is:** Reads and modifies local kubeconfig files. It does not normally change the Kubernetes cluster.

```text
kubectl config get-contexts
kubectl config current-context
kubectl config use-context staging
kubectl config set-context --current --namespace=team-a
kubectl config view
```

**How it works:** `kubectl config` edits local YAML entries for clusters, users, contexts, and preferences. It changes which endpoint, credentials, or default namespace future commands use.

```mermaid
flowchart TD
    CMD["kubectl config subcommand"] --> FILE["Load kubeconfig"]
    FILE --> PARSE["Parse clusters / users / contexts"]
    PARSE --> CHANGE["Read or modify selected entry"]
    CHANGE --> WRITE["Write updated kubeconfig (for mutating commands)"]
    WRITE --> NEXT["Future kubectl commands use updated settings"]
```

**Important subcommands**
- `current-context`: display selected context.
- `get-contexts`: list contexts.
- `use-context`: change current context.
- `set-context`: modify context properties.
- `get-clusters`: list cluster entries.
- `set-cluster`: configure cluster endpoint/TLS settings.
- `set-credentials`: configure user authentication entries.
- `view`: display merged or selected configuration.
- `delete-context`, `delete-cluster`, `delete-user`: remove local entries.

**Kubeconfig loading precedence**
1. `--kubeconfig`: use only the specified file.
2. `KUBECONFIG`: merge the listed files.
3. Otherwise: use `$HOME/.kube/config`.

**Security:** Kubeconfig can contain credentials or references to credential plugins. Treat it as sensitive.

## 14.2 `completion` — shell command completion

**What it is:** Generates shell completion definitions for supported shells.

```text
kubectl completion bash
kubectl completion zsh
```

**How it works:** The command emits shell code that teaches the shell how to complete `kubectl` subcommands, flags, and, in some contexts, resource names. The generated code is loaded by the shell; it is not a Kubernetes API operation by itself.

```mermaid
flowchart LR
    K["kubectl completion SHELL"] --> GEN["Generate completion script"]
    GEN --> SHELL["Shell loads completion function"]
    USER["User types partial command"] --> SHELL
    SHELL --> COMP["Completion candidates"]
```

## 14.3 `plugin` — extend kubectl

**What it is:** Provides discovery and execution support for external `kubectl` plugin executables.

```text
kubectl plugin list
kubectl <plugin-command>
```

**How it works:** `kubectl` searches the executable path for programs following the plugin naming convention. It invokes the matching executable and passes command arguments through. A plugin may call Kubernetes APIs using its own implementation and credentials.

```mermaid
flowchart TD
    USER["kubectl plugin command"] --> FIND["Search executable path"]
    FIND --> FOUND{"Matching plugin executable?"}
    FOUND -->|"Yes"| EXEC["Launch plugin process"]
    EXEC --> PLUGIN["Plugin performs its own work"]
    PLUGIN --> API["May call Kubernetes API"]
    FOUND -->|"No"| ERROR["Plugin not found"]
```

**Security:** Plugins are executable programs with the permissions of the user who runs them. Review their source and distribution before installing or executing them.

## 14.4 `options` — inherited global flags

**What it is:** Lists flags inherited by kubectl commands.

```text
kubectl options
```

These flags affect common client behavior such as kubeconfig selection, context, TLS, impersonation, namespace, request timeout, and verbosity. They are not workload resources or API objects.

## 14.5 `alpha` — experimental command group

**What it is:** Exposes command groups or features marked alpha by the kubectl project.

```text
kubectl alpha
kubectl alpha <subcommand>
```

**How it works:** The client includes experimental command implementations that may be hidden, gated, or subject to change. Some features also require corresponding API or feature support in the cluster.

**Caution:** Alpha behavior can change or be removed. Do not assume an alpha client command is supported by every cluster or safe for production automation.

## 14.6 `convert` — convert manifest API versions

**What it is:** Converts Kubernetes configuration between supported API versions through the separate `kubectl-convert` plugin.

```text
kubectl convert -f old-manifest.yaml --output-version apps/v1
```

**How it works:** The plugin reads the manifest, converts its representation to a target API version using conversion logic available to the tool, and prints the converted object. Conversion does not deploy the object.

**Important:** `convert` is not guaranteed to restore fields that were removed or cannot be represented in the target version. Review converted manifests and validate them against the destination cluster.

---

# 15. Waiting, events and troubleshooting

This section connects the commands into a diagnostic model.

```mermaid
flowchart TD
    FAIL["Workload not behaving as expected"] --> GET["get: what is the current status?"]
    GET --> DESC["describe: what conditions and events explain it?"]
    DESC --> EVT["events: what did scheduler / kubelet / controllers report?"]
    EVT --> LOG["logs: what did the application write?"]
    LOG --> EXEC["exec: inspect a running container if necessary"]
    EXEC --> AUTH["auth can-i: is the identity allowed to perform the needed action?"]
    AUTH --> MET["top: is resource pressure visible?"]
    MET --> FIX["Change configuration / fix dependency"]
    FIX --> WAIT["wait / rollout status"]
    WAIT --> VERIFY["get + events: verify the result"]
```

| Symptom | Commands that reveal useful evidence | What they help distinguish |
|---|---|---|
| Pod stays `Pending` | `get`, `describe`, `events` | Scheduling constraints, insufficient capacity, PVC binding, taints, admission issues. |
| `ImagePullBackOff` | `describe`, `events` | Registry access, image name/tag, image pull credentials. |
| Container restarts | `describe`, `logs --previous` | Exit reason, probes, OOM termination, prior process output. |
| Service has no traffic | `get service`, `describe service`, `get endpointslices`, `get pods --show-labels` | Selector mismatch, no ready Pods, target port mismatch. |
| `Forbidden` response | `auth can-i`, inspect Role/RoleBinding | Authentication identity and RBAC authorization. |
| High CPU or memory | `top`, inspect requests/limits, monitoring | Recent usage versus configured resource allocation. |
| Rollout stalled | `rollout status`, `describe deployment`, `get rs`, `get pods`, `events` | New ReplicaSet, readiness, image, scheduling, quota or disruption constraints. |
| Node maintenance blocked | `describe node`, `get pods`, `drain` output, PDBs | DaemonSets, unmanaged Pods, local storage, PodDisruptionBudgets. |

**Do not treat one command's output as the whole truth.** Kubernetes status, Events, container logs, metrics, and external monitoring describe different parts of the system.

---

# 16. All operations at a glance

This index covers the operation names from the supplied list. The detailed sections above explain the main workflows; this table provides a compact reminder of each command's role.

| Operation | What it fundamentally does | Main system area |
|---|---|---|
| `alpha` | Exposes experimental CLI features. | Client / feature gates |
| `annotate` | Adds or updates non-selector metadata on objects. | Object metadata |
| `api-resources` | Discovers resource kinds served by the API. | API discovery |
| `api-versions` | Lists served API group/versions. | API discovery |
| `apply` | Applies declared desired object configuration. | Declarative writes |
| `attach` | Connects to an existing container process's streams. | Container streaming |
| `auth` | Inspects authorization decisions and permissions. | Authentication / authorization |
| `autoscale` | Creates an HPA that adjusts target replicas. | Autoscaling |
| `certificate` | Approves or denies CertificateSigningRequest objects. | Certificate lifecycle |
| `cluster-info` | Displays control-plane and service endpoints. | Cluster discovery |
| `completion` | Generates shell completion code. | Local CLI |
| `config` | Reads or edits local kubeconfig. | Client configuration |
| `convert` | Converts manifests using the convert plugin. | Manifest tooling |
| `cordon` | Marks a Node unschedulable. | Scheduling |
| `cp` | Transfers files through container streaming/exec. | Container interaction |
| `create` | Sends a create request for new objects. | Imperative writes |
| `delete` | Requests object deletion and dependent cleanup. | Object lifecycle |
| `describe` | Builds a human-oriented diagnostic summary. | Inspection |
| `diff` | Compares manifest intent with live configuration. | Change review |
| `drain` | Cordon + evict eligible Pods from a Node. | Node maintenance |
| `edit` | Opens a live object for interactive modification. | Object updates |
| `events` | Lists recorded Event objects. | Diagnostics |
| `exec` | Starts a new process inside a container. | Container interaction |
| `explain` | Displays resource schema and field documentation. | API schema |
| `expose` | Generates a Service for selected workload Pods. | Service networking |
| `get` | Retrieves resources and formats the result. | Inspection |
| `kustomize` | Renders customized manifests locally. | Manifest tooling |
| `label` | Adds, updates, or removes selector metadata. | Object metadata |
| `logs` | Retrieves container stdout/stderr logs. | Container diagnostics |
| `options` | Lists global flags inherited by commands. | Local CLI |
| `patch` | Changes selected fields with a patch operation. | Partial object updates |
| `plugin` | Discovers and executes external CLI plugins. | CLI extension |
| `port-forward` | Tunnels local TCP ports to a Pod. | Application networking |
| `proxy` | Runs a local HTTP gateway to the API server. | API networking |
| `replace` | Replaces an existing object representation. | Object updates |
| `rollout` | Inspects and controls workload revisions. | Deployment lifecycle |
| `run` | Creates a Pod from an image and options. | Imperative workload creation |
| `scale` | Sets the desired replica count. | Workload scaling |
| `set` | Changes common fields such as image, env, resources. | Workload updates |
| `taint` | Adds/removes Node scheduling constraints. | Scheduling |
| `top` | Displays recent CPU/memory usage from Metrics API. | Metrics |
| `uncordon` | Makes a Node schedulable again. | Scheduling |
| `version` | Reports kubectl client and API server versions. | Compatibility |
| `wait` | Waits for object existence or a status condition. | Workflow synchronization |

## 16.1 Similar commands: choose by intent

| If the intent is… | Prefer | Why |
|---|---|---|
| Make a manifest the declared source of truth | `apply` | Declarative create/update behavior. |
| Create an object once and fail if it already exists | `create` | Explicit create semantics. |
| Change one or two fields | `patch` or a relevant `set` subcommand | Targeted modification. |
| Replace the full resource representation | `replace` | Full-object update semantics. |
| Interactively modify a live resource | `edit` | Fetch-edit-submit workflow. |
| Inspect concise state | `get` | Table or structured output. |
| Diagnose a resource | `describe` | Conditions, references, events. |
| Read application output | `logs` | Container stdout/stderr. |
| Start a process inside a container | `exec` | New process in the container. |
| Connect to the container's existing process | `attach` | Existing process streams. |
| Reach a Pod port from the local machine | `port-forward` | Local TCP tunnel. |
| Reach Kubernetes API endpoints through localhost | `proxy` | Local API HTTP gateway. |
| Set replica count manually | `scale` | Direct desired count. |
| Automatically adjust replica count from metrics | `autoscale` / HPA | Feedback control loop. |
| Stop new Pods from being scheduled on a Node | `cordon` | Scheduling flag. |
| Evict workloads for maintenance | `drain` | Cordon plus eviction workflow. |
| Apply a selective placement rule | `taint` | Pod toleration matching. |

---

# 17. Official documentation

The Kubernetes documentation is the source of truth for exact syntax, flags, API behavior, and version support. These pages are generated from the current Kubernetes CLI reference and may change as releases evolve.

## Core kubectl documentation
- [Command line tool (`kubectl`)](https://kubernetes.io/docs/reference/kubectl/)
- [The kubectl command-line tool: how it works](https://kubernetes.io/docs/concepts/overview/kubectl/)
- [kubectl introduction and command families](https://kubernetes.io/docs/reference/kubectl/introduction/)
- [Generated kubectl command reference](https://kubernetes.io/docs/reference/kubectl/generated/)
- [kubectl cheat sheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)

## API and object management
- [Kubernetes API concepts](https://kubernetes.io/docs/reference/using-api/api-concepts/)
- [Declarative object management with configuration files](https://kubernetes.io/docs/tasks/manage-kubernetes-objects/declarative-config/)
- [Server-Side Apply](https://kubernetes.io/docs/reference/using-api/server-side-apply/)
- [Kubernetes garbage collection](https://kubernetes.io/docs/concepts/architecture/garbage-collection/)
- [Kubernetes API health checks](https://kubernetes.io/docs/reference/using-api/health-checks/)

## Workloads, scheduling and operations
- [Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)
- [Horizontal Pod Autoscaling](https://kubernetes.io/docs/concepts/workloads/autoscaling/horizontal-pod-autoscale/)
- [Pod disruptions and PodDisruptionBudgets](https://kubernetes.io/docs/concepts/workloads/pods/disruptions/)
- [Taints and tolerations](https://kubernetes.io/docs/concepts/scheduling-eviction/taint-and-toleration/)
- [Safely drain a Node](https://kubernetes.io/docs/tasks/administer-cluster/safely-drain-node/)

## Networking, metrics and security
- [Services](https://kubernetes.io/docs/concepts/services-networking/service/)
- [Metrics Server / resource metrics pipeline](https://kubernetes.io/docs/tasks/debug/debug-cluster/resource-metrics-pipeline/)
- [RBAC authorization](https://kubernetes.io/docs/reference/access-authn-authz/rbac/)
- [CertificateSigningRequests](https://kubernetes.io/docs/reference/access-authn-authz/certificate-signing-requests/)

---

## Version and accuracy notes

- The operation list follows the set supplied for this README. Newer or older `kubectl` releases may add, remove, rename, or change commands and flags.
- A CLI command can exist even when a particular API feature is disabled or unavailable on the target cluster.
- API discovery is cluster-specific. CRDs and aggregated API servers can add resources beyond the built-in Kubernetes APIs.
- Some options shown in the examples are illustrative; verify the exact flags supported by the installed client with its generated reference or help output.
- The `convert` command requires the `kubectl-convert` plugin. The `alpha` group and experimental features are version-sensitive.
- `kubectl proxy` in this document means the local API gateway command. It is distinct from `HTTP_PROXY`, `HTTPS_PROXY`, and `NO_PROXY` environment variables used by the client network stack.

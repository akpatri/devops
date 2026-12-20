# 💾 CSIPersistentVolumeSource — Complete Beginner's Guide

## 1. First, understand the problem: Why do we need CSI?

Imagine you have an application running inside a Kubernetes Pod.

The application needs to save important information:

- Customer records
- Uploaded files
- Application logs
- Database files

But there is a problem.

A Pod can be deleted and recreated. If the application stores important data only inside the Pod's temporary filesystem, that data may not survive the Pod's replacement.

We need storage that exists independently of the Pod.

Kubernetes provides PersistentVolumes, and CSI allows Kubernetes to work with storage systems through a standard interface.

### 1.1 Understand the important components

| Component | Beginner-friendly meaning |
|---|---|
| Pod | Runs your application. |
| PersistentVolume (PV) | Represents storage available to Kubernetes. |
| PersistentVolumeClaim (PVC) | A request from an application for storage. |
| CSI | A standard interface through which Kubernetes communicates with storage drivers. |
| CSI Driver | Software that understands how to work with a particular storage system. |
| Storage System | The actual storage, such as a disk or storage service. |
| Node | The machine where a Pod runs. |
| Controller | The CSI component responsible for controller-side storage operations, such as attaching a volume when required. |
| Secret | Stores sensitive information, such as credentials. |

### 1.2 Understand the complete picture

**Example: An application needs a disk.**

Imagine:

- Your application runs in a Pod.
- The Pod needs 20 GB of storage.
- A storage system already has a disk.
- A CSI driver knows how to communicate with that storage system.

```mermaid
flowchart TD
    A["Application needs persistent storage"] -->|"1. Requests storage through a PVC"| B["PersistentVolumeClaim"]
    B -->|"2. Kubernetes finds a suitable PV"| C["PersistentVolume"]
    C -->|"3. Describes the storage using CSI configuration"| D["CSIPersistentVolumeSource"]
    D -->|"4. Identifies the driver and storage volume"| E["CSI Driver"]
    E -->|"5. Communicates with the storage system"| F["External Storage"]
    F -->|"6. Provides the requested storage through supported operations"| E
```

**Remember:**

- The Pod uses storage.
- The PV represents storage.
- The CSI driver knows how to work with the storage.
- The storage system contains the actual data.

---

# 2. Understand Controller and Node Before Learning CSI Operations

These two words are important because many CSI operations are divided into controller-side and node-side responsibilities.

## 2.1 What is a Node?

A Node is a machine in a Kubernetes cluster.

It can be a physical machine or a virtual machine.

Your application Pod runs on a Node.

**Example**

Imagine your Kubernetes cluster has three machines:

- Worker Node 1
- Worker Node 2
- Worker Node 3

Your application Pod is scheduled on Worker Node 2.

Therefore, Worker Node 2 is where the application needs access to its storage.

```mermaid
flowchart TD
    A["Kubernetes Cluster"] -->|"1. Contains worker machines"| B["Worker Node 1"]
    A -->|"2. Contains worker machines"| C["Worker Node 2"]
    A -->|"3. Contains worker machines"| D["Worker Node 3"]
    C -->|"4. Runs the scheduled application Pod"| E["Application Pod"]
```

## 2.2 What is a Controller?

Think of the controller as the component responsible for managing storage operations that happen at the storage-system or cluster level.

For example, suppose your storage system provides disks that can be attached to machines.

Before an application can use a disk, the disk might need to be attached to the machine where its Pod runs.

The controller-side CSI component handles the corresponding controller operation when the driver supports and requires it.

**Example**

Imagine:

- You have a storage disk.
- Your application Pod runs on Worker Node 2.
- The storage system requires the disk to be attached to Worker Node 2.

The controller-side operation requests that attachment.

```mermaid
flowchart TD
    A["Application needs a volume on Worker Node 2"] -->|"1. Starts the storage attachment workflow when required"| B["Controller"]
    B -->|"2. Requests the volume attachment from the storage system"| C["Storage System"]
    C -->|"3. Makes the volume available to the target node when supported"| D["Worker Node 2"]
```

## 2.3 Controller versus Node

| Controller | Node |
|---|---|
| Handles controller-side storage operations. | Handles storage operations on a particular machine. |
| Can request volume attachment. | Prepares and publishes the volume for Pod use. |
| Can request volume detachment. | Removes volume access from the Pod and node. |
| Can perform controller-side expansion. | Can perform node-side expansion. |

**Easy way to remember:**

- Controller: Works with storage management operations.
- Node: Works with making storage usable on the machine running the Pod.

A CSI driver may have a controller component, a node component, or both, depending on its implementation and supported capabilities.

---

# 3. What is CSIPersistentVolumeSource?

`CSIPersistentVolumeSource` is the CSI-related storage configuration inside a PersistentVolume.

It provides information such as:

- Which CSI driver should handle the volume?
- Which storage volume should the driver identify?
- What filesystem information is configured?
- Should the volume be read-only?
- Are there additional driver-specific attributes?
- Are Secret references needed for particular CSI operations?

Think of it as the information Kubernetes needs to identify and work with a CSI-backed volume.

## 3.1 Example: Connecting Kubernetes to an existing disk

Imagine that an external storage system already contains a disk.

The CSI driver knows how to access that disk.

A PersistentVolume needs to describe:

1. The driver responsible for the disk.
2. The disk's identifier.
3. Any other required volume configuration.

```mermaid
flowchart TD
    A["PersistentVolume is configured"] -->|"1. Reads the CSI volume source"| B["CSIPersistentVolumeSource"]
    B -->|"2. Identifies the CSI implementation"| C["driver"]
    B -->|"3. Identifies the particular storage volume"| D["volumeHandle"]
    C -->|"4. Selects the responsible CSI driver"| E["CSI Driver"]
    D -->|"5. Identifies the requested volume to that driver"| E
    E -->|"6. Communicates with the storage system"| F["External Storage"]
```

---

# 4. CSI Volume Configuration Fields

We will understand each field using a practical example.

## 4.1 `driver` — Which CSI driver should handle the volume?

Imagine you have multiple storage systems.

Each storage system may have its own CSI driver.

Kubernetes needs to know which driver is responsible for the volume.

That is the purpose of `driver`.

**Example**

```text
driver: <your-csi-driver-name>
```

```mermaid
flowchart TD
    A["PersistentVolume needs storage"] -->|"1. Reads the configured driver name"| B["driver"]
    B -->|"2. Identifies the responsible CSI implementation"| C["CSI Driver"]
    C -->|"3. Handles supported volume operations"| D["Storage System"]
```

**Decision-tree understanding**

```mermaid
flowchart TD
    A["Kubernetes processes the CSI volume"] -->|"1. Checks whether a driver is identified"| B{"Is the CSI driver specified?"}
    B -->|"Yes: driver is identified"| C["Use the identified CSI driver"]
    B -->|"No: driver identification is missing"| D["Required driver information is unavailable"]
    C -->|"2. Sends supported volume operations to the selected driver"| E["CSI Volume Workflow"]
```

**Remember:** `driver` identifies the CSI driver, not the individual disk.

## 4.2 `volumeHandle` — Which particular storage volume?

Imagine that your storage system contains five disks.

The CSI driver knows how to communicate with the storage system, but it also needs to identify which disk Kubernetes wants to use.

`volumeHandle` provides that volume identifier.

**Example**

```text
volumeHandle: <your-existing-volume-id>
```

```mermaid
flowchart TD
    A["CSI Driver receives a volume request"] -->|"1. Uses the configured volume identifier"| B["volumeHandle"]
    B -->|"2. Identifies the particular volume"| C["External Storage Volume"]
    C -->|"3. Makes the identified volume available through supported operations"| D["CSI Volume Workflow"]
```

**Decision-tree understanding**

```mermaid
flowchart TD
    A["CSI driver receives a volume request"] -->|"1. Checks whether the volume identifier is available"| B{"Is volumeHandle provided?"}
    B -->|"Yes: identifier is available"| C["Identify the requested storage volume"]
    B -->|"No: identifier is missing"| D["Required volume identification information is unavailable"]
    C -->|"2. Continues with the identified volume"| E["Next CSI Operation"]
```

**Remember:**

- `driver` = Which storage driver?
- `volumeHandle` = Which particular storage volume?

## 4.3 `fsType` — Which filesystem should be used?

First, understand what a filesystem is.

A disk provides storage capacity. A filesystem organizes that storage so an operating system and applications can work with files and directories.

Examples of filesystem types include:

- ext4
- xfs

Imagine that your storage volume is intended to be used with a particular filesystem.

`fsType` provides filesystem information to the CSI volume configuration.

**Example**

```text
fsType: ext4
```

This is an illustrative value, not a claim that every CSI driver supports ext4.

```mermaid
flowchart TD
    A["Volume needs filesystem-based access"] -->|"1. Reads the configured filesystem information"| B["fsType"]
    B -->|"2. Provides the filesystem type to the CSI volume workflow"| C["CSI Driver"]
    C -->|"3. Performs supported preparation and mounting operations"| D["Node"]
    D -->|"4. Makes the mounted filesystem available"| E["Pod"]
```

**Decision-tree understanding**

```mermaid
flowchart TD
    A["CSI volume is being prepared"] -->|"1. Checks the filesystem configuration"| B{"Is fsType configured?"}
    B -->|"Yes: a filesystem type is supplied"| C["Use the configured filesystem information"]
    B -->|"No: no filesystem type is supplied"| D["Use the applicable driver and platform behaviour"]
    C -->|"2. Checks whether the filesystem is supported"| E{"Is the filesystem supported?"}
    D -->|"2. Uses applicable driver behaviour"| F["Continue with volume preparation"]
    E -->|"Yes: supported filesystem"| F
    E -->|"No: unsupported filesystem"| G["Filesystem compatibility problem"]
```

**Remember:** A filesystem type must be compatible with the storage driver and the node environment.

## 4.4 `readOnly` — Can the volume be written to?

Imagine two applications:

- Application A only needs to read files.
- Application B needs to read and modify files.

A volume's read-only configuration indicates whether the CSI volume is configured for read-only use.

**Example**

```text
readOnly: true
```

```mermaid
flowchart TD
    A["CSI volume configuration"] -->|"1. Reads the readOnly setting"| B{"Is readOnly true?"}
    B -->|"Yes: read-only is configured"| C["Configure the CSI volume for read-only use"]
    B -->|"No: read-only is not configured"| D["Read-write behaviour may be used when otherwise permitted"]
    C -->|"2. Makes the configured access mode available to the workload"| E["Pod Volume Access"]
    D -->|"2. Makes permitted volume access available"| E
```

**Important distinction**

`readOnly` in the CSI volume source is not the same thing as a PVC access mode such as `ReadOnlyMany`.

They describe different aspects of volume access.

## 4.5 `volumeAttributes` — Additional information for the CSI driver

Imagine that a storage driver needs additional information to work with a volume.

For example, the driver may support its own volume-specific settings.

`volumeAttributes` provides a map of additional attributes.

**Example**

```text
volumeAttributes:
  <attribute-name>: <attribute-value>
```

The actual attribute names and values depend on the CSI driver.

```mermaid
flowchart TD
    A["CSI volume configuration"] -->|"1. Provides additional volume information"| B["volumeAttributes"]
    B -->|"2. Passes configured attributes as part of the CSI volume information"| C["CSI Driver"]
    C -->|"3. Interprets supported attributes"| D["Driver-Specific Behaviour"]
    D -->|"4. Performs supported storage operations"| E["External Storage"]
```

**Decision-tree understanding**

```mermaid
flowchart TD
    A["CSI driver receives volume information"] -->|"1. Checks whether additional attributes are configured"| B{"Are volumeAttributes present?"}
    B -->|"Yes: attributes are provided"| C["Read supported driver-specific attributes"]
    B -->|"No: no additional attributes are provided"| D["Continue without configured additional attributes"]
    C -->|"2. Checks whether the supplied attributes are recognized"| E{"Are the attributes supported?"}
    E -->|"Yes: attributes are recognized"| F["Use the supplied attributes"]
    E -->|"No: attributes are unsupported"| G["Driver-specific configuration problem"]
    D -->|"2. Continues with available volume information"| H["CSI Volume Workflow"]
    F -->|"3. Continues with interpreted attributes"| H
```

**Remember:** An attribute supported by one CSI driver is not automatically supported by another.

---

# 5. Understand Kubernetes Secrets Before Learning Secret References

## 5.1 What is a Secret?

Imagine your storage system requires a username and password before it allows access to a disk.

You should not place sensitive credentials directly into ordinary application configuration.

Kubernetes provides a resource called a Secret to store sensitive information.

A Secret can contain data such as:

- Username
- Password
- Authentication tokens

Kubernetes Secrets are not automatically encrypted in every storage configuration. Their security also depends on cluster configuration and access controls.

**Example**

Imagine a Secret named `storage-credentials`.

```mermaid
flowchart TD
    A["Storage system requires authentication"] -->|"1. Requires sensitive credential information"| B["Kubernetes Secret"]
    B -->|"2. Stores the configured sensitive data"| C["Secret Data"]
    C -->|"3. Is referenced by the relevant CSI configuration"| D["CSI Secret Reference"]
    D -->|"4. Makes the relevant data available to the CSI operation"| E["CSI Driver"]
```

## 5.2 What is a Secret reference?

A Secret reference tells Kubernetes which Secret should be used for a particular operation.

Think about a contact address.

You do not need to copy every piece of information about a person into every message. You can refer to the person using an identifier.

A Secret reference works similarly: it identifies the Secret to use.

For CSI volume configuration, the Secret reference fields include:

| Field | Associated operation |
|---|---|
| `controllerExpandSecretRef` | Controller-side volume expansion |
| `controllerPublishSecretRef` | Controller-side volume publishing |
| `nodeExpandSecretRef` | Node-side volume expansion |
| `nodePublishSecretRef` | Node-side volume publishing |
| `nodeStageSecretRef` | Node-side volume staging |

## 5.3 Secret name and namespace

A Kubernetes Secret is a namespaced resource.

That means its identity includes:

- Secret name
- Secret namespace

**Example**

Imagine:

```text
Secret name: storage-credentials
Namespace: production
```

The reference identifies the Secret in the `production` namespace.

```mermaid
flowchart TD
    A["CSI Secret Reference"] -->|"1. Provides the Secret name"| B["Secret Identification"]
    A -->|"2. Provides the Secret namespace"| B
    B -->|"3. Identifies the Secret in the specified namespace"| C["Kubernetes Secret"]
```

**Remember:** A Secret reference does not mean that the Secret is automatically created. The referenced Secret must exist and be usable in the required context.

---

# 6. Controller-Side and Node-Side Secret Credentials

Now that you understand Controller, Node, and Secret, let's connect them.

## 6.1 Controller-side credentials

The controller component performs controller-side storage operations.

Some storage systems require credentials for these operations.

Two relevant Secret reference fields are:

- `controllerPublishSecretRef`
- `controllerExpandSecretRef`

**Example**

Imagine that the storage system requires authentication when a volume is attached or expanded.

```mermaid
flowchart TD
    A["Controller-side CSI operation"] -->|"1. Checks whether credentials are required"| B{"Are credentials required?"}
    B -->|"No: credentials are unnecessary"| C["Proceed without an operation-specific Secret"]
    B -->|"Yes: credentials are required"| D{"Which controller operation is running?"}
    D -->|"Volume publishing"| E["controllerPublishSecretRef"]
    D -->|"Volume expansion"| F["controllerExpandSecretRef"]
    E -->|"1. Identifies the required Secret"| G["Kubernetes Secret"]
    F -->|"1. Identifies the required Secret"| G
    G -->|"2. Makes relevant credential data available for the CSI operation"| H["CSI Controller"]
    H -->|"3. Performs the supported operation"| I["Storage System"]
```

## 6.2 Node-side credentials

The node component performs storage operations on the machine where the Pod runs.

Some storage systems require credentials for node-side operations.

Relevant Secret reference fields include:

- `nodeStageSecretRef`
- `nodePublishSecretRef`
- `nodeExpandSecretRef`

**Example**

Imagine that a node needs credentials to prepare or publish a volume.

```mermaid
flowchart TD
    A["Node-side CSI operation"] -->|"1. Checks whether credentials are required"| B{"Are credentials required?"}
    B -->|"No: credentials are unnecessary"| C["Proceed without an operation-specific Secret"]
    B -->|"Yes: credentials are required"| D{"Which node operation is running?"}
    D -->|"Volume staging"| E["nodeStageSecretRef"]
    D -->|"Volume publishing"| F["nodePublishSecretRef"]
    D -->|"Volume expansion"| G["nodeExpandSecretRef"]
    E -->|"1. Identifies the required Secret"| H["Kubernetes Secret"]
    F -->|"1. Identifies the required Secret"| H
    G -->|"1. Identifies the required Secret"| H
    H -->|"2. Makes relevant credential data available for the CSI operation"| I["CSI Node Plugin"]
    I -->|"3. Performs the supported node operation"| J["Node Volume"]
```

## 6.3 Are Secret references always required?

No.

A storage driver may require credentials for a particular operation, or it may not.

**Example**

Imagine two storage systems:

- Storage System A does not require credentials for a particular operation.
- Storage System B requires credentials for that operation.

The relevant Secret reference is needed when the driver's operation requires it.

```mermaid
flowchart TD
    A["CSI operation starts"] -->|"1. Determines the driver's credential requirement"| B{"Does this operation require credentials?"}
    B -->|"No: credentials are not required"| C["Continue without operation-specific Secret data"]
    B -->|"Yes: credentials are required"| D{"Is the relevant Secret reference configured?"}
    D -->|"Yes: reference is available"| E["Identify the referenced Kubernetes Secret"]
    D -->|"No: reference is unavailable"| F["Required credential configuration is unavailable"]
    E -->|"2. Makes relevant Secret data available"| G["CSI Driver"]
    C -->|"2. Continues without operation-specific credentials"| H["CSI Operation"]
    G -->|"3. Performs the operation using supplied credentials"| H
```

**Important:** The exact credential requirements depend on the CSI driver and operation.

---

# 7. Understand the CSI Volume Lifecycle

This is the most important section.

First, understand the difference between:

- Attach
- Stage
- Publish
- Unpublish
- Unstage
- Detach

These words describe different parts of making a volume available to an application and removing that access.

## 7.1 Start with a real-world example

Imagine:

- Your Kubernetes cluster has Worker Node 1 and Worker Node 2.
- Your application Pod runs on Worker Node 2.
- A disk exists in an external storage system.
- Your application needs that disk.

Depending on the storage driver's capabilities, the workflow may involve:

1. Attaching the disk to Worker Node 2.
2. Preparing the disk on Worker Node 2.
3. Making the disk available to the Pod.

Let's understand each operation separately.

## 7.2 ControllerPublishVolume — Attach the volume

**What does attach mean?**

Imagine you have an external disk that can be connected to a virtual machine.

Before the machine can use the disk, the storage system may need to attach it to that machine.

That is the purpose of the controller-side publishing operation.

**Example**

The application Pod is running on Worker Node 2.

The storage system needs to attach the disk to Worker Node 2 before the node can access it.

```mermaid
flowchart TD
    A["Application needs a storage volume"] -->|"1. Starts the volume attachment workflow"| B{"Does the driver require controller-side attachment?"}
    B -->|"Yes: attachment is required"| C["ControllerPublishVolume"]
    B -->|"No: controller attachment is not required"| D["Skip controller-side attachment"]
    C -->|"2. Requests the storage system to attach the volume to the target node"| E["Storage System"]
    E -->|"3. Makes the volume available to Worker Node 2"| F["Worker Node 2"]
    D -->|"2. Continues without controller-side attachment"| F
    F -->|"4. Continues with applicable node-side operations"| G["Node Storage Workflow"]
```

**Remember:** Controller publishing is commonly associated with attaching a volume to a node. It is not the same as making the volume available inside a Pod.

## 7.3 ControllerUnpublishVolume — Detach the volume

Now imagine the application no longer needs the disk on Worker Node 2.

The controller-side publishing relationship may need to be removed.

That is the purpose of `ControllerUnpublishVolume`.

**Example**

```mermaid
flowchart TD
    A["Volume is no longer required on Worker Node 2"] -->|"1. Starts controller-side cleanup when applicable"| B{"Was controller-side attachment used?"}
    B -->|"Yes: a controller attachment exists"| C["ControllerUnpublishVolume"]
    B -->|"No: no controller attachment exists"| D["Skip controller-side detachment"]
    C -->|"2. Requests detachment from the storage system"| E["Storage System"]
    E -->|"3. Removes the volume attachment from the node"| F["Worker Node 2"]
    D -->|"2. Continues without controller detachment"| G["Volume Cleanup Complete"]
    F -->|"4. Completes the applicable detachment workflow"| G
```

**Remember:**

- `ControllerPublishVolume` = Attach.
- `ControllerUnpublishVolume` = Detach.

## 7.4 NodeStageVolume — Prepare the volume on the node

First, understand the word staging.

Imagine you have a disk connected to a machine.

Before making it available to a particular application, the machine may need to prepare the disk.

That preparation is called staging in the CSI volume workflow.

**Example**

Worker Node 2 has access to the disk.

The CSI driver supports staging, so it prepares the volume on the node before the volume is published for Pod use.

```mermaid
flowchart TD
    A["Volume is available to Worker Node 2"] -->|"1. Checks whether the CSI driver supports staging"| B{"Is NodeStageVolume supported and required?"}
    B -->|"Yes: staging is required"| C["NodeStageVolume"]
    B -->|"No: staging is not required or supported"| D["Skip the staging operation"]
    C -->|"2. Requests preparation of the volume on the node"| E["CSI Node Plugin"]
    E -->|"3. Performs the supported staging operation"| F["Staged Volume"]
    D -->|"2. Continues without a staging step"| G["Node Publish Workflow"]
    F -->|"4. Makes the staged volume available for publishing"| G
```

**Remember:** Staging is about preparing the volume on the node. It is not the same as publishing it to a Pod.

## 7.5 NodeUnstageVolume — Remove the staged volume

Now imagine the volume is no longer required on Worker Node 2.

If the volume was staged, the staging relationship may need to be removed.

That is the purpose of `NodeUnstageVolume`.

```mermaid
flowchart TD
    A["Node volume cleanup starts"] -->|"1. Checks whether the volume was staged"| B{"Was NodeStageVolume used?"}
    B -->|"Yes: a staged volume exists"| C["NodeUnstageVolume"]
    B -->|"No: no staging relationship exists"| D["Skip node unstaging"]
    C -->|"2. Requests removal of the staging relationship"| E["CSI Node Plugin"]
    E -->|"3. Removes the staged volume state"| F["Node Volume"]
    D -->|"2. Continues without unstaging"| G["Node Cleanup Complete"]
    F -->|"4. Completes the applicable node cleanup"| G
```

**Remember:**

- `NodeStageVolume` = Prepare the volume on the node.
- `NodeUnstageVolume` = Remove that staging relationship.

## 7.6 NodePublishVolume — Make the volume available to a Pod

Now we reach the operation that connects storage to the application.

Imagine:

- The disk is available on Worker Node 2.
- The Pod is running on Worker Node 2.
- The Pod needs to access the disk.

The CSI node component performs the publishing operation to make the volume available to the Pod.

**Example**

```mermaid
flowchart TD
    A["Application Pod requires a volume"] -->|"1. Requests volume access on Worker Node 2"| B["NodePublishVolume"]
    B -->|"2. Sends the publishing request to the CSI node component"| C["CSI Node Plugin"]
    C -->|"3. Makes the volume available at the Pod's volume location"| D["Pod Volume"]
    D -->|"4. Exposes the volume to the application through its configured mount"| E["Application"]
```

**Remember:** Node publishing is about making the volume available for Pod use.

## 7.7 NodeUnpublishVolume — Remove the volume from the Pod

Imagine the application Pod is deleted or no longer needs the volume.

The volume must be unpublished from the Pod's volume location.

That is the purpose of `NodeUnpublishVolume`.

```mermaid
flowchart TD
    A["Pod no longer needs the volume"] -->|"1. Starts removal of Pod volume access"| B["NodeUnpublishVolume"]
    B -->|"2. Sends the unpublish request"| C["CSI Node Plugin"]
    C -->|"3. Removes the volume from the Pod's volume location"| D["Pod Volume Access Removed"]
    D -->|"4. Allows further cleanup when applicable"| E["Node Cleanup Workflow"]
```

**Remember:**

- `NodePublishVolume` = Make the volume available to the Pod.
- `NodeUnpublishVolume` = Remove the volume from the Pod.

## 7.8 Understand the entire attach-to-Pod workflow

Now combine the operations you have learned.

**Example**

A Pod needs a disk on Worker Node 2.

```mermaid
flowchart TD
    A["Pod requires persistent storage"] -->|"1. Identifies the node where the Pod runs"| B["Worker Node 2"]
    B -->|"2. Checks whether controller attachment is required"| C{"Is controller attachment required?"}

    C -->|"Yes: attach is required"| D["ControllerPublishVolume"]
    C -->|"No: attach is unnecessary"| E["Node Storage Workflow"]

    D -->|"3. Requests attachment to Worker Node 2"| F["Storage System"]
    F -->|"4. Makes the volume available to the node"| E

    E -->|"5. Checks whether node staging is required"| G{"Is staging required?"}
    G -->|"Yes: staging is required"| H["NodeStageVolume"]
    G -->|"No: staging is not required"| I["NodePublishVolume"]
    H -->|"6. Prepares the volume on the node"| I

    I -->|"7. Makes the volume available to the Pod"| J["Application Pod"]
```

**The important difference:**

| Operation | Simple explanation |
|---|---|
| ControllerPublishVolume | Attach the volume to the node when required. |
| ControllerUnpublishVolume | Detach the volume from the node when applicable. |
| NodeStageVolume | Prepare the volume on the node when supported and required. |
| NodeUnstageVolume | Remove the staging relationship. |
| NodePublishVolume | Make the volume available to the Pod. |
| NodeUnpublishVolume | Remove the volume from the Pod. |

Not every CSI driver uses every operation. For example, staging is optional in the CSI workflow.

---

# 8. Volume Expansion — What Does It Mean?

First, understand the problem.

Imagine that your application originally needs 10 GB of storage.

After some time, it starts storing more data.

Now it needs 30 GB.

You want to increase the storage capacity without treating the volume as an entirely new application storage resource.

This is called volume expansion.

There are two different expansion concepts:

1. Controller-side expansion.
2. Node-side expansion.

## 8.1 ControllerExpandVolume — Increase the storage capacity

Imagine a disk in an external storage system has a capacity of 10 GB.

You want to increase its capacity to 30 GB.

The controller-side expansion operation requests the storage-system capacity change when supported.

**Example**

```mermaid
flowchart TD
    A["Application needs more storage"] -->|"1. Starts a volume expansion request"| B{"Does the CSI driver support controller expansion?"}
    B -->|"Yes: controller expansion is supported"| C["ControllerExpandVolume"]
    B -->|"No: controller expansion is unsupported"| D["Controller expansion is unavailable"]
    C -->|"2. Requests increased capacity from the storage system"| E["External Storage"]
    E -->|"3. Updates the volume capacity when the operation succeeds"| F["Expanded Storage Volume"]
```

**Remember:** Controller expansion changes the storage capacity through the controller-side operation.

## 8.2 NodeExpandVolume — Make the expanded capacity usable on the node

Now understand a second problem.

Imagine the external disk has been increased from 10 GB to 30 GB.

However, the filesystem used by the application may still need a node-side operation to recognize or use the additional capacity.

Think of it like this:

- The storage system has increased the disk size.
- The node may still need to expand the filesystem or perform the applicable node-side work.
- The application should be able to use the additional capacity after the required operations complete.

That is why `NodeExpandVolume` exists.

**Example**

```mermaid
flowchart TD
    A["Storage volume capacity has increased"] -->|"1. Checks whether node-side expansion is required"| B{"Is NodeExpandVolume required?"}
    B -->|"Yes: node-side work is required"| C["NodeExpandVolume"]
    B -->|"No: no node-side expansion is required"| D["Continue with available expanded capacity"]
    C -->|"2. Sends the node expansion request"| E["CSI Node Plugin"]
    E -->|"3. Performs supported node-side expansion work"| F["Node Filesystem or Volume"]
    F -->|"4. Makes the expanded capacity usable on the node"| G["Application"]
    D -->|"2. Continues without node-side expansion"| G
```

**Remember:**

- Controller expansion: Increase storage capacity at the storage-system level.
- Node expansion: Perform the required node-side work so the expanded capacity can be used.

## 8.3 Controller expansion versus node expansion

| Controller expansion | Node expansion |
|---|---|
| Uses `ControllerExpandVolume`. | Uses `NodeExpandVolume`. |
| Controller-side operation. | Node-side operation. |
| Requests storage capacity expansion. | Performs applicable node-side expansion work. |
| Works with the storage system. | Works with the volume on the node. |

## 8.4 Does every CSI volume support expansion?

No. Expansion depends on the CSI driver's capabilities and the storage system.

```mermaid
flowchart TD
    A["Application needs more storage"] -->|"1. Requests additional volume capacity"| B{"Does the storage implementation support expansion?"}
    B -->|"No: expansion is unsupported"| C["Volume cannot be expanded through this workflow"]
    B -->|"Yes: expansion is supported"| D{"Which expansion operations are required and supported?"}
    D -->|"Controller expansion is required"| E["ControllerExpandVolume"]
    D -->|"Node expansion is required"| F["NodeExpandVolume"]
    E -->|"1. Expands storage capacity"| G["Expanded Volume"]
    F -->|"2. Performs node-side expansion work"| H["Expanded Capacity Usable on Node"]
    G -->|"3. Continues with any required node-side work"| F
    G -->|"4. If no node-side expansion is required"| H
```

The exact combination of expansion operations depends on the driver and storage configuration.

---

# 9. Storage Configuration and Compatibility

Now let's understand how existing storage is used and what restrictions may apply.

## 9.1 Static volume provisioning — Use a disk that already exists

Imagine an administrator has already created a disk in an external storage system.

Instead of asking Kubernetes to create a new disk dynamically, the administrator describes the existing disk using a PersistentVolume.

This is static provisioning.

**Example**

```mermaid
flowchart TD
    A["Administrator creates or selects an existing disk"] -->|"1. Makes an existing storage volume available for Kubernetes use"| B["External Storage"]
    B -->|"2. Provides an existing volume identifier"| C["PersistentVolume Configuration"]
    C -->|"3. Describes the volume through CSI fields"| D["CSIPersistentVolumeSource"]
    D -->|"4. Identifies the CSI driver and volume"| E["CSI Driver"]
```

**Remember:** Static provisioning describes storage that already exists.

## 9.2 Existing storage volume reuse

Imagine a disk already contains application data.

You want Kubernetes to use that same disk instead of creating another one.

The PersistentVolume can describe the existing volume through its CSI configuration.

```mermaid
flowchart TD
    A["Existing Disk"] -->|"1. Already contains storage data"| B["Administrator"]
    B -->|"2. Creates a PersistentVolume description for the existing disk"| C["PersistentVolume"]
    C -->|"3. References the existing storage through volumeHandle"| D["CSIPersistentVolumeSource"]
    D -->|"4. Identifies the existing volume to the CSI driver"| E["CSI Driver"]
    E -->|"5. Provides supported access to the existing storage"| F["Application"]
```

**Important:** Reusing a disk does not automatically mean that its data is preserved by every preparation or formatting operation. Existing data must be handled carefully.

## 9.3 Filesystem compatibility

Imagine the disk uses ext4.

Your CSI driver and node environment must support the filesystem operations required for that volume.

```mermaid
flowchart TD
    A["Volume has filesystem information"] -->|"1. Provides the configured filesystem type"| B["fsType"]
    B -->|"2. Passes filesystem information into the CSI workflow"| C["CSI Driver"]
    C -->|"3. Checks or applies supported filesystem operations"| D{"Is the filesystem supported?"}
    D -->|"Yes: filesystem is supported"| E["Continue with volume preparation"]
    D -->|"No: filesystem is unsupported"| F["Filesystem compatibility issue"]
    E -->|"4. Makes the volume available through supported node operations"| G["Pod"]
```

The exact supported filesystems are driver- and platform-dependent.

## 9.4 Empty disk formatting

Imagine you have a completely empty disk.

The disk has capacity, but it does not yet contain a filesystem.

If the workload needs filesystem-based access, the volume may need to be formatted.

Formatting creates the filesystem structure on the disk.

```mermaid
flowchart TD
    A["CSI volume is being prepared"] -->|"1. Checks the volume's filesystem state"| B{"Does the volume already contain a usable filesystem?"}
    B -->|"Yes: a usable filesystem exists"| C["Use the existing filesystem through supported operations"]
    B -->|"No: no usable filesystem exists"| D{"Does the volume require filesystem formatting?"}
    D -->|"Yes: formatting is required and supported"| E["Perform the applicable formatting operation"]
    D -->|"No: formatting is not required"| F["Continue with the applicable volume workflow"]
    E -->|"1. Creates the required filesystem"| G["Filesystem Ready"]
    C -->|"2. Continues with volume preparation"| H["Volume Ready for Use"]
    F -->|"2. Continues with applicable preparation"| H
    G -->|"3. Makes the formatted volume available for subsequent operations"| H
```

**Important:** The exact formatting behaviour and which component performs it depend on the CSI driver and volume configuration.

Never assume that formatting an existing disk is safe.

## 9.5 Existing filesystem and data preservation

Imagine a disk already contains:

```text
customers/
orders/
reports/
```

You want to use that disk in Kubernetes.

You must consider whether the CSI driver and the requested operations preserve the existing filesystem and data.

```mermaid
flowchart TD
    A["Existing storage volume is selected"] -->|"1. Checks whether the volume already contains data"| B{"Does existing data need to be preserved?"}
    B -->|"Yes: existing data must be preserved"| C["Avoid destructive preparation or formatting"]
    B -->|"No: existing data is not required"| D["Follow the applicable storage preparation workflow"]
    C -->|"2. Uses compatible non-destructive operations when supported"| E["Existing Data Available"]
    D -->|"2. Performs supported preparation operations"| F["Prepared Volume"]
```

**Remember:** Do not format a volume containing important data unless you intentionally want to replace its existing filesystem.

## 9.6 Multiple Pod volume access

Imagine two Pods:

- Pod A runs a reporting application.
- Pod B runs a backup application.

Both applications want to access the same storage volume.

Whether they can do this depends on the access mode, storage system, CSI driver, and mounting capabilities.

```mermaid
flowchart TD
    A["Pod A and Pod B request storage"] -->|"1. Request access to the same volume"| B["PersistentVolume"]
    B -->|"2. Checks the configured access requirements"| C{"Does the volume support the requested multi-Pod access?"}
    C -->|"Yes: access is supported"| D["Make the volume available to the permitted Pods"]
    C -->|"No: access is unsupported"| E["Volume access restriction"]
    D -->|"3. Provides permitted access to the first workload"| F["Pod A"]
    D -->|"4. Provides permitted access to the second workload"| G["Pod B"]
```

**Remember:** Multiple Pod access does not automatically mean that every Pod can write to the volume at the same time.

## 9.7 Volume attachment and mounting restrictions

First, understand the difference.

**Attachment:** The storage system makes a volume available to a particular machine when attachment is required.

**Mounting:** The volume is made available through a filesystem location so that an application can access it.

These are not the same operation.

**Example**

A volume might be attachable to one machine but not support the requested simultaneous access from multiple machines.

```mermaid
flowchart TD
    A["Pod requests volume access"] -->|"1. Starts the storage access workflow"| B{"Does this storage require attachment?"}
    B -->|"Yes: attachment is required"| C["Perform supported controller attachment"]
    B -->|"No: attachment is not required"| D["Continue to node-side preparation"]
    C -->|"2. Makes the volume available to the target node"| D
    D -->|"3. Checks the requested mounting arrangement"| E{"Is the requested mount arrangement supported?"}
    E -->|"Yes: mount is supported"| F["Publish volume to the Pod"]
    E -->|"No: mount is unsupported"| G["Mounting restriction"]
```

## 9.8 CSI driver-specific configuration

Imagine you have two CSI drivers.

Driver A accepts a particular volume attribute.

Driver B does not recognize that attribute.

This is why driver-specific configuration matters.

```mermaid
flowchart TD
    A["CSIPersistentVolumeSource"] -->|"1. Supplies configured volume attributes"| B["Selected CSI Driver"]
    B -->|"2. Interprets attributes according to its implementation"| C{"Does the driver support the configured attributes?"}
    C -->|"Yes: attributes are supported"| D["Continue with driver-specific behaviour"]
    C -->|"No: attributes are unsupported"| E["Configuration compatibility problem"]
```

**Remember:** Do not copy volume attributes from one CSI driver to another without checking compatibility.

## 9.9 CSI driver and host operating system compatibility

Remember: a Node is a machine.

That machine runs an operating system.

A CSI node component needs a compatible environment to perform its operations.

**Example**

Imagine a CSI driver supports a particular operating system environment but your Worker Node uses a different one.

The node-side storage operations may not be supported.

```mermaid
flowchart TD
    A["Kubernetes Worker Node"] -->|"1. Provides its operating system environment"| B["Host Operating System"]
    B -->|"2. Must satisfy the CSI driver's requirements"| C{"Is the host OS supported?"}
    C -->|"Yes: the environment is supported"| D["CSI Node Plugin can perform supported operations"]
    C -->|"No: the environment is unsupported"| E["Driver and host OS compatibility issue"]
    D -->|"3. Performs supported node storage operations"| F["Node Volume"]
```

The exact operating systems and compatibility requirements are not specified here.

---

# 10. Volume Cleanup and Detachment

Imagine your application Pod has been deleted.

The Pod no longer needs the volume.

However, several storage relationships may still exist:

- The volume may still be published to the Pod.
- The volume may still be staged on the node.
- The volume may still be attached to the node.

The applicable relationships need to be cleaned up.

## 10.1 Understand cleanup in simple terms

| Operation | What it removes |
|---|---|
| `NodeUnpublishVolume` | Removes the volume from the Pod. |
| `NodeUnstageVolume` | Removes the staged volume relationship from the node. |
| `ControllerUnpublishVolume` | Removes the controller-side attachment relationship when applicable. |

## 10.2 Complete cleanup decision tree

**Example**

A Pod has stopped using its volume.

```mermaid
flowchart TD
    A["Application Pod no longer needs the volume"] -->|"1. Starts Pod-level volume cleanup"| B{"Was the volume published to the Pod?"}

    B -->|"Yes: Pod publishing exists"| C["NodeUnpublishVolume"]
    B -->|"No: no Pod publishing exists"| D["Check node staging"]

    C -->|"2. Removes the Pod volume relationship"| D

    D -->|"3. Checks whether the volume was staged"| E{"Was the volume staged?"}
    E -->|"Yes: staging exists"| F["NodeUnstageVolume"]
    E -->|"No: no staging exists"| G["Check controller attachment"]

    F -->|"4. Removes the staging relationship"| G

    G -->|"5. Checks whether controller attachment was used"| H{"Was the volume attached through the controller?"}
    H -->|"Yes: controller attachment exists"| I["ControllerUnpublishVolume"]
    H -->|"No: controller attachment does not exist"| J["Applicable Cleanup Complete"]

    I -->|"6. Requests detachment from the storage system"| K["Storage System"]
    K -->|"7. Completes the applicable detachment"| J
```

**Important:** This is a conceptual cleanup decision tree. Actual operation ordering and applicability depend on the CSI driver, Kubernetes storage workflow, and volume capabilities.

---

# 11. Complete Concept Reference

This table connects all 35 concepts to the explanations above.

| No. | Concept | Where to learn it |
|---:|---|---|
| 1 | CSI Driver Identification | Section 4.1 |
| 2 | Storage Volume Identification (`volumeHandle`) | Section 4.2 |
| 3 | Filesystem Type Configuration | Section 4.3 |
| 4 | Volume Read-Only / Read-Write Behaviour | Section 4.4 |
| 5 | CSI Volume Attributes | Section 4.5 |
| 6 | Controller Volume Expansion Credentials | Section 6.1 |
| 7 | Controller Volume Attachment / Detachment Credentials | Section 6.1 |
| 8 | Node Volume Expansion Credentials | Section 6.2 |
| 9 | Node Volume Publish / Unpublish Credentials | Section 6.2 |
| 10 | Node Volume Stage / Unstage Credentials | Section 6.2 |
| 11 | Controller Publish Volume | Section 7.2 |
| 12 | Controller Unpublish Volume | Section 7.3 |
| 13 | Node Stage Volume | Section 7.4 |
| 14 | Node Unstage Volume | Section 7.5 |
| 15 | Node Publish Volume | Section 7.6 |
| 16 | Node Unpublish Volume | Section 7.7 |
| 17 | Controller Expand Volume | Section 8.1 |
| 18 | Node Expand Volume | Section 8.2 |
| 19 | Kubernetes Secret References | Section 5.2 |
| 20 | Secret Name and Namespace | Section 5.3 |
| 21 | CSI Controller-Side Credentials | Section 6.1 |
| 22 | CSI Node-Side Credentials | Section 6.2 |
| 23 | Optional Secret Configuration | Section 6.3 |
| 24 | Secret Data Passing to CSI Driver | Sections 5 and 6 |
| 25 | Static Volume Provisioning | Section 9.1 |
| 26 | Existing Storage Volume Reuse | Section 9.2 |
| 27 | Filesystem Compatibility | Section 9.3 |
| 28 | Empty Disk Formatting | Section 9.4 |
| 29 | Existing Filesystem and Data Preservation | Section 9.5 |
| 30 | Multiple Pod Volume Access | Section 9.6 |
| 31 | Volume Attachment and Mounting Restrictions | Section 9.7 |
| 32 | CSI Driver-Specific Configuration | Section 9.8 |
| 33 | CSI Driver and Host Operating System Compatibility | Section 9.9 |
| 34 | Volume Expansion Support | Section 8.4 |
| 35 | Volume Cleanup and Detachment | Section 10 |

---

# 12. Quick Revision: Remember These Differences

| Terms | Difference |
|---|---|
| `driver` vs `volumeHandle` | Driver identifies the CSI implementation; volumeHandle identifies the particular volume. |
| Controller vs Node | Controller handles controller-side storage operations; Node handles storage operations on the machine running the Pod. |
| Attach vs Mount | Attach makes storage available to a machine; mount makes a filesystem available at a location. |
| Stage vs Publish | Stage prepares the volume on the node; Publish makes it available to a Pod. |
| Unstage vs Unpublish | Unstage removes the node staging relationship; Unpublish removes Pod-level access. |
| ControllerPublish vs NodePublish | ControllerPublish handles controller-side attachment; NodePublish makes the volume available to the Pod. |
| ControllerExpand vs NodeExpand | ControllerExpand requests storage capacity expansion; NodeExpand performs applicable node-side expansion work. |
| Secret vs Secret Reference | Secret contains sensitive data; Secret reference identifies which Secret to use. |
| Static Provisioning vs Dynamic Provisioning | Static provisioning describes existing storage; dynamic provisioning requests creation of storage through the supported provisioning workflow. |

## 13. Final Mental Model

If you remember only one diagram, remember this one.

```mermaid
flowchart TD
    A["Application needs persistent storage"] -->|"1. Requests storage"| B["PVC"]
    B -->|"2. Binds to a suitable volume"| C["PersistentVolume"]
    C -->|"3. Reads the CSI volume configuration"| D["CSIPersistentVolumeSource"]
    D -->|"4. Identifies the driver and volume"| E["CSI Driver"]
    E -->|"5. Checks applicable controller-side operations"| F{"Is controller attachment required?"}
    F -->|"Yes: attachment is required"| G["ControllerPublishVolume"]
    F -->|"No: attachment is unnecessary"| H["Node Workflow"]
    G -->|"6. Makes the volume available to the target node"| H
    H -->|"7. Checks whether staging is required"| I{"Is node staging required?"}
    I -->|"Yes: staging is required"| J["NodeStageVolume"]
    I -->|"No: staging is unnecessary"| K["NodePublishVolume"]
    J -->|"8. Prepares the volume on the node"| K
    K -->|"9. Makes the volume available to the Pod"| L["Application Pod"]
    L -->|"10. Uses the persistent storage"| M["Application Data"]
```

**The complete idea:**

1. Kubernetes identifies the storage volume.
2. The CSI driver knows how to communicate with the storage system.
3. The controller performs applicable storage-management operations.
4. The node prepares and publishes the volume when required.
5. The Pod uses the volume.
6. When the Pod no longer needs it, the applicable publishing, staging, and attachment relationships are cleaned up.

> [!NOTE]
> These diagrams are educational models of CSI operations, not a promise that every driver executes every step. Optional operations, supported capabilities, Secret requirements, filesystem behaviour, and cleanup details depend on the CSI driver and storage implementation.
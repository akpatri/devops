# Kubernetes PersistentVolume Node Affinity

## 1. What is PersistentVolume Node Affinity?

PersistentVolume (PV) Node Affinity defines **which Kubernetes Nodes are eligible to access a particular PersistentVolume**.

### Practical scenario

Imagine a Kubernetes cluster with three worker nodes:

- `worker-1`
- `worker-2`
- `worker-3`

Your storage volume is accessible only from `worker-1` and `worker-2`.

Node Affinity helps Kubernetes consider these storage constraints when scheduling Pods that use the associated PersistentVolumeClaim (PVC).

```mermaid
flowchart TD
    A["Pod requires persistent storage"] -->|"References storage claim"| B["PVC"]
    B -->|"Associated with"| C["PersistentVolume"]
    C -->|"Defines node constraints"| D["Node Affinity"]
    D -->|"Evaluates candidate Nodes"| E{"Node satisfies requirements?"}
    E -->|"Yes"| F["Node is eligible"]
    E -->|"No"| G["Node is not eligible"]
    F -->|"Scheduler evaluates other constraints"| H["Pod may be scheduled"]
```

> [!IMPORTANT]
> Node Affinity defines scheduling constraints. It does not itself attach or mount storage.

---

## 2. Configuration Architecture

Understand the configuration hierarchy:

```mermaid
flowchart TD
    A["PersistentVolume"] -->|"Contains"| B["nodeAffinity"]
    B -->|"Defines mandatory constraints"| C["required: NodeSelector"]
    C -->|"Contains alternative conditions"| D["nodeSelectorTerms"]
    D -->|"Each term contains requirements"| E["NodeSelectorTerm"]
    E -->|"Evaluates labels"| F["matchExpressions"]
    E -->|"Evaluates Node fields"| G["matchFields"]
    F -->|"Uses"| H["NodeSelectorRequirement"]
    G -->|"Uses"| H
    H -->|"Defines"| I["key + operator + values"]
```

### Configuration fields

| Field | Purpose |
|---|---|
| `nodeAffinity` | Defines PV node affinity |
| `required` | Contains mandatory NodeSelector constraints |
| `nodeSelectorTerms` | Contains alternative matching terms |
| `matchExpressions` | Matches Node labels |
| `matchFields` | Matches Node object fields |
| `key` | Identifies the label or field |
| `operator` | Defines the matching operation |
| `values` | Contains matching values when required |

---

## 3. OR vs AND Logic

This is the most important concept in Node Affinity.

- Multiple `nodeSelectorTerms` use **OR**.
- Multiple requirements inside one term use **AND**.

### Example

```yaml
nodeSelectorTerms:
  - matchExpressions:
      - key: kubernetes.io/os
        operator: In
        values:
          - linux

      - key: kubernetes.io/arch
        operator: In
        values:
          - amd64

  - matchExpressions:
      - key: kubernetes.io/os
        operator: In
        values:
          - windows
```

Logical representation:

```text
(Linux AND AMD64) OR Windows
```

### Decision tree

```mermaid
flowchart TD
    A["Evaluate Node"] -->|"Check first term"| B{"Linux AND AMD64?"}
    B -->|"Yes"| D["Node is eligible"]
    B -->|"No"| C{"Is operating system Windows?"}
    C -->|"Yes"| D
    C -->|"No"| E["Node is not eligible"]
```

> [!TIP]
> Think of terms as alternative routes. Every condition within one route must succeed.

---

## 4. NodeSelectorRequirement Operators

Each requirement uses `key`, `operator`, and optionally `values`.

| Operator | Meaning | Values requirement |
|---|---|---|
| `In` | Value must be included | Non-empty |
| `NotIn` | Value must be excluded | Non-empty |
| `Exists` | Key must exist | Empty |
| `DoesNotExist` | Key must not exist | Empty |
| `Gt` | Greater than | Exactly one integer |
| `Lt` | Less than | Exactly one integer |

### Operator decision tree

```mermaid
flowchart TD
    A["NodeSelectorRequirement"] -->|"Evaluate operator"| B{"Which operator?"}
    B -->|"In / NotIn"| C["Values must be non-empty"]
    B -->|"Exists / DoesNotExist"| D["Values must be empty"]
    B -->|"Gt / Lt"| E["Exactly one integer value"]
```

---

## 5. matchExpressions vs matchFields

| Feature | matchExpressions | matchFields |
|---|---|---|
| Purpose | Matches Node labels | Matches Node fields |
| Example | `kubernetes.io/os` | `metadata.name` |
| Evaluates | Label key-value pairs | Node object properties |
| Requirements | ANDed within term | ANDed within term |

### Example

```yaml
nodeSelectorTerms:
  - matchExpressions:
      - key: kubernetes.io/os
        operator: In
        values:
          - linux

    matchFields:
      - key: metadata.name
        operator: In
        values:
          - worker-1
```

**Meaning:**

```text
Operating System = Linux
AND
Node Name = worker-1
```

---

## 6. Important Technical Behaviours

| Feature | Behaviour |
|---|---|
| Empty or null NodeSelectorTerm | Matches no objects |
| Multiple selector terms | OR logic |
| Multiple requirements per term | AND logic |
| Strategic merge patch | Replaces the complete `values` array |
| `MutablePVNodeAffinity` | Controls the specified PV node affinity mutability |

### MutablePVNodeAffinity

The `nodeAffinity` field is mutable when the `MutablePVNodeAffinity` feature gate is enabled.

```mermaid
flowchart TD
    A["Request to modify PV nodeAffinity"] -->|"Check feature gate"| B{"MutablePVNodeAffinity enabled?"}
    B -->|"Yes"| C["Node affinity is mutable"]
    B -->|"No"| D["Mutability is not enabled through this feature gate"]
```

> [!NOTE]
> Kubernetes version requirements, feature-gate defaults, and exact update validation rules are not specified in the supplied documentation.

---

## 7. Environment Variable Configuration

The supplied configuration uses:

```text
KUBERNETES_PV_NODE_AFFINITY_REQUIRED
```

It represents the required NodeSelector configuration.

### Configuration structure

```yaml
nodeSelectorTerms:
  - matchExpressions:
      - key: <node-label-key>
        operator: <operator>
        values:
          - <required-label-value>

    matchFields:
      - key: <node-object-field-key>
        operator: <operator>
        values:
          - <required-node-name>
```

**Important:**
- Replace placeholders with actual Node labels, fields, and values.
- The deployment process must convert the structured configuration into the Kubernetes manifest structure.
- `matchExpressions` and `matchFields` are optional.
- The actual `.env` configuration is not modified here.

---

## 8. Complete Scheduling Flow

```mermaid
flowchart TD
    A["Application Pod"] -->|"References"| B["PVC"]
    B -->|"Associated with"| C["PV"]
    C -->|"Provides"| D["PV Node Affinity"]
    D -->|"Evaluates"| E["NodeSelector"]
    E -->|"Checks OR terms and AND requirements"| F{"Any term matches?"}
    F -->|"No"| G["Node is not eligible"]
    F -->|"Yes"| H["Node satisfies PV affinity"]
    H -->|"Scheduler evaluates remaining constraints"| I{"Can Pod be scheduled?"}
    I -->|"Yes"| J["Pod scheduled"]
    I -->|"No"| K["Pod cannot be scheduled onto this Node"]
```

---

## 9. Quick Revision

| Concept | Remember |
|---|---|
| PV Node Affinity | Defines eligible Nodes for a volume |
| `required` | Mandatory node constraints |
| `nodeSelectorTerms` | OR |
| Requirements inside a term | AND |
| `matchExpressions` | Matches labels |
| `matchFields` | Matches Node fields |
| `In` | Included value |
| `NotIn` | Excluded value |
| `Exists` | Key exists |
| `DoesNotExist` | Key does not exist |
| `Gt` | Greater than |
| `Lt` | Less than |
| Empty term | Matches nothing |
| `MutablePVNodeAffinity` | Controls specified mutability |

### Final Mental Model

```text
PersistentVolume
      |
      v
  nodeAffinity
      |
      v
   required
      |
      v
nodeSelectorTerms
      |
      +------ OR ------+
      |                |
      v                v
    Term 1           Term 2
      |                |
      v                v
   AND logic         AND logic
      |                |
      v                v
 Requirements      Requirements
      |                |
      +-------+--------+
              |
              v
       Matching Nodes
              |
              v
       Pod Scheduling
```

> [!IMPORTANT]
> **Remember just two rules:**
>
> 1. Multiple `nodeSelectorTerms` are ORed.
> 2. Requirements within each `NodeSelectorTerm` are ANDed.

These two rules form the foundation of PersistentVolume Node Affinity.
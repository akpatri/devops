# Kubernetes PersistentVolume Data Sources

## 1. `dataSourceRef`

Specifies the object from which to populate a volume when a non-empty volume is desired.

**Supports:**
- PersistentVolumeClaim objects.
- Any object from a non-empty API group (non-core object).

### How it works

```mermaid
flowchart TD
    A["PersistentVolume"] --> B["dataSourceRef"]
    B --> C["Referenced Object"]
    C --> D{"Matching installed volume populator<br/>or dynamic provisioner?"}
    D -->|"Yes"| E["Volume binding can succeed"]
    D -->|"No"| F["Volume binding fails"]
```

### Configuration

| Field | Required | Description |
|---|---|---|
| `apiGroup` | Conditional | Required for non-core resource types. |
| `kind` | Yes | Referenced resource type. |
| `name` | Yes | Referenced resource name. |
| `namespace` | No | Namespace of the referenced object. Alpha functionality. |

**API group rules:**
- If `apiGroup` is omitted, `kind` must identify a core API resource.
- Non-core third-party resource types require `apiGroup`.

### Namespace behaviour

```mermaid
flowchart TD
    A["dataSourceRef"] --> B{"namespace specified?"}
    B -->|"No"| C["Reference without explicit namespace"]
    B -->|"Yes"| D["Cross-namespace reference"]
    D --> E["Enable CrossNamespaceVolumeDataSource"]
    E --> F["Create ReferenceGrant in referent namespace"]
    F --> G["dataSource must be empty"]
```

**Cross-namespace requirements:**
- `CrossNamespaceVolumeDataSource` feature gate must be enabled.
- A `gateway.networking.k8s.io/ReferenceGrant` object is required in the referent namespace.
- Namespace functionality is Alpha.

### Configuration example

```json
{
  "apiGroup": "<required-api-group-for-non-core-resource>",
  "kind": "<required-resource-kind>",
  "name": "<required-resource-name>",
  "namespace": "<optional-referenced-object-namespace>"
}
```

Remove `apiGroup` for core API resources. Remove `namespace` when no explicit namespace is needed.

---

## 2. `dataSource`

Specifies an existing volume data source used as the basis for creating a new volume.

**Supports:**
- `VolumeSnapshot` (`snapshot.storage.k8s.io/VolumeSnapshot`)
- `PersistentVolumeClaim`

A provisioner or external controller must support the specified data source to create a new volume from it.

### How it works

```mermaid
flowchart TD
    A["PersistentVolume"] --> B["dataSource"]
    B --> C{"Source type"}
    C --> D["VolumeSnapshot"]
    C --> E["PersistentVolumeClaim"]
    D --> F["Provisioner or External Controller"]
    E --> F
    F --> G["Creates volume from source contents"]
```

### Configuration

| Reference type | Documented object |
|---|---|
| VolumeSnapshot | `snapshot.storage.k8s.io/VolumeSnapshot` |
| PersistentVolumeClaim | `PersistentVolumeClaim` |

### Configuration example

```json
{
  "apiGroup": "<api-group>",
  "kind": "<object-kind>",
  "name": "<existing-object-name>"
}
```

Replace placeholders with actual object reference values.

---

## 3. `dataSource` vs `dataSourceRef`

| Feature | `dataSource` | `dataSourceRef` |
|---|---|---|
| Supported objects | VolumeSnapshot and PVC | Non-core API group objects and PVC |
| Disallowed values | Silently dropped | Preserved and produce an error |
| Namespace support | Local objects only | Supports cross-namespace references |
| Cross-namespace feature gate | Not applicable | Required for namespace references |
| Function | Existing volume data source | Object reference for volume population |

**Important:** `dataSourceRef` replaces the functionality of `dataSource`.

### Backward compatibility

```mermaid
flowchart TD
    A["dataSource + dataSourceRef"] --> B{"dataSourceRef.namespace specified?"}
    B -->|"No"| C["Automatically synchronize<br/>when one field is empty"]
    B -->|"Yes"| D["No automatic synchronization"]
    D --> E["dataSource must be empty"]
```

Rules:
- If both fields are non-empty, they must have the same value.
- Without `dataSourceRef.namespace`, an empty field is automatically populated from the non-empty field.
- With `dataSourceRef.namespace`, `dataSource` is not automatically populated and must be empty.

---

## 4. Requirements and Compatibility

| Requirement | Details |
|---|---|
| Referenced object support | Must match an installed volume populator or dynamic provisioner. |
| Non-core resource | Requires `apiGroup`. |
| Core resource | `apiGroup` can be omitted. |
| Cross-namespace reference | Requires `CrossNamespaceVolumeDataSource`. |
| Reference authorization | Requires `gateway.networking.k8s.io/ReferenceGrant` in the referent namespace. |
| Namespace functionality | Alpha. |
| Minimum Kubernetes version | Not specified in the supplied documentation. |
| Volume populator version | Not specified in the supplied documentation. |
| Dynamic provisioner version | Not specified in the supplied documentation. |

---
## 5. How to Use — Real-World Use Cases

### Use Case 1: Create a volume from an existing VolumeSnapshot

**When to use:** You want a new volume containing data captured in an existing VolumeSnapshot.

```mermaid
flowchart TD
    A["Existing VolumeSnapshot"] --> B["PersistentVolume dataSource"]
    B --> C["Supported Provisioner"]
    C --> D["New Volume"]
    D --> E["Application Pod uses new volume"]
```

**Configuration choice:** `dataSource`

Use this when the source is an existing VolumeSnapshot and the provisioner or external controller supports it.

### Use Case 2: Create a volume from an existing PVC

**When to use:** You want to create a new volume using the contents of an existing PersistentVolumeClaim.

```mermaid
flowchart TD
    A["Existing PVC"] --> B["PersistentVolume dataSource"]
    B --> C["Supported Provisioner"]
    C --> D["New Volume"]
    D --> E["Application Pod uses new volume"]
```

**Configuration choice:** `dataSource` or `dataSourceRef`, depending on the reference requirements.

### Use Case 3: Populate a volume from a custom resource

**When to use:** A third-party storage integration provides a custom resource that a volume populator understands.

```mermaid
flowchart TD
    A["Custom API Resource"] --> B["PersistentVolume dataSourceRef"]
    B --> C["Installed Volume Populator"]
    C --> D["Populates Volume"]
    D --> E["Application Pod uses volume"]
```

**Configuration choice:** `dataSourceRef`

Use this because `dataSourceRef` supports non-core API group objects, provided a matching volume populator or dynamic provisioner is installed.

### Use Case 4: Reference an object in another namespace

**When to use:** The source object exists in a namespace different from the namespace containing the referencing resource.

```mermaid
flowchart TD
    A["Referencing Resource"] --> B["dataSourceRef"]
    B --> C["Object in Another Namespace"]
    C --> D["CrossNamespaceVolumeDataSource enabled"]
    D --> E["ReferenceGrant in Referent Namespace"]
    E --> F["Reference Can Be Used"]
```

**Configuration choice:** `dataSourceRef` with `namespace`.

Requirements:
- Enable `CrossNamespaceVolumeDataSource`.
- Create a `gateway.networking.k8s.io/ReferenceGrant` in the referent namespace.
- Keep `dataSource` empty.
- Namespace functionality is Alpha.

### Use Case 5: Choose the correct field

| Your requirement | Field to use |
|---|---|
| Create a volume from an existing VolumeSnapshot | `dataSource` |
| Create a volume from an existing PVC | `dataSource` or `dataSourceRef` |
| Reference a non-core custom API resource | `dataSourceRef` |
| Reference an object in another namespace | `dataSourceRef` |
| Use a volume populator for a custom resource | `dataSourceRef` |

### Overall usage flow

```mermaid
flowchart TD
    A["Need to populate a volume with existing data"] --> B{"Source object type?"}
    B -->|"VolumeSnapshot"| C["dataSource"]
    B -->|"PVC"| D["dataSource or dataSourceRef"]
    B -->|"Custom API resource"| E["dataSourceRef"]
    D --> F{"Cross-namespace?"}
    E --> F
    F -->|"Yes"| G["Feature Gate + ReferenceGrant"]
    F -->|"No"| H["Validate Reference"]
    G --> H
    C --> I["Check Provisioner or Controller Support"]
    H --> I
    I --> J["Volume Population"]
    J --> K["Application Uses Volume"]
```

**Key takeaway:** Use `dataSource` for the documented VolumeSnapshot and PVC source types. Use `dataSourceRef` when you need broader object references, including custom API resources or cross-namespace references. In every case, the referenced object type must be supported by an installed volume populator or dynamic provisioner.
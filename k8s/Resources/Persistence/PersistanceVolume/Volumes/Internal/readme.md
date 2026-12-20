# Kubernetes Storage Volumes

## 1. Local Volume

Represents storage physically or directly attached to a specific Kubernetes node.

### How it works

```mermaid
flowchart TD
    PV["PersistentVolume"] --> NA["Node Affinity"]
    NA --> N["Specific Kubernetes Node"]
    N --> P["Local Path"]
    P --> D["Directory or Block Device"]
    D --> POD["Pod accesses local storage"]
```

- Storage belongs to the node where the path exists.
- It is not automatically shared between nodes.
- PV node affinity identifies the node where the storage is available.
- Kubernetes does not automatically create storage or copy data between nodes.

### Configuration

| Variable | Required | Description |
|---|---|---|
| `KUBERNETES_LOCAL_PATH` | Yes | Absolute path to a directory or block device on the node. |
| `KUBERNETES_LOCAL_FS_TYPE` | No | Filesystem type used when mounting a block device as a filesystem. |

### Local Path scenarios

```mermaid
flowchart TD
    A["Local Path"] --> B["Directory"]
    A --> C["Block Device"]
    A --> D["Partition"]
    A --> E["Missing Path"]

    B --> F["Uses existing directory and filesystem"]
    C --> G["Uses specified device"]
    D --> H["Uses specified partition"]
    E --> I["Volume setup fails"]
```

**Important:**
- The path must exist on the correct node.
- A path on another node is not accessible through the current node's local volume.
- Symbolic links depend on node filesystem path resolution.
- Concurrent access to the same directory or device can cause conflicts depending on usage.
- If the node becomes unavailable, its local data cannot automatically move to another node.

### Filesystem Type (`fsType`)

```mermaid
flowchart TD
    A["Local Path"] --> B{"Path type?"}
    B -->|"Directory"| C["fsType ignored"]
    B -->|"Block Device"| D{"fsType configured?"}
    D -->|"Yes"| E["Use specified filesystem type"]
    D -->|"No"| F["Automatic detection where supported"]
```

| Scenario | Behaviour |
|---|---|
| Directory path | Uses the filesystem already mounted on the node. |
| Block device + `ext4` | Attempts to mount using ext4. |
| Block device + `xfs` | Attempts to mount using XFS. |
| Block device + `ntfs` | Depends on host OS support. |
| Incorrect filesystem type | Mounting generally fails. |
| Empty `fsType` | Automatic detection may occur where supported. |
| Empty block device | Specifying `fsType` does not format it. |
| Corrupted filesystem | Mounting may fail. |

**Important:**
- `fsType` does not format a device.
- It does not convert one filesystem into another.
- It has no effect when the path identifies a directory.
- The filesystem must be supported by the node's host operating system.

---

## 2. NFS Volume

Represents an NFS mount that lasts for the lifetime of a Pod and can be accessed by multiple Kubernetes nodes.

### How it works

```mermaid
flowchart TD
    POD1["Pod on Node 1"] --> NFS["NFS Server"]
    POD2["Pod on Node 2"] --> NFS
    POD3["Pod on Node 3"] --> NFS
    NFS --> EXPORT["Exported NFS Path"]
```

- Multiple nodes can access the NFS server's exported storage.
- The NFS mount lasts for the lifetime of the Pod.
- NFS volumes do not support ownership management or SELinux relabeling.

### Configuration

| Variable | Required | Description |
|---|---|---|
| `KUBERNETES_NFS_PATH` | Yes | Path exported by the NFS server. |
| `KUBERNETES_NFS_SERVER` | Yes | NFS server hostname or IP address. |
| `KUBERNETES_NFS_READ_ONLY` | No | Forces the export to mount read-only. Defaults to `false`. |

### Read-only behaviour

```mermaid
flowchart TD
    A["NFS Volume"] --> B{"readOnly"}
    B -->|"true"| C["Mounted read-only"]
    B -->|"false"| D["Not forced read-only"]
```

### Important Notes

- `path` must identify an exported NFS path.
- `server` must identify the NFS server.
- `readOnly` defaults to `false`.
- NFS volumes do not support ownership management or SELinux relabeling.

---

## 3. Local Volume vs NFS Volume

| Feature | Local Volume | NFS Volume |
|---|---|---|
| Storage location | Specific Kubernetes node | NFS server |
| Multi-node access | Not automatically shared | Can be accessed by multiple nodes |
| Node affinity | Required | Not specified here |
| Path | Node-local path | NFS exported path |
| Filesystem type | Optional for block devices | Not specified here |
| Pod lifetime | Not specified here | Mount lasts for Pod lifetime |

## 4. Configuration Summary

```mermaid
flowchart TD
    A["Kubernetes Storage"] --> B["Local Volume"]
    A --> C["NFS Volume"]

    B --> D["LOCAL_PATH"]
    B --> E["LOCAL_FS_TYPE"]

    C --> F["NFS_PATH"]
    C --> G["NFS_SERVER"]
    C --> H["NFS_READ_ONLY"]
```
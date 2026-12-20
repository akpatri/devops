# 💾 PersistentVolume Access Modes

PersistentVolume (PV) access modes define how a volume can be mounted by nodes or Pods and help match PersistentVolumeClaims (PVCs) with PersistentVolumes.

---

## 1. 🔹 ReadWriteOnce (RWO)

```mermaid
flowchart TD
    PV["PersistentVolume"]
    PV --> N["Single Node"]
    N --> P1["Pod 1"]
    N --> P2["Pod 2"]

    P1 --> RW["Read / Write"]
    P2 --> RW
```

**Description:** The volume can be mounted as read-write by a single node. Multiple Pods on that same node can access the volume.

**CLI abbreviation:** `RWO`

**Configuration:** Not specified in the supplied documentation.

---

## 2. 🔹 ReadOnlyMany (ROX)

```mermaid
flowchart TD
    PV["PersistentVolume"]
    PV --> N1["Node 1"]
    PV --> N2["Node 2"]
    PV --> N3["Node 3"]

    N1 --> R["Read Only"]
    N2 --> R
    N3 --> R
```

**Description:** The volume can be mounted as read-only by many nodes.

**CLI abbreviation:** `ROX`

**Configuration:** Not specified in the supplied documentation.

---

## 3. 🔹 ReadWriteMany (RWX)

```mermaid
flowchart TD
    PV["PersistentVolume"]
    PV --> N1["Node 1"]
    PV --> N2["Node 2"]
    PV --> N3["Node 3"]

    N1 --> RW["Read / Write"]
    N2 --> RW
    N3 --> RW
```

**Description:** The volume can be mounted as read-write by many nodes.

**CLI abbreviation:** `RWX`

**Configuration:** Not specified in the supplied documentation.

---

## 4. 🔹 ReadWriteOncePod (RWOP)

```mermaid
flowchart TD
    PV["PersistentVolume"]
    PV --> P["Single Pod"]
    P --> RW["Read / Write"]

    P -.->|"Cluster-wide single-Pod restriction"| C["Kubernetes Cluster"]
```

**Description:** The volume can be mounted as read-write by a single Pod across the whole cluster.

**CLI abbreviation:** `RWOP`

**Feature state:** Stable since Kubernetes v1.29.

**Configuration:** Not specified in the supplied documentation.

---

## 5. 📊 Access Modes Comparison

| Access Mode | CLI | Node Access | Pod Access | Mount Permission |
|---|---|---|---|---|
| ReadWriteOnce | RWO | Single node | Multiple Pods on same node | Read / Write |
| ReadOnlyMany | ROX | Multiple nodes | Not specified | Read Only |
| ReadWriteMany | RWX | Multiple nodes | Not specified | Read / Write |
| ReadWriteOncePod | RWOP | Single-Pod restriction across cluster | Single Pod | Read / Write |

---

## 6. 🔧 Volume Plugin Compatibility

| Volume Plugin | RWO | ROX | RWX | RWOP |
|---|:---:|:---:|:---:|:---:|
| AzureFile | ✓ | ✓ | ✓ | - |
| CephFS | ✓ | ✓ | ✓ | - |
| CSI | Driver-dependent | Driver-dependent | Driver-dependent | Driver-dependent |
| FC | ✓ | ✓ | ✗ | - |
| FlexVolume | ✓ | ✓ | Driver-dependent | - |
| HostPath | ✓ | ✗ | ✗ | - |
| iSCSI | ✓ | ✓ | ✗ | - |
| NFS | ✓ | ✓ | ✓ | - |
| RBD | ✓ | ✓ | ✗ | - |
| VsphereVolume | ✓ | ✗ | Conditional | - |
| PortworxVolume | ✓ | ✗ | ✓ | - |

**Legend:**
- ✓ Supported
- ✗ Unsupported
- `-` Not supported in the supplied compatibility table
- Driver-dependent: Depends on the CSI driver.
- Conditional: Works when Pods are collocated.

---

## 7. ⚙️ Compatibility Requirements

### ReadWriteOncePod

| Requirement | Minimum Version / Support |
|---|---|
| Kubernetes | v1.22+ |
| Volume type | CSI only |
| Feature maturity | Stable since v1.29 |
| csi-provisioner | v3.0.0+ |
| csi-attacher | v3.3.0+ |
| csi-resizer | v1.3.0+ |

---

## 8. ⚠️ Important Notes

> [!IMPORTANT]
> A volume can only be mounted using one access mode at a time, even if it supports multiple access modes.

> [!WARNING]
> RWO, ROX and RWX do not enforce write protection after the storage has been mounted.

> [!NOTE]
> Access modes are used to match PersistentVolumeClaims (PVCs) and PersistentVolumes (PVs).

> [!IMPORTANT]
> RWOP constrains the volume to a single Pod across the cluster.

> [!NOTE]
> Individual PersistentVolumes advertise the access modes supported by that specific volume. Provider capabilities and individual volume configuration may differ.

---

## 9. 📁 Configuration Files

No `.env` files were supplied.

| File | Configuration |
|---|---|
| Not specified | Not specified in the supplied documentation. |

---

## 10. ⚡ Quick Reference

| CLI | Access Mode | Key Characteristic |
|---|---|---|
| RWO | ReadWriteOnce | Single node |
| ROX | ReadOnlyMany | Multiple nodes, read-only |
| RWX | ReadWriteMany | Multiple nodes, read-write |
| RWOP | ReadWriteOncePod | Single Pod across cluster |

### Key Distinction

```mermaid
flowchart TD
    A["PersistentVolume Access Modes"]
    A --> B["RWO"]
    A --> C["ROX"]
    A --> D["RWX"]
    A --> E["RWOP"]

    B --> B1["Single Node"]
    C --> C1["Multiple Nodes - Read Only"]
    D --> D1["Multiple Nodes - Read / Write"]
    E --> E1["Single Pod - Cluster-wide"]
```

---
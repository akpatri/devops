# ♻️ PersistentVolume Reclaim Policies

Reclaim policies define what happens to a PersistentVolume (PV) after its PersistentVolumeClaim (PVC) is deleted.

## 1. Individual Reclaim Policies

### 🔹 Retain

**Mermaid diagram**

```mermaid
flowchart TD
    A["PVC Deleted"] --> B["PV Released"]
    B --> C["PV Still Exists"]
    C --> D["Previous Data Remains"]
    D --> E["Administrator Deletes PV"]
    E --> F["Manually Clean Storage Data"]
    F --> G["Delete External Storage Asset"]
    G --> H["Optionally Create New PV"]
```

**Short description:**  
The `Retain` policy preserves the PersistentVolume and its external storage asset after the PVC is deleted. Manual administrator intervention is required to reclaim the storage.

**Configuration:** Not specified in the supplied documentation.

---

### 🔹 Delete

**Mermaid diagram**

```mermaid
flowchart TD
    A["PVC Deleted"] --> B["PV Released"]
    B --> C["Delete Supported by Volume Plugin?"]
    C -->|Yes| D["Delete PV Object"]
    D --> E["Delete External Storage Asset"]
    C -->|No| F["Not Specified in Supplied Documentation"]
```

**Short description:**  
The `Delete` policy removes the PersistentVolume object and its associated external storage asset, provided the volume plugin supports deletion.

**Configuration:** Not specified in the supplied documentation.

---

### 🔹 Recycle

**Mermaid diagram**

```mermaid
flowchart TD
    A["PVC Deleted"] --> B["PV Released"]
    B --> C["Recycle Supported by Volume Plugin?"]
    C -->|Yes| D["Perform Basic Volume Scrub"]
    D --> E["Make Volume Available Again"]
    C -->|No| F["Not Specified in Supplied Documentation"]
    G["Custom Recycler Pod Template"] --> H["Volume Path Replaced"]
    H --> D
```

**Short description:**  
The `Recycle` policy performs a basic scrub of the volume and makes it available for another claim, if supported by the underlying volume plugin.

**Configuration:** Custom recycler Pod template, if configured.

> [!WARNING]
> `Recycle` is deprecated. Dynamic provisioning is the recommended approach instead.

---

## 2. Reclaim Policy Comparison

| Feature | Retain | Delete | Recycle |
|---|---|---|---|
| Reclaim method | Manual | Automatic | Basic scrub |
| PV object | Remains | Deleted | Not specified |
| External storage | Remains | Deleted | Reused |
| Data cleanup | Manual | Through deletion | Basic scrub |
| Administrator intervention | Required | Not specified | Optional custom recycler |
| Status | Available | Available | Deprecated |

## 3. Compatibility

### Volume Plugin Support

| Volume Type | Recycle Support |
|---|---|
| `nfs` | ✓ |
| `hostPath` | ✓ |
| Other volume types | Not specified in the supplied documentation |

**Kubernetes version:** 1.38

> [!IMPORTANT]
> For Kubernetes 1.38, only `nfs` and `hostPath` volume types support recycling.

### StorageClass Behaviour

| Item | Behaviour |
|---|---|
| Dynamically provisioned volumes | Inherit StorageClass reclaim policy |
| StorageClass default | `Delete` |
| Configuration | Administrator should configure according to user expectations |
| Existing PV | Reclaim policy can be edited or patched |

## 4. Important Notes

> [!WARNING]
> `Recycle` is deprecated. Use dynamic provisioning instead.

> [!IMPORTANT]
> `Retain` does not automatically remove the external storage asset or previous claimant's data.

> [!IMPORTANT]
> `Delete` removes both the Kubernetes PV object and external storage asset when supported by the volume plugin.

> [!NOTE]
> Reusing a retained storage asset requires creating a new PersistentVolume with the same storage asset definition.

> [!NOTE]
> Dynamically provisioned volumes inherit their reclaim policy from the StorageClass, which defaults to `Delete`.

### Custom Recycler Pod

A custom recycler Pod template can be configured through Kubernetes controller manager command-line arguments.

**Supplied example:**

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: pv-recycler
  namespace: default
spec:
  restartPolicy: Never
  volumes:
  - name: vol
    hostPath:
      path: /any/path/it/will/be/replaced
  containers:
  - name: pv-recycler
    image: "registry.k8s.io/busybox"
    command: ["/bin/sh", "-c", "test -e /scrub && rm -rf /scrub/..?* /scrub/.[!.]* /scrub/*  && test -z \"$(ls -A /scrub)\" || exit 1"]
    volumeMounts:
    - name: vol
      mountPath: /scrub
```

> [!NOTE]
> The path specified in the custom recycler Pod template's `volumes` section is replaced with the particular path of the volume being recycled.

## 5. Configuration Files

| File | Configuration |
|---|---|
| `.env` files | Not specified in the supplied documentation. |

## 6. Quick Reference

| Reclaim Policy | Key Behaviour | Status |
|---|---|---|
| `Retain` | Manual reclamation | Current |
| `Delete` | Delete PV and external storage | Current |
| `Recycle` | Scrub and reuse volume | Deprecated |

### Key Distinctions

- **Retain** → Preserve storage for manual reclamation.
- **Delete** → Remove PV and associated external storage.
- **Recycle** → Scrub storage for reuse.

**Recommended approach:** Dynamic provisioning instead of the deprecated `Recycle` policy.
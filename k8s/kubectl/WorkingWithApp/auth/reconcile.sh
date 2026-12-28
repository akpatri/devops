#!/bin/bash

# ============================================================
# kubectl auth reconcile
# ============================================================
#
# PURPOSE:
#   Reconciles Kubernetes RBAC resources using YAML or JSON
#   manifest files.
#
#   RBAC = Role-Based Access Control.
#
#   RBAC controls:
#     - WHO can access the Kubernetes cluster.
#     - WHAT actions they can perform.
#     - WHICH resources they can access.
#
#   This command works with four RBAC resource types:
#
#     1. Role
#     2. RoleBinding
#     3. ClusterRole
#     4. ClusterRoleBinding
#
#   WHAT DOES RECONCILE MEAN?
#
#   Reconcile means comparing the RBAC resources in your file
#   with the resources that already exist in the cluster,
#   then making changes to bring them into the desired state.
#
#   The command can:
#     - Create missing RBAC resources.
#     - Add missing permissions to existing roles.
#     - Optionally remove extra permissions from existing roles.
#     - Add missing subjects to existing bindings.
#     - Optionally remove extra subjects from existing bindings.
#
#   IMPORTANT:
#     This command is preferred over "kubectl apply" for RBAC
#     resources because it understands the meaning of RBAC
#     rules and subjects when merging them.
#
#
# ============================================================
# BASIC SYNTAX
# ============================================================
#
#   kubectl auth reconcile -f FILENAME
#
#   FILENAME:
#     YAML or JSON file containing RBAC resources.
#
#   Example:
#
#     kubectl auth reconcile -f my-rbac-rules.yaml
#
#   Reads the RBAC definitions from my-rbac-rules.yaml
#   and reconciles them with the cluster.
#
#
# ============================================================
# UNDERSTANDING THE FOUR RBAC RESOURCE TYPES
# ============================================================
#
# ------------------------------------------------------------
# 1. Role
# ------------------------------------------------------------
#
#   A Role defines permissions inside one namespace.
#
#   Example:
#
#     apiVersion: rbac.authorization.k8s.io/v1
#     kind: Role
#     metadata:
#       name: pod-reader
#       namespace: development
#     rules:
#     - apiGroups: [""]
#       resources: ["pods"]
#       verbs: ["get", "list", "watch"]
#
#   Meaning:
#     The Role allows the specified actions on Pods
#     in the development namespace.
#
#
# ------------------------------------------------------------
# 2. RoleBinding
# ------------------------------------------------------------
#
#   A RoleBinding grants the permissions defined by a Role
#   to users, groups, or ServiceAccounts in a namespace.
#
#   Example:
#
#     apiVersion: rbac.authorization.k8s.io/v1
#     kind: RoleBinding
#     metadata:
#       name: pod-reader-binding
#       namespace: development
#     subjects:
#     - kind: ServiceAccount
#       name: developer
#       namespace: development
#     roleRef:
#       kind: Role
#       name: pod-reader
#       apiGroup: rbac.authorization.k8s.io
#
#   Meaning:
#     Grants the pod-reader Role permissions to the
#     developer ServiceAccount in development.
#
#
# ------------------------------------------------------------
# 3. ClusterRole
# ------------------------------------------------------------
#
#   A ClusterRole defines permissions at the cluster level.
#
#   It can describe permissions for cluster-scoped resources
#   or permissions that can be reused across namespaces.
#
#   Example:
#
#     apiVersion: rbac.authorization.k8s.io/v1
#     kind: ClusterRole
#     metadata:
#       name: node-reader
#     rules:
#     - apiGroups: [""]
#       resources: ["nodes"]
#       verbs: ["get", "list", "watch"]
#
#   Meaning:
#     Defines permissions to read Kubernetes Nodes.
#
#
# ------------------------------------------------------------
# 4. ClusterRoleBinding
# ------------------------------------------------------------
#
#   A ClusterRoleBinding grants a ClusterRole's permissions
#   across the cluster.
#
#   Example:
#
#     apiVersion: rbac.authorization.k8s.io/v1
#     kind: ClusterRoleBinding
#     metadata:
#       name: node-reader-binding
#     subjects:
#     - kind: ServiceAccount
#       name: monitoring
#       namespace: monitoring
#     roleRef:
#       kind: ClusterRole
#       name: node-reader
#       apiGroup: rbac.authorization.k8s.io
#
#   Meaning:
#     Grants the node-reader ClusterRole permissions to the
#     monitoring ServiceAccount.
#
#
# ============================================================
# HOW RECONCILIATION WORKS
# ============================================================
#
#   Suppose your file defines a Role with these permissions:
#
#     verbs: ["get", "list"]
#
#   But the existing Role has:
#
#     verbs: ["get"]
#
#   Reconcile adds the missing "list" permission.
#
#   Result:
#
#     verbs: ["get", "list"]
#
#
#   Now suppose the existing Role has:
#
#     verbs: ["get", "list", "delete"]
#
#   Your file defines:
#
#     verbs: ["get", "list"]
#
#   By default, reconcile does not remove the extra "delete"
#   permission.
#
#   To remove extra permissions, use:
#
#     --remove-extra-permissions
#
#   Similarly, for RoleBindings and ClusterRoleBindings,
#   extra subjects are retained by default.
#
#   To remove extra subjects, use:
#
#     --remove-extra-subjects
#
#
# ============================================================
# EXAMPLE 1: RECONCILE RBAC RESOURCES FROM A FILE
# ============================================================
#
#   kubectl auth reconcile -f my-rbac-rules.yaml
#
#   Reads RBAC definitions from the file and reconciles them
#   with the existing cluster resources.
#
#   Missing resources are created.
#
#   Existing resources are updated according to the
#   reconciliation rules.
#
#
# ============================================================
# EXAMPLE 2: REMOVE EXTRA PERMISSIONS
# ============================================================
#
#   kubectl auth reconcile \
#     -f my-rbac-rules.yaml \
#     --remove-extra-permissions
#
#   Ensures that existing Roles and ClusterRoles contain
#   the permissions specified in the input definitions.
#
#   Extra permissions not specified in the input are removed.
#
#   Example:
#
#     Existing Role:
#       verbs: ["get", "list", "delete"]
#
#     Input file:
#       verbs: ["get", "list"]
#
#     After reconciliation:
#       verbs: ["get", "list"]
#
#   IMPORTANT:
#     Removing permissions can affect applications and users
#     that currently depend on those permissions.
#
#
# ============================================================
# EXAMPLE 3: REMOVE EXTRA SUBJECTS
# ============================================================
#
#   kubectl auth reconcile \
#     -f my-rbac-rules.yaml \
#     --remove-extra-subjects
#
#   Ensures that existing RoleBindings and ClusterRoleBindings
#   contain the subjects specified in the input definitions.
#
#   Extra subjects are removed.
#
#   SUBJECT means the identity receiving permissions.
#
#   Common subject types:
#     User
#     Group
#     ServiceAccount
#
#   Example:
#
#     Existing RoleBinding subjects:
#       - alice
#       - bob
#       - charlie
#
#     Input file subjects:
#       - alice
#       - bob
#
#     After reconciliation:
#       - alice
#       - bob
#
#   IMPORTANT:
#     Removing subjects can revoke access for users,
#     groups, or ServiceAccounts.
#
#
# ============================================================
# EXAMPLE 4: REMOVE EXTRA PERMISSIONS AND SUBJECTS
# ============================================================
#
#   kubectl auth reconcile \
#     -f my-rbac-rules.yaml \
#     --remove-extra-permissions \
#     --remove-extra-subjects
#
#   Reconciles both:
#
#     Role / ClusterRole:
#       Removes extra permissions.
#
#     RoleBinding / ClusterRoleBinding:
#       Removes extra subjects.
#
#   Use this when you want the RBAC resources to match
#   the definitions in your input file more strictly.
#
#
# ============================================================
# OPTIONS
# ============================================================
#
#
# ------------------------------------------------------------
# 1. --allow-missing-template-keys
#    Default: true
# ------------------------------------------------------------
#
#   Controls how template output handles missing fields
#   or map keys.
#
#   If true:
#     Ignore template errors caused by a missing field
#     or map key.
#
#   If false:
#     Do not ignore those missing-field or missing-key errors.
#
#   IMPORTANT:
#     This option only applies to:
#       - Go templates
#       - JSONPath output formats
#
#   It is not a setting for RBAC permission reconciliation.
#
#   Example:
#
#     kubectl auth reconcile -f my-rbac-rules.yaml \
#       -o go-template \
#       --allow-missing-template-keys=true
#
#   Meaning:
#     Allow missing fields or map keys when processing
#     the Go template output.
#
#
# ------------------------------------------------------------
# 2. --dry-run string
#    Default: "none"
# ------------------------------------------------------------
#
#   Controls whether changes are actually sent or persisted.
#
#   Accepted values:
#
#     none
#       Normal operation.
#       Requests are processed normally and changes can
#       be persisted to the cluster.
#
#     client
#       Prints the object that would be sent without
#       sending it to the server.
#
#     server
#       Sends the request to the server but does not
#       persist the resource.
#
#   DEFAULT:
#     none
#
#   Example 1: Normal operation
#
#     kubectl auth reconcile -f my-rbac-rules.yaml \
#       --dry-run=none
#
#   Example 2: Client-side dry run
#
#     kubectl auth reconcile -f my-rbac-rules.yaml \
#       --dry-run=client
#
#   Example 3: Server-side dry run
#
#     kubectl auth reconcile -f my-rbac-rules.yaml \
#       --dry-run=server
#
#   IMPORTANT:
#     Client dry-run does not send the request to the API server.
#
#     Server dry-run sends a request to the API server for
#     validation/processing, but does not persist the changes.
#
#     Dry-run is useful for checking intended changes before
#     making actual RBAC modifications.
#
#
# ------------------------------------------------------------
# 3. -f, --filename strings
# ------------------------------------------------------------
#
#   Specifies the file, directory, or URL containing the
#   RBAC resources to reconcile.
#
#   Short form:
#     -f
#
#   Long form:
#     --filename
#
#   Example 1: YAML file
#
#     kubectl auth reconcile -f rbac.yaml
#
#   Example 2: Directory
#
#     kubectl auth reconcile -f ./rbac/
#
#   Example 3: URL
#
#     kubectl auth reconcile \
#       -f https://example.com/rbac.yaml
#
#   Meaning:
#     Read resource definitions from the specified location.
#
#   You can specify multiple filenames where supported.
#
#
# ------------------------------------------------------------
# 4. -h, --help
# ------------------------------------------------------------
#
#   Displays help information for the reconcile command.
#
#   Example:
#
#     kubectl auth reconcile --help
#
#   Use this to see the command syntax and available options.
#
#
# ------------------------------------------------------------
# 5. -k, --kustomize string
# ------------------------------------------------------------
#
#   Processes a Kustomization directory.
#
#   Kustomize lets you organize and customize Kubernetes
#   manifests without manually copying every YAML file.
#
#   Example directory:
#
#     rbac/
#       kustomization.yaml
#       role.yaml
#       rolebinding.yaml
#
#   Example:
#
#     kubectl auth reconcile -k ./rbac/
#
#   Meaning:
#     Process the Kustomization configuration in ./rbac/.
#
#   IMPORTANT:
#     -k cannot be used together with:
#
#       -f
#       -R
#
#     Choose either the Kustomize input method or the
#     filename/directory input method.
#
#
# ------------------------------------------------------------
# 6. -o, --output string
# ------------------------------------------------------------
#
#   Specifies the output format.
#
#   Supported formats:
#
#     json
#     yaml
#     kyaml
#     name
#     go-template
#     go-template-file
#     template
#     templatefile
#     jsonpath
#     jsonpath-as-json
#     jsonpath-file
#
#   Short form:
#     -o
#
#   Long form:
#     --output
#
#   Examples:
#
#     kubectl auth reconcile -f rbac.yaml -o yaml
#
#     kubectl auth reconcile -f rbac.yaml -o json
#
#     kubectl auth reconcile -f rbac.yaml -o name
#
#   Meaning:
#     Choose how the command displays its output.
#
#   JSON:
#     Displays output in JSON format.
#
#   YAML:
#     Displays output in YAML format.
#
#   NAME:
#     Displays resource names in a compact format.
#
#   GO-TEMPLATE:
#     Uses a Go template to customize output.
#
#   JSONPATH:
#     Uses JSONPath expressions to select information.
#
#   IMPORTANT:
#     The output format controls presentation.
#     It does not change the RBAC permissions being reconciled.
#
#
# ------------------------------------------------------------
# 7. -R, --recursive
# ------------------------------------------------------------
#
#   Processes files in the directory specified by -f
#   recursively, including files in subdirectories.
#
#   Short form:
#     -R
#
#   Long form:
#     --recursive
#
#   Example directory:
#
#     rbac/
#       roles/
#         developer.yaml
#         admin.yaml
#       bindings/
#         developer-binding.yaml
#         admin-binding.yaml
#
#   Example:
#
#     kubectl auth reconcile -f ./rbac/ -R
#
#   Meaning:
#     Process the directory and its subdirectories.
#
#   Why use this?
#     Useful when RBAC manifests are organized into
#     multiple folders.
#
#   IMPORTANT:
#     -R is used with -f.
#
#     It cannot be combined with -k.
#
#
# ------------------------------------------------------------
# 8. --remove-extra-permissions
# ------------------------------------------------------------
#
#   Removes permissions from existing Roles and ClusterRoles
#   when those permissions are not present in the input objects.
#
#   Without this option:
#     Extra permissions are retained.
#
#   With this option:
#     Extra permissions are removed.
#
#   Example:
#
#     kubectl auth reconcile -f rbac.yaml \
#       --remove-extra-permissions
#
#   Example comparison:
#
#     Existing permissions:
#       get, list, delete
#
#     Input permissions:
#       get, list
#
#     Result with this option:
#       get, list
#
#   CAUTION:
#     This can remove access that users or applications
#     currently depend on.
#
#
# ------------------------------------------------------------
# 9. --remove-extra-subjects
# ------------------------------------------------------------
#
#   Removes subjects from existing RoleBindings and
#   ClusterRoleBindings when they are not present in
#   the input objects.
#
#   Without this option:
#     Extra subjects are retained.
#
#   With this option:
#     Extra subjects are removed.
#
#   Example:
#
#     kubectl auth reconcile -f rbac.yaml \
#       --remove-extra-subjects
#
#   Example comparison:
#
#     Existing subjects:
#       alice, bob, charlie
#
#     Input subjects:
#       alice, bob
#
#     Result with this option:
#       alice, bob
#
#   CAUTION:
#     This can revoke permissions from users,
#     groups, or ServiceAccounts.
#
#
# ------------------------------------------------------------
# 10. --show-managed-fields
# ------------------------------------------------------------
#
#   Controls whether managedFields are included when
#   printing objects in JSON or YAML format.
#
#   managedFields:
#     Kubernetes metadata that records information about
#     which managers manage particular fields.
#
#   Default behavior:
#     Managed fields are not included in the printed output
#     unless this option is enabled.
#
#   Example:
#
#     kubectl auth reconcile -f rbac.yaml \
#       -o yaml \
#       --show-managed-fields
#
#   Meaning:
#     Include managedFields in the YAML output.
#
#   IMPORTANT:
#     This affects displayed output.
#     It does not grant or remove RBAC permissions.
#
#
# ------------------------------------------------------------
# 11. --template string
# ------------------------------------------------------------
#
#   Specifies a template string or template file.
#
#   Used with:
#     -o=go-template
#     -o=go-template-file
#
#   A template controls how resource information is displayed.
#
#   Example using a template string:
#
#     kubectl auth reconcile -f rbac.yaml \
#       -o=go-template \
#       --template='{{.kind}}'
#
#   Example using a template file:
#
#     kubectl auth reconcile -f rbac.yaml \
#       -o=go-template-file \
#       --template=output-template.txt
#
#   Meaning:
#     Use the specified Go template to format the output.
#
#   IMPORTANT:
#     This changes output formatting, not the RBAC rules.
#
#
# ============================================================
# PRACTICAL WORKFLOW
# ============================================================
#
# STEP 1: Prepare your RBAC YAML file.
#
#   Example filename:
#     my-rbac-rules.yaml
#
# STEP 2: Preview the changes using client-side dry-run.
#
#   kubectl auth reconcile -f my-rbac-rules.yaml \
#     --dry-run=client
#
# STEP 3: Validate using server-side dry-run.
#
#   kubectl auth reconcile -f my-rbac-rules.yaml \
#     --dry-run=server
#
# STEP 4: Reconcile the RBAC resources.
#
#   kubectl auth reconcile -f my-rbac-rules.yaml
#
# STEP 5: If you want the input file to define the exact
#         permissions and subjects, use:
#
#   kubectl auth reconcile -f my-rbac-rules.yaml \
#     --remove-extra-permissions \
#     --remove-extra-subjects
#
# STEP 6: Inspect the resulting RBAC resources.
#
#   kubectl get roles,rolebindings -n development
#
#   kubectl get clusterroles,clusterrolebindings
#
# STEP 7: Check a user's permissions.
#
#   kubectl auth can-i list pods -n development
#
#
# ============================================================
# QUICK COMPARISON
# ============================================================
#
#   kubectl auth reconcile
#     Reconciles RBAC resources using RBAC-aware merging.
#
#   kubectl apply
#     Applies configuration using Kubernetes apply behavior.
#
#   --remove-extra-permissions
#     Removes permissions not defined in the input.
#
#   --remove-extra-subjects
#     Removes subjects not defined in the input.
#
#   --dry-run=client
#     Prints the object that would be sent without sending it.
#
#   --dry-run=server
#     Sends a request to the server without persisting changes.
#
#
# ============================================================
# IMPORTANT THINGS TO REMEMBER
# ============================================================
#
#   1. auth reconcile manages Kubernetes RBAC resources.
#
#   2. It supports Role, RoleBinding, ClusterRole,
#      and ClusterRoleBinding.
#
#   3. Missing RBAC objects are created.
#
#   4. Namespaces containing namespaced objects are created
#      when required.
#
#   5. Existing roles gain permissions defined in the input.
#
#   6. Extra permissions are retained unless
#      --remove-extra-permissions is specified.
#
#   7. Extra binding subjects are retained unless
#      --remove-extra-subjects is specified.
#
#   8. Use -f to specify files or directories.
#
#   9. Use -R to process directories recursively.
#
#  10. Use -k to process a Kustomization directory.
#
#  11. -k cannot be combined with -f or -R.
#
#  12. Use --dry-run before making actual changes.
#
#  13. Be careful when removing extra permissions or subjects:
#      doing so can revoke existing access.
#
# ============================================================
# END OF kubectl auth reconcile GUIDE
# ============================================================
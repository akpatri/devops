#!/bin/bash

# ============================================================
# KUBECTL SET SUBJECT
# ============================================================
#
# PURPOSE:
#   kubectl set subject updates the subjects of a Kubernetes
#   RoleBinding or ClusterRoleBinding.
#
#   A subject identifies WHO receives the permissions
#   defined by a Role or ClusterRole.
#
# SUBJECT TYPES:
#   1. User
#   2. Group
#   3. ServiceAccount
#
# SUPPORTED RESOURCES:
#   - RoleBinding
#   - ClusterRoleBinding
#
# IMPORTANT:
#   This command changes WHO receives permissions.
#   It does not change WHAT permissions are granted.
#
#   The permissions come from the Role or ClusterRole
#   referenced by the binding.
#
# ============================================================
# 1. UNDERSTAND RBAC SUBJECTS
# ============================================================
#
# RBAC stands for Role-Based Access Control.
#
# Kubernetes RBAC controls who can perform operations
# on Kubernetes resources.
#
# Example:
#
#   User: alice
#       |
#       v
#   RoleBinding
#       |
#       v
#   Role: pod-reader
#       |
#       v
#   Permissions:
#       get pods
#       list pods
#       watch pods
#
# In this example:
#
#   alice:
#     Subject receiving permissions.
#
#   RoleBinding:
#     Connects the subject to a Role.
#
#   pod-reader:
#     Defines the permissions.
#
#   get/list/watch:
#     Operations allowed by the Role.
#
# ============================================================
# 2. THREE TYPES OF SUBJECTS
# ============================================================
#
# A) USER
#
#   Represents a human or external user identity.
#
#   Example:
#
#     --user=alice
#
#   Kubernetes does not normally manage human user objects
#   in the same way it manages ServiceAccounts.
#   User identities are generally supplied by the
#   cluster's authentication system.
#
# B) GROUP
#
#   Represents a collection of users.
#
#   Example:
#
#     --group=developers
#
#   Every authenticated user who belongs to the developers
#   group can receive the permissions granted by the binding.
#
# C) SERVICEACCOUNT
#
#   Represents an identity used by workloads running
#   inside Kubernetes Pods.
#
#   Example:
#
#     --serviceaccount=default:my-app-sa
#
#   Explanation:
#
#     default:
#       Namespace containing the ServiceAccount.
#
#     my-app-sa:
#       ServiceAccount name.
#
# ============================================================
# 3. BASIC SYNTAX
# ============================================================
#
# kubectl set subject (-f FILENAME | TYPE NAME) \
#   [--user=username] \
#   [--group=groupname] \
#   [--serviceaccount=namespace:serviceaccountname] \
#   [--dry-run=server|client|none]
#
# TYPE:
#   Resource type: rolebinding or clusterrolebinding.
#
# NAME:
#   Name of the RoleBinding or ClusterRoleBinding.
#
# FILENAME:
#   YAML or JSON file identifying the binding to update.
#
# --user:
#   Adds a user subject.
#
# --group:
#   Adds a group subject.
#
# --serviceaccount:
#   Adds a ServiceAccount subject.
#
# ============================================================
# 4. UNDERSTAND ROLE AND ROLEBINDING
# ============================================================
#
# A Role defines permissions inside one namespace.
#
# Example Role:
#
#   apiVersion: rbac.authorization.k8s.io/v1
#   kind: Role
#   metadata:
#     name: pod-reader
#     namespace: development
#   rules:
#   - apiGroups: [""]
#     resources: ["pods"]
#     verbs: ["get", "list", "watch"]
#
# Explanation:
#
#   apiGroups: [""]
#     The core Kubernetes API group.
#
#   resources: ["pods"]
#     Permissions apply to Pods.
#
#   verbs:
#     get:
#       Read an individual resource.
#
#     list:
#       List resources.
#
#     watch:
#       Watch for resource changes.
#
# A RoleBinding connects subjects to a Role.
#
# Example:
#
#   apiVersion: rbac.authorization.k8s.io/v1
#   kind: RoleBinding
#   metadata:
#     name: pod-reader-binding
#     namespace: development
#   subjects:
#   - kind: User
#     name: alice
#     apiGroup: rbac.authorization.k8s.io
#   roleRef:
#     kind: Role
#     name: pod-reader
#     apiGroup: rbac.authorization.k8s.io
#
# This grants alice the permissions defined by pod-reader
# within the development namespace.
#
# ============================================================
# 5. UNDERSTAND CLUSTERROLE AND CLUSTERROLEBINDING
# ============================================================
#
# A ClusterRole defines permissions that can be used
# across the cluster.
#
# A ClusterRoleBinding grants the referenced ClusterRole
# permissions across the cluster.
#
# Example:
#
#   apiVersion: rbac.authorization.k8s.io/v1
#   kind: ClusterRoleBinding
#   metadata:
#     name: pod-reader-cluster-binding
#   subjects:
#   - kind: User
#     name: alice
#     apiGroup: rbac.authorization.k8s.io
#   roleRef:
#     kind: ClusterRole
#     name: view
#     apiGroup: rbac.authorization.k8s.io
#
# IMPORTANT:
#   A ClusterRoleBinding grants the ClusterRole's permissions
#   at cluster scope.
#
#   A RoleBinding can reference a Role in its namespace
#   or a ClusterRole, but the permissions granted through
#   that RoleBinding are limited to the RoleBinding's namespace.
#
# ============================================================
# 6. ADD A USER TO A ROLEBINDING
# ============================================================
#
# Example:
#
#   kubectl set subject rolebinding admin --user=user1
#
# Explanation:
#
#   rolebinding:
#     Resource type.
#
#   admin:
#     Name of the RoleBinding.
#
#   --user=user1:
#     Adds user1 as a subject.
#
# Practical scenario:
#
#   A developer named alice needs permission to read Pods
#   in the development namespace.
#
#   Add alice to the existing RoleBinding:
#
#     kubectl set subject rolebinding pod-reader-binding \
#       --user=alice \
#       -n development
#
# ============================================================
# 7. ADD MULTIPLE USERS
# ============================================================
#
# Example:
#
#   kubectl set subject rolebinding admin \
#     --user=user1 \
#     --user=user2
#
# Explanation:
#
#   --user=user1:
#     Adds user1.
#
#   --user=user2:
#     Adds user2.
#
# Both users become subjects of the RoleBinding.
#
# Practical scenario:
#
#   Two developers need the same permissions.
#
#   Instead of creating separate RoleBindings,
#   both users can be subjects of one binding.
#
# IMPORTANT:
#   Multiple subjects can share the same RoleBinding,
#   but they all receive the permissions referenced
#   by that binding.
#
# ============================================================
# 8. ADD A GROUP TO A ROLEBINDING
# ============================================================
#
# Example:
#
#   kubectl set subject rolebinding admin \
#     --group=developers
#
# Explanation:
#
#   --group=developers:
#     Adds the developers group as a subject.
#
# Practical scenario:
#
#   Your organization has 20 developers.
#   All developers belong to the developers group.
#
#   Instead of adding every developer individually,
#   grant permissions to the group.
#
#   kubectl set subject rolebinding pod-reader-binding \
#     --group=developers \
#     -n development
#
# Every authenticated user recognized as a member
# of that group receives the permissions from the binding.
#
# ============================================================
# 9. ADD A SERVICEACCOUNT TO A ROLEBINDING
# ============================================================
#
# Example:
#
#   kubectl set subject rolebinding admin \
#     --serviceaccount=default:serviceaccount1
#
# Explanation:
#
#   --serviceaccount:
#     Specifies a ServiceAccount subject.
#
#   default:
#     Namespace of the ServiceAccount.
#
#   serviceaccount1:
#     ServiceAccount name.
#
# Practical scenario:
#
#   An application running inside a Pod needs permission
#   to read ConfigMaps in the default namespace.
#
#   Add its ServiceAccount to the existing RoleBinding:
#
#     kubectl set subject rolebinding config-reader \
#       --serviceaccount=default:my-app-sa
#
# IMPORTANT:
#   The ServiceAccount must exist in the namespace
#   specified in the subject.
#
# ============================================================
# 10. UPDATE A CLUSTERROLEBINDING
# ============================================================
#
# Example from the documentation:
#
#   kubectl set subject clusterrolebinding admin \
#     --serviceaccount=namespace:serviceaccount1
#
# Explanation:
#
#   clusterrolebinding:
#     Resource type.
#
#   admin:
#     Name of the ClusterRoleBinding.
#
#   --serviceaccount=namespace:serviceaccount1:
#     Adds the ServiceAccount named serviceaccount1
#     from the namespace named namespace.
#
# Practical scenario:
#
#   A monitoring application needs permissions granted
#   by an existing ClusterRole.
#
#   Add its ServiceAccount to the ClusterRoleBinding:
#
#     kubectl set subject clusterrolebinding monitoring-access \
#       --serviceaccount=monitoring:prometheus-sa
#
# IMPORTANT:
#   A ClusterRoleBinding can grant cluster-wide permissions.
#   Be careful when adding users, groups, or ServiceAccounts.
#
# ============================================================
# 11. ADD MULTIPLE SUBJECT TYPES
# ============================================================
#
# Example:
#
#   kubectl set subject rolebinding admin \
#     --user=user1 \
#     --user=user2 \
#     --group=developers
#
# This adds:
#
#   User: user1
#   User: user2
#   Group: developers
#
# You can also combine subject types:
#
#   kubectl set subject rolebinding app-access \
#     --user=alice \
#     --group=developers \
#     --serviceaccount=default:my-app-sa
#
# IMPORTANT:
#   All subjects receive the permissions associated
#   with the binding.
#
# ============================================================
# 12. IMPORTANT: THIS COMMAND UPDATES SUBJECTS
# ============================================================
#
# The subjects field in a RoleBinding looks like:
#
#   subjects:
#   - kind: User
#     name: alice
#     apiGroup: rbac.authorization.k8s.io
#   - kind: Group
#     name: developers
#     apiGroup: rbac.authorization.k8s.io
#
# A ServiceAccount subject looks like:
#
#   - kind: ServiceAccount
#     name: my-app-sa
#     namespace: default
#
# kubectl set subject updates this subject information.
#
# IMPORTANT:
#   Do not confuse this with changing the Role's permissions.
#
#   To change WHAT operations are allowed:
#     Edit the Role or ClusterRole.
#
#   To change WHO receives those permissions:
#     Update the RoleBinding or ClusterRoleBinding subjects.
#
# ============================================================
# 13. PRACTICAL SCENARIO: ADD A NEW DEVELOPER
# ============================================================
#
# Situation:
#
#   You already have:
#
#     Role: pod-reader
#     RoleBinding: pod-reader-binding
#
#   The binding currently grants access to user1.
#
#   A new developer named user2 joins the team.
#
# STEP 1: Check the existing RoleBinding.
#
#   kubectl get rolebinding pod-reader-binding \
#     -n development -o yaml
#
# STEP 2: Add user2.
#
#   kubectl set subject rolebinding pod-reader-binding \
#     --user=user2 \
#     -n development
#
# STEP 3: Verify the subjects.
#
#   kubectl get rolebinding pod-reader-binding \
#     -n development -o yaml
#
# STEP 4: Check the permission.
#
#   kubectl auth can-i list pods \
#     --as=user2 \
#     -n development
#
# Expected result:
#
#   yes
#
# This assumes the Role grants list access to Pods
# and the authentication/RBAC configuration recognizes user2.
#
# ============================================================
# 14. PRACTICAL SCENARIO: ADD A GROUP
# ============================================================
#
# Situation:
#
#   All members of the developers group need permission
#   to read Pods in the development namespace.
#
# Command:
#
#   kubectl set subject rolebinding pod-reader-binding \
#     --group=developers \
#     -n development
#
# Verify:
#
#   kubectl get rolebinding pod-reader-binding \
#     -n development -o yaml
#
# Check group permission using impersonation:
#
#   kubectl auth can-i list pods \
#     --as=user1 \
#     --as-group=developers \
#     -n development
#
# IMPORTANT:
#   This checks authorization using the supplied identity
#   and group information.
#
#   The actual authentication system must supply the
#   appropriate group membership during real user requests.
#
# ============================================================
# 15. PRACTICAL SCENARIO: ADD A SERVICEACCOUNT
# ============================================================
#
# Situation:
#
#   An application runs in the monitoring namespace.
#
#   Its ServiceAccount is:
#
#     prometheus-sa
#
#   An existing RoleBinding grants access to the required
#   monitoring resources.
#
# Add the ServiceAccount:
#
#   kubectl set subject rolebinding monitoring-reader \
#     --serviceaccount=monitoring:prometheus-sa \
#     -n monitoring
#
# Verify:
#
#   kubectl get rolebinding monitoring-reader \
#     -n monitoring -o yaml
#
# Check permission:
#
#   kubectl auth can-i get pods \
#     --as=system:serviceaccount:monitoring:prometheus-sa \
#     -n monitoring
#
# ============================================================
# 16. UPDATE USING A YAML FILE
# ============================================================
#
# Example:
#
#   kubectl set subject -f rolebinding.yaml --user=alice
#
# Explanation:
#
#   -f rolebinding.yaml:
#     Identifies the RoleBinding using a file.
#
#   --user=alice:
#     Adds alice as a subject.
#
# You can also process a directory:
#
#   kubectl set subject -f ./rbac/
#
# With a subject option:
#
#   kubectl set subject -f ./rbac/ --group=developers
#
# Recursive processing:
#
#   kubectl set subject -f ./rbac/ \
#     --recursive \
#     --group=developers
#
# ============================================================
# 17. LOCAL MODE
# ============================================================
#
# Example from the documentation:
#
#   kubectl create rolebinding admin \
#     --role=admin \
#     --user=admin \
#     -o yaml \
#     --dry-run=client |
#   kubectl set subject --local -f - \
#     --user=foo \
#     -o yaml
#
# Explanation:
#
#   kubectl create rolebinding:
#     Generates a RoleBinding definition.
#
#   admin:
#     RoleBinding name.
#
#   --role=admin:
#     References the Role named admin.
#
#   --user=admin:
#     Initially adds admin as a subject.
#
#   -o yaml:
#     Prints the generated RoleBinding as YAML.
#
#   --dry-run=client:
#     Does not create the RoleBinding in the cluster.
#
#   |:
#     Sends the YAML output to the next command.
#
#   --local:
#     Updates the YAML locally without contacting the API server.
#
#   -f -:
#     Reads input from standard input (the pipeline).
#
#   --user=foo:
#     Adds foo as a subject.
#
#   -o yaml:
#     Prints the updated RoleBinding as YAML.
#
# RESULT:
#
#   The generated YAML contains both subjects:
#
#     admin
#     foo
#
# IMPORTANT:
#   This pipeline only generates YAML.
#   It does not save the RoleBinding to the cluster.
#
#   To create it afterward, save the output and run:
#
#     kubectl apply -f rolebinding.yaml
#
# ============================================================
# 18. DRY RUN
# ============================================================
#
# --dry-run controls whether the change is persisted.
#
# Accepted values:
#
#   none
#   client
#   server
#
# A) NORMAL UPDATE
#
#   kubectl set subject rolebinding admin --user=alice
#
#   none:
#     Normal operation.
#     The updated binding is persisted in the cluster.
#
# B) CLIENT DRY RUN
#
#   kubectl set subject rolebinding admin \
#     --user=alice \
#     --dry-run=client \
#     -o yaml
#
#   client:
#     Processes the change locally and prints the result.
#
# C) SERVER DRY RUN
#
#   kubectl set subject rolebinding admin \
#     --user=alice \
#     --dry-run=server \
#     -o yaml
#
#   server:
#     Sends a dry-run request to the API server.
#     The server processes the request without persisting it.
#
# IMPORTANT:
#   Dry-run does not permanently update the binding.
#
# ============================================================
# 19. OPTIONS AND FLAGS
# ============================================================
#
# ------------------------------------------------------------
# --all
# ------------------------------------------------------------
#
# Description:
#   Selects all resources of the specified resource type
#   in the namespace of that resource type.
#
# Example:
#
#   kubectl set subject rolebinding --all \
#     --group=developers
#
# Meaning:
#   Selects all RoleBindings in the current namespace
#   and adds the developers group.
#
# IMPORTANT:
#   This can modify multiple bindings.
#   Review the target resources before using it.
#
# ------------------------------------------------------------
# --allow-missing-template-keys
# ------------------------------------------------------------
#
# Default: true
#
# Description:
#   Controls whether missing keys in output templates
#   should be ignored.
#
# Applies only to Go template and JSONPath output formats.
#
# true:
#   Ignore missing template keys.
#
# false:
#   Report an error when a referenced key is missing.
#
# ------------------------------------------------------------
# --dry-run
# ------------------------------------------------------------
#
# Default: none
#
# Accepted values:
#
#   none
#   client
#   server
#
# none:
#   Normal operation; persist the update.
#
# client:
#   Process locally without persisting the resource.
#
# server:
#   Submit a dry-run request to the API server.
#
# ------------------------------------------------------------
# --field-manager
# ------------------------------------------------------------
#
# Default: kubectl-set
#
# Description:
#   Specifies the manager name used to track field ownership.
#
# Example:
#
#   kubectl set subject rolebinding admin \
#     --user=alice \
#     --field-manager=rbac-manager
#
# Useful when multiple tools manage Kubernetes resources.
#
# ------------------------------------------------------------
# -f, --filename
# ------------------------------------------------------------
#
# Description:
#   Specifies a file, directory, or URL identifying
#   the RoleBinding or ClusterRoleBinding.
#
# Example:
#
#   kubectl set subject -f rolebinding.yaml --user=alice
#
# ------------------------------------------------------------
# --group
# ------------------------------------------------------------
#
# Description:
#   Specifies one or more groups to add as subjects.
#
# Accepts multiple values.
#
# Example:
#
#   kubectl set subject rolebinding admin \
#     --group=developers \
#     --group=testing
#
# Both groups are added as subjects.
#
# ------------------------------------------------------------
# -h, --help
# ------------------------------------------------------------
#
# Description:
#   Displays help information.
#
# Example:
#
#   kubectl set subject --help
#
# ------------------------------------------------------------
# -k, --kustomize
# ------------------------------------------------------------
#
# Description:
#   Processes a directory containing a Kustomization file.
#
# Example:
#
#   kubectl set subject -k ./overlays/production \
#     --group=developers
#
# IMPORTANT:
#   Cannot be used together with -f or -R.
#
# ------------------------------------------------------------
# --local
# ------------------------------------------------------------
#
# Description:
#   Processes the binding locally.
#   Does not contact the Kubernetes API server.
#
# Example:
#
#   kubectl set subject -f rolebinding.yaml \
#     --user=alice \
#     --local \
#     -o yaml
#
# ------------------------------------------------------------
# -o, --output
# ------------------------------------------------------------
#
# Description:
#   Specifies the output format.
#
# Supported formats:
#
#   json
#   yaml
#   kyaml
#   name
#   go-template
#   go-template-file
#   template
#   templatefile
#   jsonpath
#   jsonpath-as-json
#   jsonpath-file
#
# YAML example:
#
#   kubectl set subject rolebinding admin \
#     --user=alice \
#     --dry-run=client \
#     -o yaml
#
# ------------------------------------------------------------
# -R, --recursive
# ------------------------------------------------------------
#
# Description:
#   Recursively processes files inside the directory
#   specified using -f.
#
# Example:
#
#   kubectl set subject -f ./rbac/ \
#     --recursive \
#     --group=developers
#
# Useful when RBAC manifests are stored in nested directories.
#
# ------------------------------------------------------------
# -l, --selector
# ------------------------------------------------------------
#
# Description:
#   Selects resources based on labels.
#
# Supported operators:
#
#   =
#   ==
#   !=
#   in
#   notin
#
# Multiple requirements are combined using AND logic.
#
# Example:
#
#   kubectl set subject rolebinding \
#     -l environment=development \
#     --group=developers
#
# Meaning:
#   Selects RoleBindings with the label:
#
#     environment=development
#
# Another example:
#
#   kubectl set subject rolebinding \
#     -l 'environment in (development,testing)' \
#     --group=developers
#
# IMPORTANT:
#   A label selector filters RoleBinding or ClusterRoleBinding
#   objects. It does not select users or groups.
#
# ------------------------------------------------------------
# --serviceaccount
# ------------------------------------------------------------
#
# Description:
#   Adds one or more ServiceAccounts as subjects.
#
# Format:
#
#   namespace:serviceaccountname
#
# Example:
#
#   kubectl set subject rolebinding app-access \
#     --serviceaccount=default:my-app-sa
#
# Multiple ServiceAccounts:
#
#   kubectl set subject rolebinding app-access \
#     --serviceaccount=default:my-app-sa \
#     --serviceaccount=monitoring:prometheus-sa
#
# ------------------------------------------------------------
# --show-managed-fields
# ------------------------------------------------------------
#
# Description:
#   Includes managedFields information in JSON or YAML output.
#
# Example:
#
#   kubectl set subject rolebinding admin \
#     --user=alice \
#     --dry-run=client \
#     -o yaml \
#     --show-managed-fields
#
# managedFields contains information about field ownership.
#
# ------------------------------------------------------------
# --template
# ------------------------------------------------------------
#
# Description:
#   Specifies a Go template string or template file.
#
# Used with:
#
#   -o go-template
#   -o go-template-file
#
# Example:
#
#   kubectl set subject rolebinding admin \
#     --user=alice \
#     --dry-run=client \
#     -o go-template \
#     --template='{{.metadata.name}}'
#
# Prints the binding name.
#
# ------------------------------------------------------------
# --user
# ------------------------------------------------------------
#
# Description:
#   Adds one or more usernames as subjects.
#
# Example:
#
#   kubectl set subject rolebinding admin \
#     --user=alice
#
# Multiple users:
#
#   kubectl set subject rolebinding admin \
#     --user=alice \
#     --user=bob
#
# ------------------------------------------------------------
# GENERAL KUBECTL FLAGS
# ------------------------------------------------------------
#
# The following are commonly used kubectl-wide options.
# They are not listed as command-specific options in the
# supplied set subject documentation.
#
# -n, --namespace:
#   Selects the namespace containing the RoleBinding.
#
# Example:
#
#   kubectl set subject rolebinding admin \
#     --user=alice \
#     -n development
#
# --context:
#   Selects the kubeconfig context.
#
# Example:
#
#   kubectl --context=production \
#     set subject clusterrolebinding admin \
#     --user=alice
#
# IMPORTANT:
#   ClusterRoleBindings are cluster-scoped.
#   A namespace does not contain a ClusterRoleBinding.
#
# ============================================================
# 20. VERIFY THE SUBJECTS
# ============================================================
#
# View a RoleBinding:
#
#   kubectl get rolebinding admin -o yaml
#
# View a RoleBinding in a specific namespace:
#
#   kubectl get rolebinding admin -n development -o yaml
#
# View a ClusterRoleBinding:
#
#   kubectl get clusterrolebinding admin -o yaml
#
# List RoleBindings:
#
#   kubectl get rolebindings
#
# List ClusterRoleBindings:
#
#   kubectl get clusterrolebindings
#
# Display only the subjects:
#
#   kubectl get rolebinding admin \
#     -o jsonpath='{.subjects}'
#
# Display subjects in readable YAML:
#
#   kubectl get rolebinding admin \
#     -o jsonpath='{.subjects[*]}'
#
# ============================================================
# 21. CHECK WHETHER A SUBJECT HAS PERMISSION
# ============================================================
#
# Use kubectl auth can-i to check authorization.
#
# Check a user:
#
#   kubectl auth can-i list pods --as=alice \
#     -n development
#
# Check a group:
#
#   kubectl auth can-i list pods \
#     --as=user1 \
#     --as-group=developers \
#     -n development
#
# Check a ServiceAccount:
#
#   kubectl auth can-i list pods \
#     --as=system:serviceaccount:default:my-app-sa \
#     -n default
#
# Expected output:
#
#   yes
#
# or:
#
#   no
#
# IMPORTANT:
#   The caller performing impersonation must have permission
#   to impersonate the specified user or group.
#
#   A successful authorization check does not guarantee
#   that the application itself can connect to the API server.
#
# ============================================================
# 22. COMMON ERRORS AND TROUBLESHOOTING
# ============================================================
#
# ERROR 1: RoleBinding not found
#
# Possible reason:
#   The binding name is incorrect or it is in another namespace.
#
# Check:
#
#   kubectl get rolebindings -A
#
# Retry with the correct namespace:
#
#   kubectl set subject rolebinding admin \
#     --user=alice \
#     -n development
#
# ------------------------------------------------------------
# ERROR 2: ServiceAccount does not exist
#
# Possible reason:
#   The specified namespace or ServiceAccount name is incorrect.
#
# Check:
#
#   kubectl get serviceaccounts -n default
#
# Create if necessary:
#
#   kubectl create serviceaccount my-app-sa -n default
#
# ------------------------------------------------------------
# ERROR 3: User still cannot access Pods
#
# Possible reasons:
#
#   - The Role does not grant the required permission.
#   - The binding references a different Role.
#   - The subject name does not match the authenticated identity.
#   - The user is not actually a member of the specified group.
#   - The RoleBinding is in the wrong namespace.
#
# Check the Role:
#
#   kubectl get role pod-reader -n development -o yaml
#
# Check the RoleBinding:
#
#   kubectl get rolebinding pod-reader-binding \
#     -n development -o yaml
#
# Check authorization:
#
#   kubectl auth can-i list pods \
#     --as=alice \
#     -n development
#
# ------------------------------------------------------------
# ERROR 4: Unexpectedly broad access
#
# Possible reason:
#   A subject was added to a ClusterRoleBinding that references
#   a powerful ClusterRole.
#
# Check:
#
#   kubectl get clusterrolebinding admin -o yaml
#
# Inspect the referenced ClusterRole:
#
#   kubectl get clusterrole ROLE_NAME -o yaml
#
# IMPORTANT:
#   Review ClusterRoleBinding changes carefully.
#   They can grant permissions across the entire cluster.
#
# ============================================================
# 23. IMPORTANT DIFFERENCE: SET SUBJECT VS SET ROLE
# ============================================================
#
# kubectl set subject:
#
#   Changes WHO receives permissions.
#
#   Example:
#
#     kubectl set subject rolebinding admin --user=alice
#
# kubectl set role:
#
#   Changes the Role or ClusterRole referenced by a binding.
#
#   This changes WHICH permission rules are granted.
#
# kubectl create rolebinding:
#
#   Creates a new RoleBinding.
#
# kubectl create clusterrolebinding:
#
#   Creates a new ClusterRoleBinding.
#
# kubectl auth can-i:
#
#   Checks whether an identity is authorized to perform
#   a particular operation.
#
# ============================================================
# 24. IMPORTANT DIFFERENCE: ROLEBINDING VS CLUSTERROLEBINDING
# ============================================================
#
# ROLEBINDING:
#
#   - Namespace-scoped.
#   - Grants permissions within its namespace.
#   - Can reference a Role or ClusterRole.
#
# Example:
#
#   kubectl set subject rolebinding pod-reader \
#     --user=alice \
#     -n development
#
# CLUSTERROLEBINDING:
#
#   - Cluster-scoped.
#   - Grants the referenced ClusterRole permissions
#     at cluster scope.
#
# Example:
#
#   kubectl set subject clusterrolebinding cluster-reader \
#     --user=alice
#
# IMPORTANT:
#   Do not use a ClusterRoleBinding when the user only needs
#   access within one namespace.
#   A RoleBinding referencing a ClusterRole may be sufficient.
#
# ============================================================
# 25. QUICK COMMAND CHEAT SHEET
# ============================================================
#
# Add a user:
#
#   kubectl set subject rolebinding admin --user=alice
#
# Add multiple users:
#
#   kubectl set subject rolebinding admin \
#     --user=alice --user=bob
#
# Add a group:
#
#   kubectl set subject rolebinding admin --group=developers
#
# Add multiple groups:
#
#   kubectl set subject rolebinding admin \
#     --group=developers --group=testing
#
# Add a ServiceAccount:
#
#   kubectl set subject rolebinding admin \
#     --serviceaccount=default:my-app-sa
#
# Update ClusterRoleBinding:
#
#   kubectl set subject clusterrolebinding admin \
#     --user=alice
#
# Add different subject types:
#
#   kubectl set subject rolebinding admin \
#     --user=alice \
#     --group=developers \
#     --serviceaccount=default:my-app-sa
#
# Update in a namespace:
#
#   kubectl set subject rolebinding admin \
#     --user=alice \
#     -n development
#
# Update using a file:
#
#   kubectl set subject -f rolebinding.yaml --user=alice
#
# Preview locally:
#
#   kubectl set subject -f rolebinding.yaml \
#     --user=alice \
#     --local \
#     -o yaml
#
# Client dry run:
#
#   kubectl set subject rolebinding admin \
#     --user=alice \
#     --dry-run=client -o yaml
#
# Server dry run:
#
#   kubectl set subject rolebinding admin \
#     --user=alice \
#     --dry-run=server -o yaml
#
# Verify RoleBinding:
#
#   kubectl get rolebinding admin -o yaml
#
# Verify ClusterRoleBinding:
#
#   kubectl get clusterrolebinding admin -o yaml
#
# Check user permission:
#
#   kubectl auth can-i list pods --as=alice
#
# ============================================================
# 26. IMPORTANT TAKEAWAYS
# ============================================================
#
# 1. kubectl set subject updates RoleBinding or
#    ClusterRoleBinding subjects.
#
# 2. Subjects can be users, groups, or ServiceAccounts.
#
# 3. --user adds a user.
#
# 4. --group adds a group.
#
# 5. --serviceaccount adds a ServiceAccount.
#
# 6. Multiple subjects can be supplied in one command.
#
# 7. RoleBinding grants permissions within one namespace.
#
# 8. ClusterRoleBinding grants ClusterRole permissions
#    at cluster scope.
#
# 9. This command changes WHO receives permissions,
#    not WHAT permissions are granted.
#
# 10. Use kubectl auth can-i to verify authorization.
#
# ============================================================
# END OF KUBECTL SET SUBJECT GUIDE
# ============================================================
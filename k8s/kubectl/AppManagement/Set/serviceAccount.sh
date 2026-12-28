#!/bin/bash

# ============================================================
# KUBECTL SET SERVICEACCOUNT
# ============================================================
#
# PURPOSE:
#   kubectl set serviceaccount updates the ServiceAccount
#   assigned to a Pod template.
#
#   A ServiceAccount provides an identity for processes running
#   inside Kubernetes Pods.
#
#   Applications running inside a Pod can use this identity
#   when communicating with the Kubernetes API server.
#
# COMMON USE CASES:
#   - Assign a dedicated ServiceAccount to an application.
#   - Change the identity used by a Deployment.
#   - Give an application access to specific Kubernetes resources.
#   - Replace the default ServiceAccount with a custom one.
#   - Improve security by following least-privilege access.
#
# SUPPORTED RESOURCES:
#   replicationcontroller (rc)
#   deployment (deploy)
#   daemonset (ds)
#   job
#   replicaset (rs)
#   statefulset
#
# IMPORTANT:
#   This command updates the Pod template.
#   For controllers such as Deployments, this normally triggers
#   a rollout and creates replacement Pods.
#
# ============================================================
# 1. BASIC SYNTAX
# ============================================================
#
# kubectl set serviceaccount (-f FILENAME | TYPE NAME) SERVICE_ACCOUNT
#
# TYPE:
#   Kubernetes resource type.
#
# NAME:
#   Name of the resource.
#
# FILENAME:
#   YAML or JSON file identifying the resource.
#
# SERVICE_ACCOUNT:
#   Name of the ServiceAccount to assign to the Pod template.
#
# Example:
#
#   kubectl set serviceaccount deployment nginx-deployment \
#     serviceaccount1
#
# Explanation:
#
#   deployment:
#     Resource type.
#
#   nginx-deployment:
#     Name of the Deployment.
#
#   serviceaccount1:
#     New ServiceAccount assigned to its Pod template.
#
# ============================================================
# 2. UNDERSTAND WHAT A SERVICEACCOUNT IS
# ============================================================
#
# A ServiceAccount is a Kubernetes identity used by applications
# and processes running inside Pods.
#
# Example:
#
#   apiVersion: v1
#   kind: ServiceAccount
#   metadata:
#     name: my-app-sa
#
# This creates a ServiceAccount named:
#
#   my-app-sa
#
# A Pod can use this identity:
#
#   apiVersion: v1
#   kind: Pod
#   metadata:
#     name: my-app
#   spec:
#     serviceAccountName: my-app-sa
#     containers:
#     - name: app
#       image: nginx
#
# Important field:
#
#   serviceAccountName: my-app-sa
#
# This tells Kubernetes which ServiceAccount the Pod should use.
#
# ============================================================
# 3. WHY DO APPLICATIONS NEED SERVICEACCOUNTS?
# ============================================================
#
# Imagine an application running inside a Pod needs to:
#
#   - Read information about Pods.
#   - Check Deployment status.
#   - Read ConfigMaps.
#   - Communicate with the Kubernetes API.
#
# The application may need a Kubernetes identity
# with appropriate permissions.
#
# A ServiceAccount provides that identity.
#
# Example architecture:
#
#   Application Pod
#        |
#        | Uses ServiceAccount
#        v
#   my-app-sa
#        |
#        | Permissions provided through RBAC
#        v
#   Kubernetes API Server
#
# IMPORTANT:
#   A ServiceAccount provides an identity.
#   It does not automatically grant permission to perform
#   every Kubernetes operation.
#
#   Permissions are controlled separately through RBAC,
#   such as Roles, ClusterRoles, RoleBindings,
#   and ClusterRoleBindings.
#
# ============================================================
# 4. CREATE A SERVICEACCOUNT
# ============================================================
#
# Before assigning a ServiceAccount, create it if it does
# not already exist.
#
# Command:
#
#   kubectl create serviceaccount my-app-sa
#
# Explanation:
#
#   serviceaccount:
#     Resource type being created.
#
#   my-app-sa:
#     Name of the new ServiceAccount.
#
# Check ServiceAccounts:
#
#   kubectl get serviceaccounts
#
# Short form:
#
#   kubectl get sa
#
# Describe a ServiceAccount:
#
#   kubectl describe serviceaccount my-app-sa
#
# View its YAML:
#
#   kubectl get serviceaccount my-app-sa -o yaml
#
# IMPORTANT:
#   ServiceAccounts are namespace-scoped.
#   A ServiceAccount in one namespace cannot be directly
#   referenced by a Pod in another namespace.
#
# ============================================================
# 5. UPDATE A DEPLOYMENT'S SERVICEACCOUNT
# ============================================================
#
# Example:
#
#   kubectl set serviceaccount deployment nginx-deployment \
#     serviceaccount1
#
# Explanation:
#
#   deployment nginx-deployment:
#     Selects the Deployment named nginx-deployment.
#
#   serviceaccount1:
#     Assigns this ServiceAccount to the Deployment's Pod template.
#
# Conceptual Deployment YAML before:
#
#   spec:
#     template:
#       spec:
#         containers:
#         - name: nginx
#           image: nginx
#
# Conceptual Deployment YAML after:
#
#   spec:
#     template:
#       spec:
#         serviceAccountName: serviceaccount1
#         containers:
#         - name: nginx
#           image: nginx
#
# Practical scenario:
#
#   Your application currently uses the default ServiceAccount.
#   You created a dedicated ServiceAccount called my-app-sa.
#
#   Assign it to the Deployment:
#
#     kubectl set serviceaccount deployment my-app \
#       my-app-sa
#
# ============================================================
# 6. UPDATE DIFFERENT RESOURCE TYPES
# ============================================================
#
# Deployment:
#
#   kubectl set serviceaccount deployment nginx-deployment \
#     my-app-sa
#
# DaemonSet:
#
#   kubectl set serviceaccount daemonset log-agent \
#     log-agent-sa
#
# StatefulSet:
#
#   kubectl set serviceaccount statefulset database \
#     database-sa
#
# Job:
#
#   kubectl set serviceaccount job backup-job \
#     backup-sa
#
# ReplicaSet:
#
#   kubectl set serviceaccount replicaset frontend-rs \
#     frontend-sa
#
# ReplicationController:
#
#   kubectl set serviceaccount replicationcontroller frontend \
#     frontend-sa
#
# IMPORTANT:
#   The specified ServiceAccount must exist in the same namespace
#   as the workload when the Pod is created.
#
# ============================================================
# 7. UPDATE SERVICEACCOUNT USING A YAML FILE
# ============================================================
#
# Example:
#
#   kubectl set serviceaccount -f nginx-deployment.yaml \
#     my-app-sa
#
# Explanation:
#
#   -f nginx-deployment.yaml:
#     Identifies the resource using a YAML file.
#
#   my-app-sa:
#     New ServiceAccount assigned to its Pod template.
#
# You can also use a directory:
#
#   kubectl set serviceaccount -f ./manifests/ my-app-sa
#
# Recursive example:
#
#   kubectl set serviceaccount -f ./manifests/ \
#     --recursive my-app-sa
#
# ============================================================
# 8. USE THE SHORT COMMAND ALIAS
# ============================================================
#
# The command supports the abbreviation:
#
#   kubectl set sa
#
# Example:
#
#   kubectl set sa deployment nginx-deployment my-app-sa
#
# This is equivalent to:
#
#   kubectl set serviceaccount deployment nginx-deployment \
#     my-app-sa
#
# ============================================================
# 9. LOCAL MODE
# ============================================================
#
# Example:
#
#   kubectl set sa -f nginx-deployment.yaml my-app-sa \
#     --local -o yaml
#
# Explanation:
#
#   --local:
#     Processes the resource locally.
#     Does not contact the Kubernetes API server.
#
#   -f nginx-deployment.yaml:
#     Reads the resource definition from a local file.
#
#   my-app-sa:
#     Sets the ServiceAccount name.
#
#   -o yaml:
#     Prints the modified resource as YAML.
#
# Practical scenario:
#
#   You have a Deployment manifest on your laptop.
#   You want to update its ServiceAccount field and inspect
#   the resulting YAML without modifying the cluster.
#
# IMPORTANT:
#   Local mode does not retrieve the latest live resource.
#   It operates on the local resource definition.
#
# ============================================================
# 10. DRY RUN
# ============================================================
#
# --dry-run controls whether the update is persisted.
#
# Default:
#   none
#
# Accepted values:
#
#   none
#   client
#   server
#
# A) NORMAL UPDATE
#
#   kubectl set serviceaccount deployment nginx-deployment \
#     my-app-sa
#
#   none:
#     Normal operation.
#     The update is sent to the API server and persisted.
#
# B) CLIENT DRY RUN
#
#   kubectl set serviceaccount deployment nginx-deployment \
#     my-app-sa \
#     --dry-run=client -o yaml
#
#   client:
#     Processes the change locally and prints the result.
#     Does not persist the update to the cluster.
#
# C) SERVER DRY RUN
#
#   kubectl set serviceaccount deployment nginx-deployment \
#     my-app-sa \
#     --dry-run=server -o yaml
#
#   server:
#     Sends a dry-run request to the API server.
#     The server processes the request without persisting it.
#
# IMPORTANT:
#   A dry run does not actually change the workload's
#   ServiceAccount configuration in the cluster.
#
# ============================================================
# 11. PRACTICAL SCENARIO: USE A DEDICATED SERVICEACCOUNT
# ============================================================
#
# Situation:
#
#   You have an application Deployment named my-app.
#   It currently uses the default ServiceAccount.
#
#   You want to assign a dedicated ServiceAccount.
#
# STEP 1: Check the existing ServiceAccounts.
#
#   kubectl get serviceaccounts
#
# STEP 2: Create a dedicated ServiceAccount.
#
#   kubectl create serviceaccount my-app-sa
#
# STEP 3: Assign it to the Deployment.
#
#   kubectl set serviceaccount deployment my-app my-app-sa
#
# STEP 4: Check the Deployment.
#
#   kubectl get deployment my-app -o yaml
#
# Look for:
#
#   spec:
#     template:
#       spec:
#         serviceAccountName: my-app-sa
#
# STEP 5: Wait for the rollout.
#
#   kubectl rollout status deployment/my-app
#
# STEP 6: Check the new Pods.
#
#   kubectl get pods
#
# STEP 7: Inspect a Pod.
#
#   kubectl describe pod POD_NAME
#
# ============================================================
# 12. UNDERSTAND SERVICEACCOUNT AND RBAC
# ============================================================
#
# IMPORTANT:
#   Assigning a ServiceAccount does not automatically give
#   the application permissions to access Kubernetes resources.
#
# You normally need RBAC permissions.
#
# Example ServiceAccount:
#
#   kubectl create serviceaccount pod-reader
#
# Example Role:
#
#   apiVersion: rbac.authorization.k8s.io/v1
#   kind: Role
#   metadata:
#     name: pod-reader
#   rules:
#   - apiGroups: [""]
#     resources: ["pods"]
#     verbs: ["get", "list", "watch"]
#
# This Role allows the holder to:
#
#   get:
#     Read a specific Pod.
#
#   list:
#     List Pods.
#
#   watch:
#     Watch for Pod changes.
#
# Example RoleBinding:
#
#   apiVersion: rbac.authorization.k8s.io/v1
#   kind: RoleBinding
#   metadata:
#     name: pod-reader-binding
#   subjects:
#   - kind: ServiceAccount
#     name: pod-reader
#     namespace: default
#   roleRef:
#     kind: Role
#     name: pod-reader
#     apiGroup: rbac.authorization.k8s.io
#
# Apply the Role and RoleBinding:
#
#   kubectl apply -f role.yaml
#
#   kubectl apply -f rolebinding.yaml
#
# Assign the ServiceAccount:
#
#   kubectl set serviceaccount deployment my-app pod-reader
#
# Check whether the ServiceAccount can list Pods:
#
#   kubectl auth can-i list pods \
#     --as=system:serviceaccount:default:pod-reader
#
# Expected result:
#
#   yes
#
# IMPORTANT:
#   This example assumes the RoleBinding and ServiceAccount
#   are in the default namespace.
#
# ============================================================
# 13. UNDERSTAND THE DEFAULT SERVICEACCOUNT
# ============================================================
#
# Every namespace normally has a ServiceAccount named:
#
#   default
#
# If a Pod does not specify serviceAccountName,
# Kubernetes normally assigns the namespace's default
# ServiceAccount.
#
# Example:
#
#   kubectl get serviceaccount default
#
# Assign the default ServiceAccount explicitly:
#
#   kubectl set serviceaccount deployment my-app default
#
# IMPORTANT:
#   The default ServiceAccount is not automatically granted
#   broad permissions.
#
#   Its actual permissions depend on RBAC bindings
#   and other cluster configuration.
#
# ============================================================
# 14. UNDERSTAND AUTOMATIC SERVICEACCOUNT TOKEN MOUNTING
# ============================================================
#
# Kubernetes can provide a ServiceAccount token to a Pod
# so that applications can authenticate to the API server.
#
# Modern Kubernetes commonly uses projected, short-lived
# ServiceAccount tokens.
#
# The Pod setting:
#
#   automountServiceAccountToken
#
# Controls automatic token mounting.
#
# It can be specified on:
#
#   ServiceAccount:
#     automountServiceAccountToken: false
#
# Or on the Pod template:
#
#   spec:
#     automountServiceAccountToken: false
#
# IMPORTANT:
#   Changing the ServiceAccount using kubectl set serviceaccount
#   does not itself change the token-mounting setting.
#
#   Also, assigning a ServiceAccount does not necessarily mean
#   the application needs API access.
#
#   For workloads that do not need Kubernetes API access,
#   consider disabling automatic token mounting.
#
# ============================================================
# 15. NAMESPACE CONSIDERATIONS
# ============================================================
#
# ServiceAccounts are namespace-scoped.
#
# Example:
#
#   Namespace: development
#   ServiceAccount: app-sa
#
#   Namespace: production
#   ServiceAccount: app-sa
#
# These are two separate ServiceAccount objects.
#
# A Deployment in development must use a ServiceAccount
# available in development.
#
# Check ServiceAccounts in a namespace:
#
#   kubectl get serviceaccounts -n development
#
# Update a Deployment in a namespace:
#
#   kubectl set serviceaccount deployment my-app app-sa \
#     -n development
#
# IMPORTANT:
#   The -n / --namespace flag is a general kubectl option.
#   It selects the namespace in which the resource is found.
#
# ============================================================
# 16. OPTIONS AND FLAGS
# ============================================================
#
# ------------------------------------------------------------
# --all
# ------------------------------------------------------------
#
# Description:
#   Selects all resources of the specified resource type
#   in the current namespace.
#
# Example:
#
#   kubectl set serviceaccount deployment \
#     --all \
#     my-app-sa
#
# Meaning:
#   Selects all Deployments in the current namespace
#   and updates their Pod templates to use my-app-sa.
#
# IMPORTANT:
#   This can affect many workloads.
#   Check the target resources before using --all.
#
# ------------------------------------------------------------
# --allow-missing-template-keys
# ------------------------------------------------------------
#
# Default: true
#
# Description:
#   Controls whether missing fields or map keys in a template
#   should cause an error.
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
#   Process locally and print the resulting object.
#
# server:
#   Send a dry-run request to the API server without persisting it.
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
#   kubectl set serviceaccount deployment my-app my-app-sa \
#     --field-manager=serviceaccount-manager
#
# Useful when multiple tools or automation systems manage
# Kubernetes resources.
#
# ------------------------------------------------------------
# -f, --filename
# ------------------------------------------------------------
#
# Description:
#   Identifies resources using a filename, directory, or URL.
#
# Example:
#
#   kubectl set serviceaccount -f deployment.yaml my-app-sa
#
# ------------------------------------------------------------
# -h, --help
# ------------------------------------------------------------
#
# Description:
#   Displays help information for the set serviceaccount command.
#
# Example:
#
#   kubectl set serviceaccount --help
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
#   kubectl set serviceaccount -k ./overlays/production my-app-sa
#
# IMPORTANT:
#   Cannot be used together with -f or -R.
#
# ------------------------------------------------------------
# --local
# ------------------------------------------------------------
#
# Description:
#   Processes the resource locally without contacting
#   the Kubernetes API server.
#
# Example:
#
#   kubectl set serviceaccount -f deployment.yaml my-app-sa \
#     --local -o yaml
#
# Useful for modifying and previewing local resource definitions.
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
#   kubectl set serviceaccount deployment my-app my-app-sa \
#     --dry-run=client -o yaml
#
# JSON example:
#
#   kubectl set serviceaccount deployment my-app my-app-sa \
#     --dry-run=client -o json
#
# ------------------------------------------------------------
# -R, --recursive
# ------------------------------------------------------------
#
# Description:
#   Recursively processes files in the directory specified
#   by -f.
#
# Example:
#
#   kubectl set serviceaccount -f ./manifests/ \
#     --recursive my-app-sa
#
# Useful when manifests are organized in nested directories.
#
# ------------------------------------------------------------
# --show-managed-fields
# ------------------------------------------------------------
#
# Description:
#   Includes managedFields information when printing
#   resources in JSON or YAML format.
#
# Example:
#
#   kubectl set serviceaccount deployment my-app my-app-sa \
#     --dry-run=client -o yaml \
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
#   -o go-template
#   -o go-template-file
#
# Example:
#
#   kubectl set serviceaccount deployment my-app my-app-sa \
#     --dry-run=client \
#     -o go-template \
#     --template='{{.metadata.name}}'
#
# This prints the resource name using a Go template.
#
# ============================================================
# 17. VERIFY THE SERVICEACCOUNT ASSIGNMENT
# ============================================================
#
# View the Deployment YAML:
#
#   kubectl get deployment my-app -o yaml
#
# Find:
#
#   spec:
#     template:
#       spec:
#         serviceAccountName: my-app-sa
#
# Display only the ServiceAccount name:
#
#   kubectl get deployment my-app \
#     -o jsonpath='{.spec.template.spec.serviceAccountName}'
#
# Check a running Pod:
#
#   kubectl get pod POD_NAME \
#     -o jsonpath='{.spec.serviceAccountName}'
#
# Describe the Pod:
#
#   kubectl describe pod POD_NAME
#
# ============================================================
# 18. COMMON ERRORS AND TROUBLESHOOTING
# ============================================================
#
# ERROR: ServiceAccount not found
#
# Possible reason:
#   The ServiceAccount does not exist in the workload's namespace.
#
# Check:
#
#   kubectl get serviceaccounts
#
# Create it if necessary:
#
#   kubectl create serviceaccount my-app-sa
#
# Then retry:
#
#   kubectl set serviceaccount deployment my-app my-app-sa
#
# ------------------------------------------------------------
# ERROR: Pod cannot access the Kubernetes API
# ------------------------------------------------------------
#
# Possible reasons:
#   - ServiceAccount has no required RBAC permissions.
#   - RoleBinding or ClusterRoleBinding is missing.
#   - The application is using the wrong ServiceAccount.
#   - Token mounting is disabled.
#
# Check ServiceAccount:
#
#   kubectl get serviceaccount my-app-sa
#
# Check RoleBindings:
#
#   kubectl get rolebindings
#
# Check ClusterRoleBindings:
#
#   kubectl get clusterrolebindings
#
# Check permission:
#
#   kubectl auth can-i list pods \
#     --as=system:serviceaccount:default:my-app-sa
#
# ------------------------------------------------------------
# ERROR: Deployment rollout does not complete
# ------------------------------------------------------------
#
# Check:
#
#   kubectl rollout status deployment/my-app
#
#   kubectl get pods
#
#   kubectl describe deployment my-app
#
#   kubectl get events
#
# Possible causes:
#   - New Pods cannot start.
#   - The ServiceAccount does not exist.
#   - Pod admission or security configuration rejects the Pod.
#   - The application fails its readiness checks.
#
# ------------------------------------------------------------
# IMPORTANT: SERVICEACCOUNT CHANGE DOES NOT AUTOMATICALLY
#            GRANT PERMISSIONS
# ------------------------------------------------------------
#
# Assigning a ServiceAccount changes the Pod identity.
#
# It does not automatically grant:
#
#   - Permission to list Pods.
#   - Permission to create Deployments.
#   - Permission to read Secrets.
#   - Cluster administrator access.
#
# Configure appropriate RBAC permissions separately.
#
# ============================================================
# 19. RELATED COMMANDS
# ============================================================
#
# Create a ServiceAccount:
#
#   kubectl create serviceaccount my-app-sa
#
# List ServiceAccounts:
#
#   kubectl get serviceaccounts
#
# Short form:
#
#   kubectl get sa
#
# Describe a ServiceAccount:
#
#   kubectl describe serviceaccount my-app-sa
#
# View a ServiceAccount:
#
#   kubectl get serviceaccount my-app-sa -o yaml
#
# Update a Deployment's ServiceAccount:
#
#   kubectl set serviceaccount deployment my-app my-app-sa
#
# Check Deployment:
#
#   kubectl get deployment my-app -o yaml
#
# Check Pod ServiceAccount:
#
#   kubectl get pod POD_NAME \
#     -o jsonpath='{.spec.serviceAccountName}'
#
# Check RBAC permission:
#
#   kubectl auth can-i list pods \
#     --as=system:serviceaccount:default:my-app-sa
#
# View RoleBindings:
#
#   kubectl get rolebindings
#
# View ClusterRoleBindings:
#
#   kubectl get clusterrolebindings
#
# Check rollout:
#
#   kubectl rollout status deployment/my-app
#
# ============================================================
# 20. IMPORTANT DIFFERENCE: SERVICEACCOUNT VS USER ACCOUNT
# ============================================================
#
# USER ACCOUNT:
#   Represents a human or external identity accessing Kubernetes.
#
# SERVICEACCOUNT:
#   Represents an identity intended for workloads and processes
#   running inside Kubernetes.
#
# Example:
#
#   Developer:
#     Uses a human identity to access the Kubernetes cluster.
#
#   Application Pod:
#     Uses a ServiceAccount identity to communicate with
#     the Kubernetes API.
#
# ============================================================
# 21. QUICK COMMAND CHEAT SHEET
# ============================================================
#
# Create ServiceAccount:
#
#   kubectl create serviceaccount my-app-sa
#
# List ServiceAccounts:
#
#   kubectl get sa
#
# Update Deployment:
#
#   kubectl set serviceaccount deployment my-app my-app-sa
#
# Update DaemonSet:
#
#   kubectl set serviceaccount daemonset log-agent log-agent-sa
#
# Update StatefulSet:
#
#   kubectl set serviceaccount statefulset database database-sa
#
# Update Job:
#
#   kubectl set serviceaccount job backup-job backup-sa
#
# Update using a YAML file:
#
#   kubectl set serviceaccount -f deployment.yaml my-app-sa
#
# Use the short command:
#
#   kubectl set sa deployment my-app my-app-sa
#
# Preview locally:
#
#   kubectl set sa -f deployment.yaml my-app-sa \
#     --local --dry-run=client -o yaml
#
# Client-side dry run:
#
#   kubectl set sa deployment my-app my-app-sa \
#     --dry-run=client -o yaml
#
# Server-side dry run:
#
#   kubectl set sa deployment my-app my-app-sa \
#     --dry-run=server -o yaml
#
# Verify Deployment ServiceAccount:
#
#   kubectl get deployment my-app \
#     -o jsonpath='{.spec.template.spec.serviceAccountName}'
#
# Verify Pod ServiceAccount:
#
#   kubectl get pod POD_NAME \
#     -o jsonpath='{.spec.serviceAccountName}'
#
# Check permissions:
#
#   kubectl auth can-i list pods \
#     --as=system:serviceaccount:default:my-app-sa
#
# Check rollout:
#
#   kubectl rollout status deployment/my-app
#
# ============================================================
# END OF KUBECTL SET SERVICEACCOUNT GUIDE
# ============================================================
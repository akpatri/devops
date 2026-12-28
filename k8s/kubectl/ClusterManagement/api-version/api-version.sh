#!/bin/bash

# ============================================================
# kubectl api-resources
# ============================================================
#
# PURPOSE:
#     Display the API resources supported by the Kubernetes API server.
#
# WHAT ARE API RESOURCES?
#
#     Kubernetes manages different types of objects called resources.
#
#     Examples:
#         pods
#         deployments
#         services
#         configmaps
#         secrets
#         namespaces
#         nodes
#
#     kubectl api-resources helps us discover which resource types
#     are available in the Kubernetes cluster.
#
#     It also displays information such as:
#         NAME        - Resource name used with kubectl.
#         SHORTNAMES  - Alternative short names.
#         APIVERSION  - API group and version.
#         NAMESPACED  - Whether the resource belongs to a namespace.
#         KIND        - Kubernetes object kind.
#
# ============================================================
# 1. BASIC COMMAND STRUCTURE
# ============================================================

# kubectl
#     Kubernetes command-line tool.
#
# api-resources
#     Command used to list supported API resources.
#
# [flags]
#     Optional arguments used to filter, sort, or format the output.
#
# Basic command:
#
kubectl api-resources


# ============================================================
# 2. PRACTICAL EXAMPLES
# ============================================================

# ------------------------------------------------------------
# Example 1: List all supported API resources
# ------------------------------------------------------------

# Display resource types supported by the Kubernetes API server.
#
# Example output:
#
# NAME          SHORTNAMES   APIVERSION       NAMESPACED   KIND
# pods          po           v1               true         Pod
# services      svc          v1               true         Service
# deployments   deploy       apps/v1          true         Deployment
# nodes                      v1               false        Node
# namespaces    ns           v1               false        Namespace
#
# Explanation:
#
# NAME:
#     Resource name used in kubectl commands.
#
# SHORTNAMES:
#     Alternative shorter name for the resource.
#
# APIVERSION:
#     API group and version used by the resource.
#
# NAMESPACED:
#     true  = Resource belongs to a namespace.
#     false = Resource is cluster-scoped.
#
# KIND:
#     Actual Kubernetes object kind.
#
kubectl api-resources


# ------------------------------------------------------------
# Example 2: Display additional information
# ------------------------------------------------------------

# -o:
#     Specifies the output format.
#
# wide:
#     Displays additional information compared to the default output.
#
kubectl api-resources -o wide


# ------------------------------------------------------------
# Example 3: Sort resources by name
# ------------------------------------------------------------

# --sort-by:
#     Sort the resource list using a particular field.
#
# name:
#     Sort alphabetically by resource name.
#
kubectl api-resources --sort-by=name


# ------------------------------------------------------------
# Example 4: Display only namespaced resources
# ------------------------------------------------------------

# --namespaced=true:
#     Display resources that belong to a namespace.
#
# Examples:
#     Pods
#     Services
#     Deployments
#     ConfigMaps
#
kubectl api-resources --namespaced=true


# ------------------------------------------------------------
# Example 5: Display only non-namespaced resources
# ------------------------------------------------------------

# --namespaced=false:
#     Display cluster-scoped resources.
#
# Examples:
#     Nodes
#     Namespaces
#     PersistentVolumes
#
kubectl api-resources --namespaced=false


# ------------------------------------------------------------
# Example 6: Filter resources by API group
# ------------------------------------------------------------

# --api-group:
#     Display resources belonging to a particular API group.
#
# rbac.authorization.k8s.io:
#     API group responsible for Kubernetes RBAC resources.
#
# Examples of resources in this group:
#     roles
#     rolebindings
#     clusterroles
#     clusterrolebindings
#
kubectl api-resources --api-group=rbac.authorization.k8s.io


# ============================================================
# 3. COMMAND OPTIONS
# ============================================================

# ------------------------------------------------------------
# --api-group
# ------------------------------------------------------------

# Filter resources using their API group.
#
# Kubernetes resources can belong to different API groups.
#
# Examples:
#
# Core API group:
#     v1
#
# Apps API group:
#     apps
#
# RBAC API group:
#     rbac.authorization.k8s.io
#
# Example:
#
kubectl api-resources --api-group=apps


# ------------------------------------------------------------
# --cached
# ------------------------------------------------------------

# Use the cached list of API resources if available.
#
# Cached:
#     Previously stored information that can be reused.
#
# This avoids needing to retrieve the resource list again
# when a suitable cache is available.
#
# Example:
#
kubectl api-resources --cached


# ------------------------------------------------------------
# --categories
# ------------------------------------------------------------

# Filter resources based on their categories.
#
# A category groups related Kubernetes resources.
#
# Example:
#
# kubectl api-resources --categories=all
#
# NOTE:
#     The available categories depend on the resources
#     registered in the Kubernetes API server.


# ------------------------------------------------------------
# -h, --help
# ------------------------------------------------------------

# Display help information for api-resources.
#
# Shows:
#     Command syntax
#     Available options
#     Option descriptions
#
kubectl api-resources --help


# ------------------------------------------------------------
# --namespaced
# ------------------------------------------------------------

# Default: true
#
# Controls whether namespaced or non-namespaced resources are displayed.
#
# true:
#     Display namespaced resources.
#
# false:
#     Display non-namespaced resources.
#
# Example:
#
kubectl api-resources --namespaced=true
#
kubectl api-resources --namespaced=false


# ------------------------------------------------------------
# --no-headers
# ------------------------------------------------------------

# Do not display column headers in the output.
#
# Normally output looks like:
#
# NAME       SHORTNAMES   APIVERSION   NAMESPACED   KIND
# pods       po           v1           true         Pod
#
# With --no-headers:
#
# pods       po           v1           true         Pod
#
# The column names are removed.
#
# Example:
#
kubectl api-resources --no-headers


# ------------------------------------------------------------
# -o, --output
# ------------------------------------------------------------

# Specify the output format.
#
# Available formats:
#
# json:
#     Display output in JSON format.
#
# yaml:
#     Display output in YAML format.
#
# kyaml:
#     Display output in Kubernetes YAML format.
#
# name:
#     Display resource names.
#
# wide:
#     Display additional columns and information.
#
# Example:
#
kubectl api-resources -o wide
#
kubectl api-resources -o json
#
kubectl api-resources -o yaml
#
kubectl api-resources -o name


# ------------------------------------------------------------
# --show-managed-fields
# ------------------------------------------------------------

# Include managedFields information when printing
# objects in JSON or YAML format.
#
# managedFields:
#     Contains information about field ownership and management.
#
# Example:
#
kubectl api-resources -o yaml --show-managed-fields


# ------------------------------------------------------------
# --sort-by
# ------------------------------------------------------------

# Sort the resource list using a specified field.
#
# Supported fields:
#
# name:
#     Sort by resource name.
#
# kind:
#     Sort by Kubernetes object kind.
#
# Example:
#
kubectl api-resources --sort-by=name
#
kubectl api-resources --sort-by=kind


# ------------------------------------------------------------
# --verbs
# ------------------------------------------------------------

# Filter resources based on supported operations (verbs).
#
# A verb represents an operation that can be performed
# on a Kubernetes resource.
#
# Common examples:
#
# get:
#     Read resource information.
#
# list:
#     List multiple resources.
#
# create:
#     Create a resource.
#
# update:
#     Update an existing resource.
#
# delete:
#     Delete a resource.
#
# watch:
#     Watch resource changes.
#
# Example:
#
# Display resources supporting the get operation.
#
kubectl api-resources --verbs=get
#
# Display resources supporting both get and list.
#
kubectl api-resources --verbs=get,list


# ============================================================
# 4. INHERITED PARENT OPTIONS
# ============================================================
#
# These options come from the main kubectl command.
#
# They are not specific to api-resources.
#
# They control authentication, cluster connection,
# namespace, TLS, and other global configurations.
#
# ============================================================


# ------------------------------------------------------------
# --as
# ------------------------------------------------------------

# Username to impersonate for the operation.
#
# Can be a regular user or a service account.
#
# Example:
#
kubectl api-resources --as=admin


# ------------------------------------------------------------
# --as-group
# ------------------------------------------------------------

# Group to impersonate.
#
# Can be repeated to specify multiple groups.
#
# Example:
#
kubectl api-resources --as-group=developers


# ------------------------------------------------------------
# --as-uid
# ------------------------------------------------------------

# UID of the user to impersonate.
#
# Example:
#
# --as-uid=1001


# ------------------------------------------------------------
# --as-user-extra
# ------------------------------------------------------------

# Additional user information used during impersonation.
#
# Can be repeated for multiple values of the same key.
#
# Example:
#
# --as-user-extra=department=engineering


# ------------------------------------------------------------
# --cache-dir
# ------------------------------------------------------------

# Default: $HOME/.kube/cache
#
# Directory where kubectl stores cached information.
#
# Example:
#
kubectl api-resources --cache-dir=/tmp/kubectl-cache


# ------------------------------------------------------------
# --certificate-authority
# ------------------------------------------------------------

# Path to the Certificate Authority (CA) certificate file.
#
# Used to verify the Kubernetes API server certificate.
#
# Example:
#
# --certificate-authority=/etc/kubernetes/ca.crt


# ------------------------------------------------------------
# --client-certificate
# ------------------------------------------------------------

# Path to the client certificate used for TLS authentication.
#
# Example:
#
# --client-certificate=/etc/kubernetes/client.crt


# ------------------------------------------------------------
# --client-key
# ------------------------------------------------------------

# Path to the private key belonging to the client certificate.
#
# Example:
#
# --client-key=/etc/kubernetes/client.key


# ------------------------------------------------------------
# --cluster
# ------------------------------------------------------------

# Name of the cluster entry in the kubeconfig file.
#
# Example:
#
kubectl api-resources --cluster=development-cluster


# ------------------------------------------------------------
# --context
# ------------------------------------------------------------

# Name of the kubeconfig context to use.
#
# A context generally identifies:
#     Cluster
#     User
#     Namespace
#
# Example:
#
kubectl api-resources --context=development-context


# ------------------------------------------------------------
# --disable-compression
# ------------------------------------------------------------

# Disable response compression for requests to the API server.
#
# Example:
#
# --disable-compression=true


# ------------------------------------------------------------
# --insecure-skip-tls-verify
# ------------------------------------------------------------

# Skip validation of the API server TLS certificate.
#
# WARNING:
#     This makes the HTTPS connection insecure.
#
# Example:
#
# --insecure-skip-tls-verify=true


# ------------------------------------------------------------
# --kubeconfig
# ------------------------------------------------------------

# Path to the kubeconfig file.
#
# Kubeconfig contains cluster connection and authentication details.
#
# Example:
#
kubectl api-resources --kubeconfig=/home/user/.kube/config


# ------------------------------------------------------------
# --kuberc
# ------------------------------------------------------------

# Path to the kuberc preferences file.
#
# The document mentions that this can be disabled using:
#
# KUBECTL_KUBERC=false
#
# Or by turning the KUBERC feature off.
#
# Example:
#
# --kuberc=/home/user/.kuberc


# ------------------------------------------------------------
# --match-server-version
# ------------------------------------------------------------

# Require the Kubernetes server version to match
# the kubectl client version.
#
# Example:
#
# --match-server-version=true


# ------------------------------------------------------------
# -n, --namespace
# ------------------------------------------------------------

# Specify the namespace for the CLI request.
#
# Example:
#
kubectl api-resources --namespace=development


# ------------------------------------------------------------
# --password
# ------------------------------------------------------------

# Password used for basic authentication to the API server.
#
# Example:
#
# --password=<password>
#
# NOTE:
#     Avoid putting real passwords directly in commands.


# ------------------------------------------------------------
# --profile
# ------------------------------------------------------------

# Default: none
#
# Name of the profiling information to capture.
#
# Available values:
#
# none
# cpu
# heap
# goroutine
# threadcreate
# block
# mutex
# trace
#
# Example:
#
# --profile=cpu


# ------------------------------------------------------------
# --profile-output
# ------------------------------------------------------------

# Default: profile.pprof
#
# Name of the file where profiling information is written.
#
# Example:
#
# --profile-output=kubectl-profile.pprof


# ------------------------------------------------------------
# --proxy-url
# ------------------------------------------------------------

# Proxy URL used when connecting to the Kubernetes API server.
#
# Example:
#
# --proxy-url=http://proxy.example.com:8080


# ------------------------------------------------------------
# --request-timeout
# ------------------------------------------------------------

# Default: 0
#
# Maximum time to wait for a single API server request.
#
# Examples:
#     1s = 1 second
#     2m = 2 minutes
#     3h = 3 hours
#
# 0 means no request timeout.
#
# Example:
#
# --request-timeout=30s


# ------------------------------------------------------------
# -s, --server
# ------------------------------------------------------------

# Address and port of the Kubernetes API server.
#
# Example:
#
kubectl api-resources --server=https://192.168.1.100:6443


# ------------------------------------------------------------
# --storage-driver-buffer-duration
# ------------------------------------------------------------

# Default: 1m0s
#
# Duration for which storage-driver writes are buffered
# before being committed together to non-memory storage.
#
# Example:
#
# --storage-driver-buffer-duration=1m


# ------------------------------------------------------------
# --storage-driver-db
# ------------------------------------------------------------

# Default: cadvisor
#
# Name of the storage-driver database.
#
# Example:
#
# --storage-driver-db=cadvisor


# ------------------------------------------------------------
# --storage-driver-host
# ------------------------------------------------------------

# Default: localhost:8086
#
# Hostname and port of the storage-driver database.
#
# Example:
#
# --storage-driver-host=localhost:8086


# ------------------------------------------------------------
# --storage-driver-password
# ------------------------------------------------------------

# Default: root
#
# Password used to connect to the storage-driver database.
#
# Example:
#
# --storage-driver-password=root


# ------------------------------------------------------------
# --storage-driver-secure
# ------------------------------------------------------------

# Use a secure connection to the storage-driver database.
#
# Example:
#
# --storage-driver-secure=true


# ------------------------------------------------------------
# --storage-driver-table
# ------------------------------------------------------------

# Default: stats
#
# Name of the storage-driver database table.
#
# Example:
#
# --storage-driver-table=stats


# ------------------------------------------------------------
# --storage-driver-user
# ------------------------------------------------------------

# Default: root
#
# Username used to connect to the storage-driver database.
#
# Example:
#
# --storage-driver-user=root


# ------------------------------------------------------------
# --tls-server-name
# ------------------------------------------------------------

# Server name used to validate the API server TLS certificate.
#
# If not provided, the hostname used to contact the server
# is used for certificate validation.
#
# Example:
#
# --tls-server-name=kubernetes.example.com


# ------------------------------------------------------------
# --token
# ------------------------------------------------------------

# Bearer token used for authentication to the API server.
#
# Example:
#
# --token=<bearer-token>


# ------------------------------------------------------------
# --user
# ------------------------------------------------------------

# Name of the kubeconfig user entry to use.
#
# Example:
#
kubectl api-resources --user=developer


# ------------------------------------------------------------
# --username
# ------------------------------------------------------------

# Username used for basic authentication to the API server.
#
# Example:
#
# --username=admin


# ------------------------------------------------------------
# --version
# ------------------------------------------------------------

# Display version information and exit.
#
# --version:
#     Print version information.
#
# --version=raw:
#     Print raw version information.
#
# --version=vX.Y.Z:
#     Set the reported version.
#
# Example:
#
kubectl version --client


# ------------------------------------------------------------
# --warnings-as-errors
# ------------------------------------------------------------

# Treat warnings received from the server as errors.
#
# If a warning occurs, kubectl exits with a non-zero status.
#
# Example:
#
# --warnings-as-errors=true


# ============================================================
# 5. PRACTICAL KUBERNETES WORKFLOW
# ============================================================

# ------------------------------------------------------------
# STEP 1: List all API resources
# ------------------------------------------------------------

# Discover which resources are supported by the cluster.
#
kubectl api-resources


# ------------------------------------------------------------
# STEP 2: Find deployment resource information
# ------------------------------------------------------------

# Filter output to find the deployment resource.
#
kubectl api-resources | grep deployment


# ------------------------------------------------------------
# STEP 3: Check namespaced resources
# ------------------------------------------------------------

# Find resources that belong to namespaces.
#
kubectl api-resources --namespaced=true


# ------------------------------------------------------------
# STEP 4: Check cluster-scoped resources
# ------------------------------------------------------------

# Find resources that are not restricted to namespaces.
#
kubectl api-resources --namespaced=false


# ------------------------------------------------------------
# STEP 5: Find resources belonging to the apps API group
# ------------------------------------------------------------

# Useful when working with Deployments, StatefulSets, and DaemonSets.
#
kubectl api-resources --api-group=apps


# ------------------------------------------------------------
# STEP 6: Find resources supporting a particular operation
# ------------------------------------------------------------

# Find resources that support the get operation.
#
kubectl api-resources --verbs=get


# ============================================================
# 6. IMPORTANT CONCEPTS
# ============================================================

# ------------------------------------------------------------
# API GROUP
# ------------------------------------------------------------

# API groups organize related Kubernetes resources.
#
# Examples:
#
# v1:
#     Core Kubernetes API group.
#
# apps:
#     Contains resources such as Deployments and StatefulSets.
#
# rbac.authorization.k8s.io:
#     Contains RBAC resources such as Roles and RoleBindings.


# ------------------------------------------------------------
# NAMESPACED VS NON-NAMESPACED RESOURCES
# ------------------------------------------------------------

# Namespaced resources:
#
#     Pods
#     Services
#     Deployments
#     ConfigMaps
#     Secrets
#
# These resources belong to a particular namespace.
#
# Non-namespaced resources:
#
#     Nodes
#     Namespaces
#     PersistentVolumes
#     ClusterRoles
#
# These resources are available at the cluster level.


# ------------------------------------------------------------
# RESOURCE NAME VS KIND
# ------------------------------------------------------------

# NAME:
#     Used in kubectl commands.
#
#     Example:
#         kubectl get pods
#
# KIND:
#     Object type used in Kubernetes YAML definitions.
#
#     Example:
#         kind: Pod
#
# These values are related but are not always identical.


# ============================================================
# END OF kubectl api-resources BEGINNER GUIDE
# ============================================================
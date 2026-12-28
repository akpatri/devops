#!/bin/bash

# ============================================================
# kubectl annotate
# ============================================================
#
# PURPOSE:
#     Add, update, display, or remove annotations from
#     Kubernetes resources.
#
# WHAT IS AN ANNOTATION?
#
#     An annotation is additional information stored
#     inside a Kubernetes object as a key/value pair.
#
#     Example:
#
#     apiVersion: v1
#     kind: Pod
#     metadata:
#         name: nginx-pod
#         annotations:
#             description: "This is my nginx application"
#             owner: "dev-team"
#
#     Here:
#         description = Annotation key
#         "This is my nginx application" = Annotation value
#
#     Annotations are useful for storing additional information
#     that tools, administrators, or automation systems may use.
#
# ============================================================
# 1. BASIC COMMAND STRUCTURE
# ============================================================

# kubectl
#     Kubernetes command-line tool.
#
# annotate
#     Operation used to manage annotations.
#
# pods
#     Resource type. It can also be deployments, services, etc.
#
# nginx-pod
#     Name of the Kubernetes resource.
#
# description="My nginx application"
#     Annotation key and its value.
#
# kubectl annotate pods nginx-pod description="My nginx application"


# ============================================================
# 2. COMMAND SYNOPSIS - ALL FIELDS
# ============================================================

# kubectl
#     Kubernetes command-line tool.
#
# annotate
#     Command to manage annotations.
#
# [--overwrite]
#     Optional flag.
#     Allows an existing annotation value to be replaced.
#
# (-f FILENAME | TYPE NAME)
#
#     Two ways to identify a Kubernetes resource.
#
#     -f FILENAME:
#         Identify the resource using a YAML or JSON file.
#
#         Example:
#             kubectl annotate -f nginx-pod.yaml description="nginx pod"
#
#     TYPE NAME:
#         Identify the resource using its type and name.
#
#         Example:
#             kubectl annotate pods nginx-pod description="nginx pod"
#
# KEY_1=VAL_1 ... KEY_N=VAL_N
#
#     One or more annotation key/value pairs.
#
#     Example:
#         description="nginx application"
#         owner="dev-team"
#         environment="development"
#
# --resource-version=version
#
#     Optional resource version check.
#     Update only if the resource has the specified version.
#
#     Example:
#         kubectl annotate pods nginx-pod description="nginx" --resource-version=1


# ============================================================
# 3. PRACTICAL EXAMPLES
# ============================================================

# ------------------------------------------------------------
# Example 1: Add an annotation to a pod
# ------------------------------------------------------------

# Add description annotation to nginx-pod.
#
# pods:
#     Resource type.
#
# nginx-pod:
#     Resource name.
#
# description="My frontend application":
#     Annotation key and value.
#
kubectl annotate pods nginx-pod description="My frontend application"


# ------------------------------------------------------------
# Example 2: Add annotation using a YAML file
# ------------------------------------------------------------

# nginx-pod.yaml:
#
# apiVersion: v1
# kind: Pod
# metadata:
#     name: nginx-pod
# spec:
#     containers:
#         - name: nginx
#           image: nginx
#
# -f:
#     Tells kubectl to identify the resource using a file.
#
# pod.yaml:
#     Name of the resource definition file.
#
kubectl annotate -f nginx-pod.yaml description="My frontend application"


# ------------------------------------------------------------
# Example 3: Overwrite an existing annotation
# ------------------------------------------------------------

# Suppose the pod already has:
#
# annotations:
#     description: "Old description"
#
# We want to replace it with:
#
#     description: "Updated nginx application"
#
# --overwrite:
#     Allows the existing annotation to be replaced.
#
kubectl annotate --overwrite pods nginx-pod description="Updated nginx application"


# ------------------------------------------------------------
# Example 4: Annotate all pods in the current namespace
# ------------------------------------------------------------

# --all:
#     Selects all resources of the specified type
#     in the current namespace.
#
# pods:
#     Resource type.
#
# description="Frontend application":
#     Annotation to apply.
#
kubectl annotate pods --all description="Frontend application"


# ------------------------------------------------------------
# Example 5: Update using resource version
# ------------------------------------------------------------

# --resource-version=1:
#     Update only if the resource version is 1.
#
#     If the resource has changed and its version is different,
#     Kubernetes rejects the update.
#
kubectl annotate pods nginx-pod description="nginx application" --resource-version=1


# ------------------------------------------------------------
# Example 6: Remove an annotation
# ------------------------------------------------------------

# description-:
#     The minus (-) sign means remove the annotation.
#
#     This does not require --overwrite.
#
kubectl annotate pods nginx-pod description-


# ============================================================
# 4. COMMAND OPTIONS
# ============================================================

# ------------------------------------------------------------
# --all
# ------------------------------------------------------------

# Select all resources of the specified type
# in the current namespace.
#
# Example:
#     Annotate every pod in the current namespace.
#
kubectl annotate pods --all environment="development"


# ------------------------------------------------------------
# -A, --all-namespaces
# ------------------------------------------------------------

# Search across all namespaces instead of only
# the namespace configured in the current context.
#
# Example:
#     Annotate all pods across all namespaces.
#
kubectl annotate pods --all-namespaces --all environment="development"


# ------------------------------------------------------------
# --allow-missing-template-keys
# ------------------------------------------------------------

# Default: true
#
# If true:
#     Ignore missing fields or map keys in templates.
#
# This option applies only to:
#     - Go templates
#     - JSONPath output formats
#
# Example:
#     --allow-missing-template-keys=true


# ------------------------------------------------------------
# --dry-run
# ------------------------------------------------------------

# Default: none
#
# Controls whether the operation is actually persisted.
#
# Possible values:
#
# none:
#     Perform the normal operation.
#
# client:
#     Show the object that would be sent.
#     Do not send it to the server.
#
# server:
#     Send the request to the server.
#     Do not persist the resource.
#
# Example:
#
kubectl annotate pods nginx-pod environment="testing" --dry-run=client


# ------------------------------------------------------------
# --field-manager
# ------------------------------------------------------------

# Default: kubectl-annotate
#
# Name of the manager used to track ownership of fields.
#
# Example:
#
kubectl annotate pods nginx-pod owner="dev-team" --field-manager="my-deployment-tool"


# ------------------------------------------------------------
# --field-selector
# ------------------------------------------------------------

# Filter resources using their fields.
#
# Supported operators:
#     = 
#     ==
#     !=
#
# Example:
#
# Find pods whose status.phase is Running.
#
# Note:
#     The field selector filters resources.
#     It is not an annotation selector.
#
kubectl get pods --field-selector=status.phase=Running


# ------------------------------------------------------------
# -f, --filename
# ------------------------------------------------------------

# Identify a resource using a YAML or JSON file.
#
# Example:
#
kubectl annotate -f nginx-pod.yaml owner="dev-team"


# ------------------------------------------------------------
# -h, --help
# ------------------------------------------------------------

# Display help information for the annotate command.
#
kubectl annotate --help


# ------------------------------------------------------------
# -k, --kustomize
# ------------------------------------------------------------

# Process a Kustomize directory.
#
# A Kustomize directory contains Kubernetes configuration
# files and a kustomization.yaml file.
#
# Example:
#
kubectl annotate -k ./k8s/ environment="production"
#
# NOTE:
#     Cannot be used together with -f or -R.


# ------------------------------------------------------------
# --list
# ------------------------------------------------------------

# Display annotations of a resource.
#
# Example:
#
kubectl annotate pods nginx-pod --list


# ------------------------------------------------------------
# --local
# ------------------------------------------------------------

# Perform annotation operations locally.
#
# Does not contact the Kubernetes API server.
#
# Example:
#
kubectl annotate pods nginx-pod description="local example" --local


# ------------------------------------------------------------
# -o, --output
# ------------------------------------------------------------

# Specify the output format.
#
# Available formats:
#
# json:
#     Display output as JSON.
#
# yaml:
#     Display output as YAML.
#
# kyaml:
#     Display output in Kubernetes YAML format.
#
# name:
#     Display resource names.
#
# go-template:
#     Format output using a Go template.
#
# go-template-file:
#     Read a Go template from a file.
#
# template:
#     Use a template string.
#
# templatefile:
#     Use a template file.
#
# jsonpath:
#     Extract data using JSONPath.
#
# jsonpath-as-json:
#     Display JSONPath results as JSON.
#
# jsonpath-file:
#     Read a JSONPath template from a file.
#
# Example:
#
kubectl get pods nginx-pod -o yaml


# ------------------------------------------------------------
# --overwrite
# ------------------------------------------------------------

# Allow existing annotations to be replaced.
#
# Example:
#
kubectl annotate pods nginx-pod description="New value" --overwrite


# ------------------------------------------------------------
# -R, --recursive
# ------------------------------------------------------------

# Default: true
#
# Process directories recursively when using -f.
#
# Useful when multiple Kubernetes YAML files
# are stored inside different directories.
#
# Example:
#
kubectl annotate -f ./k8s/ -R environment="production"


# ------------------------------------------------------------
# --resource-version
# ------------------------------------------------------------

# Update only if the resource version matches.
#
# Only valid when specifying a single resource.
#
# Example:
#
kubectl annotate pods nginx-pod owner="dev-team" --resource-version=1


# ------------------------------------------------------------
# -l, --selector
# ------------------------------------------------------------

# Filter resources using labels.
#
# Supported operators:
#     =
#     ==
#     !=
#
# Example:
#
# Select all pods having app=nginx.
#
kubectl annotate pods -l app=nginx environment="production"


# ------------------------------------------------------------
# --show-managed-fields
# ------------------------------------------------------------

# Include managedFields information when printing
# resources in JSON or YAML format.
#
# managedFields:
#     Information about which managers own or manage fields.
#
# Example:
#
kubectl get pods nginx-pod -o yaml --show-managed-fields


# ------------------------------------------------------------
# --template
# ------------------------------------------------------------

# Template string or path to a template file.
#
# Used with Go-template output formats.
#
# Example:
#
kubectl get pods nginx-pod -o go-template --template='{{.metadata.name}}'


# ============================================================
# 5. INHERITED PARENT OPTIONS
# ============================================================
#
# These options are inherited from the main kubectl command.
# They configure authentication, cluster connection,
# namespace, TLS, and other global settings.
#
# ============================================================

# ------------------------------------------------------------
# --as
# ------------------------------------------------------------

# Username to impersonate.
#
# Example:
#
kubectl annotate pods nginx-pod owner="dev-team" --as=admin


# ------------------------------------------------------------
# --as-group
# ------------------------------------------------------------

# Group to impersonate.
# Can be repeated for multiple groups.
#
# Example:
#
kubectl annotate pods nginx-pod owner="dev-team" --as-group=developers


# ------------------------------------------------------------
# --as-uid
# ------------------------------------------------------------

# UID of the user to impersonate.
#
# Example:
#
kubectl annotate pods nginx-pod owner="dev-team" --as-uid=1001


# ------------------------------------------------------------
# --as-user-extra
# ------------------------------------------------------------

# Extra information associated with an impersonated user.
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
kubectl annotate pods nginx-pod owner="dev-team" --cache-dir=/tmp/kubectl-cache


# ------------------------------------------------------------
# --certificate-authority
# ------------------------------------------------------------

# Path to the CA certificate file.
#
# Used to verify the Kubernetes API server certificate.
#
# Example:
#
kubectl annotate pods nginx-pod owner="dev-team" --certificate-authority=/etc/kubernetes/ca.crt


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

# Name of the cluster entry in kubeconfig.
#
# Example:
#
kubectl annotate pods nginx-pod owner="dev-team" --cluster=development-cluster


# ------------------------------------------------------------
# --context
# ------------------------------------------------------------

# Name of the kubeconfig context.
#
# A context generally identifies:
#     Cluster
#     User
#     Namespace
#
# Example:
#
kubectl annotate pods nginx-pod owner="dev-team" --context=development-context


# ------------------------------------------------------------
# --disable-compression
# ------------------------------------------------------------

# Disable response compression when communicating
# with the Kubernetes API server.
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
#     This makes the connection insecure.
#     Avoid using it in production.
#
# Example:
#
# --insecure-skip-tls-verify=true


# ------------------------------------------------------------
# --kubeconfig
# ------------------------------------------------------------

# Path to the kubeconfig file.
#
# Kubeconfig contains cluster, user, and context information.
#
# Example:
#
kubectl annotate pods nginx-pod owner="dev-team" --kubeconfig=/home/user/.kube/config


# ------------------------------------------------------------
# --kuberc
# ------------------------------------------------------------

# Path to the kuberc preferences file.
#
# The document mentions that this feature can be disabled
# using the KUBECTL_KUBERC feature gate or KUBERC=off.
#
# Example:
#
# --kuberc=/home/user/.kuberc


# ------------------------------------------------------------
# --match-server-version
# ------------------------------------------------------------

# Require kubectl client version to match server version.
#
# Example:
#
# --match-server-version=true


# ------------------------------------------------------------
# -n, --namespace
# ------------------------------------------------------------

# Specify the Kubernetes namespace.
#
# Example:
#
kubectl annotate pods nginx-pod environment="testing" --namespace=development


# ------------------------------------------------------------
# --password
# ------------------------------------------------------------

# Password for basic authentication to the API server.
#
# Example:
#
# --password=my-password
#
# NOTE:
#     Avoid writing real passwords directly in commands,
#     because they may be exposed in shell history or process information.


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
# File where profiling information will be written.
#
# Example:
#
# --profile-output=kubectl-profile.pprof


# ------------------------------------------------------------
# --proxy-url
# ------------------------------------------------------------

# Proxy URL used to communicate with the API server.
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
# --server=https://192.168.1.100:6443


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
# Database hostname and port.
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

# Server name used when validating the TLS certificate.
#
# If not specified, the hostname used to contact the server
# is used for certificate validation.
#
# Example:
#
# --tls-server-name=kubernetes.example.com


# ------------------------------------------------------------
# --token
# ------------------------------------------------------------

# Bearer token used for API server authentication.
#
# Example:
#
# --token=<bearer-token>


# ------------------------------------------------------------
# --user
# ------------------------------------------------------------

# Name of the user entry in kubeconfig.
#
# Example:
#
# --user=developer


# ------------------------------------------------------------
# --username
# ------------------------------------------------------------

# Username for basic authentication to the API server.
#
# Example:
#
# --username=admin


# ------------------------------------------------------------
# --version
# ------------------------------------------------------------

# Display version information and exit.
#
# Examples:
#
# --version
#     Print version information.
#
# --version=raw
#     Print raw version information.
#
# --version=vX.Y.Z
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
# 6. COMPLETE KUBERNETES EXAMPLE
# ============================================================

# STEP 1:
# Create a pod using this YAML definition.
#
# File: nginx-pod.yaml
#
# apiVersion: v1
# kind: Pod
# metadata:
#     name: nginx-pod
#     labels:
#         app: nginx
#     annotations:
#         description: "My nginx application"
# spec:
#     containers:
#         - name: nginx
#           image: nginx
#
# STEP 2:
# Create the pod.
#
kubectl apply -f nginx-pod.yaml
#
# STEP 3:
# Add another annotation.
#
kubectl annotate pod nginx-pod owner="dev-team"
#
# STEP 4:
# Display the annotations.
#
kubectl annotate pod nginx-pod --list
#
# STEP 5:
# Display the complete YAML and inspect metadata.annotations.
#
kubectl get pod nginx-pod -o yaml
#
# Expected annotation section:
#
# metadata:
#     annotations:
#         description: "My nginx application"
#         owner: dev-team
#
# STEP 6:
# Change the owner annotation.
#
kubectl annotate pod nginx-pod owner="platform-team" --overwrite
#
# STEP 7:
# Remove the description annotation.
#
kubectl annotate pod nginx-pod description-
#
# STEP 8:
# Display annotations again to verify the change.
#
kubectl annotate pod nginx-pod --list


# ============================================================
# 7. IMPORTANT DIFFERENCE: LABELS VS ANNOTATIONS
# ============================================================

# LABEL:
#     Used to identify and select Kubernetes resources.
#
# Example:
#
# metadata:
#     labels:
#         app: nginx
#         environment: production
#
# ANNOTATION:
#     Used to store additional descriptive information.
#
# Example:
#
# metadata:
#     annotations:
#         description: "Production nginx application"
#         owner: "platform-team"
#
# IMPORTANT:
#     Labels can be used with label selectors.
#     Annotations are not used for normal label selection.
#
#     Use labels for identifying resources.
#     Use annotations for storing additional information.


# ============================================================
# 8. USEFUL COMMAND TO SEE SUPPORTED RESOURCE TYPES
# ============================================================

# Display all resource types supported by the Kubernetes API.
#
kubectl api-resources


# ============================================================
# END OF kubectl annotate BEGINNER GUIDE
# ============================================================
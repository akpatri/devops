#!/bin/bash

###############################################################################
# KUBECTL EXPLAIN
#
# PURPOSE:
# Display documentation about Kubernetes resources and their fields.
#
# kubectl explain helps you understand:
# - What fields a resource supports.
# - What each field means.
# - Which fields are nested inside other fields.
# - The expected structure of Kubernetes YAML.
#
# IMPORTANT:
# - Documentation is retrieved from the Kubernetes API server.
# - Information is provided using the server's OpenAPI schema.
# - This command only displays documentation. It does not modify resources.
# - You do not need to create a resource to use kubectl explain.
###############################################################################


###############################################################################
# 1. BASIC SYNTAX
###############################################################################

# General syntax:
kubectl explain TYPE

# TYPE:
# The Kubernetes resource type you want documentation for.
#
# Examples:
kubectl explain pods
kubectl explain deployments
kubectl explain services
kubectl explain configmaps
kubectl explain secrets
kubectl explain persistentvolumes

# The command displays documentation about the resource and its fields.


###############################################################################
# 2. UNDERSTANDING RESOURCE FIELDS
###############################################################################

# Kubernetes resources contain fields arranged in a hierarchy.
#
# Example Deployment structure:
#
# apiVersion: apps/v1
# kind: Deployment
# metadata:
#   name: nginx
# spec:
#   replicas: 3
#   selector:
#     matchLabels:
#       app: nginx
#   template:
#     metadata:
#       labels:
#         app: nginx
#     spec:
#       containers:
#         - name: nginx
#           image: nginx:1.26
#
# You can use kubectl explain to understand each part.
#
# Example:
kubectl explain deployments

# Displays documentation about the Deployment resource.


# Explain the metadata field:
kubectl explain deployment.metadata

# Explain the specification:
kubectl explain deployment.spec

# Explain the replica count:
kubectl explain deployment.spec.replicas

# Explain the Pod template:
kubectl explain deployment.spec.template

# Explain the container configuration:
kubectl explain deployment.spec.template.spec.containers


###############################################################################
# 3. FIELD PATH SYNTAX
###############################################################################

# kubectl explain identifies fields using a simple JSONPath-style path.
#
# General format:
#
# TYPE.FIELDNAME.FIELDNAME.FIELDNAME
#
# Each dot (.) moves one level deeper into the resource structure.
#
# Example:
kubectl explain pods.spec.containers

# Breakdown:
#
# pods:
#   Resource type.
#
# spec:
#   Specification section of the Pod.
#
# containers:
#   Container definitions inside the Pod specification.
#
# Another example:
kubectl explain pods.spec.containers.image

# This displays documentation for the image field of a container.
#
# Another example:
kubectl explain deployments.spec.replicas

# This displays documentation about the desired number of Deployment replicas.
#
# IMPORTANT:
# Field names are case-sensitive in the resource schema.
# Use the field spelling shown by kubectl explain.


###############################################################################
# 4. GET DOCUMENTATION FOR A RESOURCE
###############################################################################

# Example:
kubectl explain pods

# Displays documentation about the Pod resource.
#
# You can use this before writing a Pod YAML file.
#
# Other examples:
kubectl explain services
kubectl explain deployments
kubectl explain jobs
kubectl explain cronjobs
kubectl explain statefulsets
kubectl explain daemonsets

# Practical scenario:
# You want to create a Deployment but do not remember its supported fields.
# Run kubectl explain deployments to inspect its structure.


###############################################################################
# 5. GET ALL FIELDS USING --recursive
###############################################################################

# Option:
# -R, --recursive
#
# Prints fields inside fields.
#
# Without --recursive:
# kubectl explain normally displays the resource's top-level fields.
#
# With --recursive:
# kubectl explain displays nested fields too.
#
# Example:
kubectl explain pods --recursive

# Displays the Pod structure, including nested fields such as:
#
# metadata
# spec
#   containers
#     name
#     image
#     command
#     args
#     ports
#     env
#     resources
#   volumes
# status
#
# Practical scenario:
# You want to explore the complete Pod structure before creating
# a complicated Pod manifest.


###############################################################################
# 6. --max-depth
###############################################################################

# Option:
# --max-depth int
#
# Controls how deeply nested fields are displayed when using --recursive.
#
# Accepted value:
# Integer (0 or a positive number).
#
# Special behavior:
#   0 = No recursion depth limit.
#   1 = Show fields one level deep.
#   2 = Show fields up to two levels deep.
#   3 = Show fields up to three levels deep.
#
# IMPORTANT:
# --max-depth greater than 0 requires --recursive.
#
# Example: Show all fields without a depth limit.
kubectl explain pods --recursive --max-depth=0

# Example: Limit recursive output to depth 1.
kubectl explain pods --recursive --max-depth=1

# Example: Limit recursive output to depth 2.
kubectl explain pods --recursive --max-depth=2

# Example: Limit recursive output to depth 3.
kubectl explain deployments --recursive --max-depth=3

# Practical scenario:
# A resource has hundreds of nested fields.
# You only want to see the first few levels instead of the entire schema.
#
# IMPORTANT:
# --max-depth does not select a particular field.
# It controls how deeply kubectl explain prints nested fields.


###############################################################################
# 7. EXPLAIN A SPECIFIC FIELD
###############################################################################

# You do not always need to display the entire resource documentation.
# You can directly request information about a specific field.
#
# Example: Explain Pod containers.
kubectl explain pods.spec.containers

# Example: Explain the container image field.
kubectl explain pods.spec.containers.image

# Example: Explain environment variables.
kubectl explain pods.spec.containers.env

# Example: Explain container ports.
kubectl explain pods.spec.containers.ports

# Example: Explain resource requests and limits.
kubectl explain pods.spec.containers.resources

# Example: Explain volume mounts.
kubectl explain pods.spec.containers.volumeMounts

# Example: Explain Pod volumes.
kubectl explain pods.spec.volumes

# Example: Explain Pod restart policy.
kubectl explain pods.spec.restartPolicy

# Practical scenario:
# You are writing a Pod manifest and want to know how to configure
# environment variables.
#
# Run:
kubectl explain pods.spec.containers.env
#
# Then inspect the supported structure and fields before writing YAML.


###############################################################################
# 8. --api-version
###############################################################################

# Option:
# --api-version string
#
# Specifies the API group and version used to retrieve resource documentation.
#
# Format:
# API-GROUP/API-VERSION
#
# Examples:
#   apps/v1
#   batch/v1
#   networking.k8s.io/v1
#
# Example: Explain Deployment using apps/v1.
kubectl explain deployments --api-version=apps/v1

# Example: Explain a Job using batch/v1.
kubectl explain jobs --api-version=batch/v1

# Example: Explain NetworkPolicy using networking.k8s.io/v1.
kubectl explain networkpolicies \
    --api-version=networking.k8s.io/v1

# Practical scenario:
# A resource has documentation associated with different API versions.
# You want to inspect the schema for a particular supported version.
#
# IMPORTANT:
# The requested API version must be supported by the Kubernetes API server.
# Different API versions can have different fields or field behavior.


###############################################################################
# 9. --output / -o
###############################################################################

# Option:
# -o, --output string
#
# Default:
# plaintext
#
# Controls the format used to display the resource schema.
#
# Accepted values:
#
# plaintext:
#   Displays documentation in the normal readable text format.
#
# plaintext-openapiv2:
#   Displays the older OpenAPI v2-based plaintext format.
#   This output format is deprecated.
#
# Example: Use the default plaintext format.
kubectl explain pods -o plaintext

# Example: Use the deprecated OpenAPI v2 plaintext format.
kubectl explain pods -o plaintext-openapiv2

# Practical scenario:
# You normally use plaintext because it is easier to read.
# The older format may be useful when working with older tooling or
# workflows that expect it.
#
# RECOMMENDATION:
# Prefer plaintext unless you specifically need the deprecated format.


###############################################################################
# 10. -h / --help
###############################################################################

# Option:
# -h, --help
#
# Displays help information for kubectl explain.
#
# Example:
kubectl explain --help

# Useful when you need to check available options and syntax.


###############################################################################
# 11. FIND ALL SUPPORTED RESOURCE TYPES
###############################################################################

# kubectl explain works with Kubernetes API resource types.
#
# To see the complete list of supported resources, use:
kubectl api-resources

# Example: Display only resource names.
kubectl api-resources -o name

# Example: Display resources from a specific API group.
kubectl api-resources --api-group=apps

# Example: Display namespaced resources.
kubectl api-resources --namespaced=true

# Practical scenario:
# You do not remember the exact resource type name.
# First run kubectl api-resources, then use the resource name with explain.
#
# Example:
kubectl api-resources
kubectl explain deployments


###############################################################################
# 12. REAL-WORLD EXAMPLE: LEARNING POD YAML
###############################################################################

# Suppose you want to create a Pod.
#
# Step 1: Read the main Pod documentation.
kubectl explain pods

# Step 2: Read the Pod specification.
kubectl explain pods.spec

# Step 3: Read container documentation.
kubectl explain pods.spec.containers

# Step 4: Understand the image field.
kubectl explain pods.spec.containers.image

# Step 5: Understand environment variables.
kubectl explain pods.spec.containers.env

# Step 6: Understand resource requests and limits.
kubectl explain pods.spec.containers.resources

# Step 7: Explore all nested Pod fields.
kubectl explain pods --recursive

# You can now use the documentation to build a Pod manifest.


###############################################################################
# 13. REAL-WORLD EXAMPLE: LEARNING DEPLOYMENT YAML
###############################################################################

# Step 1: Read Deployment documentation.
kubectl explain deployments

# Step 2: Understand the Deployment specification.
kubectl explain deployments.spec

# Step 3: Understand replicas.
kubectl explain deployments.spec.replicas

# Step 4: Understand the selector.
kubectl explain deployments.spec.selector

# Step 5: Understand the Pod template.
kubectl explain deployments.spec.template

# Step 6: Understand the container image.
kubectl explain deployments.spec.template.spec.containers.image

# Step 7: Explore all fields up to depth 2.
kubectl explain deployments --recursive --max-depth=2

# Practical scenario:
# You want to create a Deployment with three replicas.
# You can inspect the replicas, selector and template fields before
# writing the manifest.


###############################################################################
# 14. REAL-WORLD EXAMPLE: LEARNING SERVICE YAML
###############################################################################

# Step 1: Read Service documentation.
kubectl explain services

# Step 2: Understand the Service specification.
kubectl explain services.spec

# Step 3: Understand Service type.
kubectl explain services.spec.type

# Step 4: Understand Service ports.
kubectl explain services.spec.ports

# Step 5: Understand the selector.
kubectl explain services.spec.selector

# Practical scenario:
# You want to create a Service that exposes an application on port 80.
# Use explain to understand the port, targetPort, protocol and selector fields.


###############################################################################
# 15. COMMONLY USED EXPLAIN COMMANDS
###############################################################################

# PODS
kubectl explain pods
kubectl explain pods.spec
kubectl explain pods.spec.containers
kubectl explain pods.spec.containers.image
kubectl explain pods.spec.containers.resources
kubectl explain pods.spec.volumes

# DEPLOYMENTS
kubectl explain deployments
kubectl explain deployments.spec
kubectl explain deployments.spec.replicas
kubectl explain deployments.spec.selector
kubectl explain deployments.spec.template

# SERVICES
kubectl explain services
kubectl explain services.spec
kubectl explain services.spec.type
kubectl explain services.spec.ports
kubectl explain services.spec.selector

# CONFIGMAPS
kubectl explain configmaps
kubectl explain configmaps.data

# SECRETS
kubectl explain secrets
kubectl explain secrets.data
kubectl explain secrets.type

# JOBS
kubectl explain jobs
kubectl explain jobs.spec
kubectl explain jobs.spec.template

# PERSISTENT VOLUME CLAIMS
kubectl explain persistentvolumeclaims
kubectl explain persistentvolumeclaims.spec
kubectl explain persistentvolumeclaims.spec.resources

# NETWORK POLICIES
kubectl explain networkpolicies
kubectl explain networkpolicies.spec
kubectl explain networkpolicies.spec.ingress
kubectl explain networkpolicies.spec.egress


###############################################################################
# 16. QUICK REFERENCE
###############################################################################

# Explain a resource:
kubectl explain pods

# Explain a Deployment:
kubectl explain deployments

# Explain a specific field:
kubectl explain pods.spec.containers

# Explain a deeply nested field:
kubectl explain pods.spec.containers.resources

# Show all fields:
kubectl explain pods --recursive

# Show fields up to depth 2:
kubectl explain pods --recursive --max-depth=2

# Show fields without a depth limit:
kubectl explain pods --recursive --max-depth=0

# Use a particular API version:
kubectl explain deployments --api-version=apps/v1

# Use plaintext output:
kubectl explain pods -o plaintext

# Use deprecated OpenAPI v2 plaintext output:
kubectl explain pods -o plaintext-openapiv2

# Display help:
kubectl explain --help

# Find supported resource types:
kubectl api-resources


###############################################################################
# 17. IMPORTANT DIFFERENCES: explain vs describe vs get
###############################################################################

# kubectl explain:
# Displays documentation about resource types and their fields.
#
# Example:
kubectl explain pods.spec.containers

# kubectl describe:
# Displays details about an actual resource running in the cluster.
#
# Example:
kubectl describe pod nginx

# kubectl get:
# Displays the current resource information.
#
# Example:
kubectl get pods

# Remember:
#
# explain  = What fields can I use?
# describe = What is happening with this resource?
# get      = What resources currently exist?


###############################################################################
# FINAL REMINDER
###############################################################################

# kubectl explain is especially useful when learning Kubernetes YAML.
#
# Recommended workflow:
#
#   1. Find the resource type:
#        kubectl api-resources
#
#   2. Read its documentation:
#        kubectl explain deployments
#
#   3. Inspect its specification:
#        kubectl explain deployments.spec
#
#   4. Inspect individual fields:
#        kubectl explain deployments.spec.replicas
#
#   5. Explore nested fields:
#        kubectl explain deployments --recursive
#
#   6. Limit large output:
#        kubectl explain deployments --recursive --max-depth=2
#
# IMPORTANT:
# kubectl explain retrieves documentation from the API server.
# The available fields and descriptions depend on the API resources
# and schemas supported by your Kubernetes cluster.
###############################################################################
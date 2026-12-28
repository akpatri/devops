#!/bin/bash

# ============================================================
# KUBECTL DESCRIBE
# ============================================================
#
# PURPOSE:
# kubectl describe displays detailed information about
# Kubernetes resources.
#
# It is one of the most useful commands for troubleshooting.
#
# It can show:
#   - Resource configuration.
#   - Current status.
#   - Container information.
#   - Pod conditions.
#   - Node information.
#   - Related resources.
#   - Events associated with the resource.
#   - Controller information.
#
# Common resources to describe:
#   - Pods
#   - Nodes
#   - Deployments
#   - Services
#   - ReplicaSets
#   - StatefulSets
#   - PersistentVolumeClaims
#   - ConfigMaps
#   - Secrets
#   - Jobs
#   - CronJobs
#
# ============================================================
# 1. BASIC SYNTAX
# ============================================================
#
# kubectl describe (-f FILENAME | TYPE [NAME_PREFIX | -l LABEL] | TYPE/NAME)
#
# You can identify resources in different ways:
#
# TYPE:
#   Resource type, such as pods, nodes, services, deployments.
#
# NAME:
#   Exact name of the resource.
#
# NAME_PREFIX:
#   A name prefix used to find matching resources if
#   an exact resource name does not exist.
#
# -l LABEL:
#   Selects resources using labels.
#
# -f FILENAME:
#   Identifies resources using a file, directory, or URL.
#
# TYPE/NAME:
#   Combines the resource type and resource name.
#
# ============================================================
# 2. DESCRIBE A NODE
# ============================================================
#
# Example:
#
kubectl describe nodes kubernetes-node-emt8
#
# Displays detailed information about the selected node.
#
# Important sections may include:
#
# Name:
#   Name of the Kubernetes node.
#
# Roles:
#   Roles assigned to the node, such as control-plane or worker.
#
# Labels:
#   Labels assigned to the node.
#
# Annotations:
#   Additional metadata attached to the node.
#
# Taints:
#   Restrictions that affect which Pods can schedule
#   onto the node.
#
# Conditions:
#   Health conditions such as Ready, MemoryPressure,
#   DiskPressure, and PIDPressure.
#
# Capacity:
#   Total CPU, memory, and other resources available.
#
# Allocatable:
#   Resources available for scheduling Pods.
#
# Non-terminated Pods:
#   Pods currently assigned to the node.
#
# Events:
#   Recent events related to the node.
#
# Useful when investigating:
#   - Node NotReady problems.
#   - CPU or memory pressure.
#   - Disk pressure.
#   - Scheduling failures.
#
# ============================================================
# 3. DESCRIBE A POD
# ============================================================
#
# Example:
#
kubectl describe pod nginx
#
# You can also use the plural resource name:
#
kubectl describe pods nginx
#
# Or TYPE/NAME format:
#
kubectl describe pods/nginx
#
# Important sections may include:
#
# Name:
#   Name of the Pod.
#
# Namespace:
#   Namespace where the Pod exists.
#
# Node:
#   Node on which the Pod is scheduled.
#
# Status:
#   Current Pod status.
#
# IP:
#   Pod IP address.
#
# Containers:
#   Information about containers inside the Pod.
#
# Image:
#   Container image being used.
#
# State:
#   Current container state, such as Running,
#   Waiting, or Terminated.
#
# Last State:
#   Previous container state, if available.
#
# Ready:
#   Whether the container is ready.
#
# Restart Count:
#   Number of container restarts.
#
# Events:
#   Events related to the Pod.
#
# Useful when investigating:
#   - CrashLoopBackOff.
#   - ImagePullBackOff.
#   - Container startup failures.
#   - Failed scheduling.
#   - Failed volume mounts.
#   - Readiness and liveness probe failures.
#
# ============================================================
# 4. DESCRIBE A RESOURCE USING TYPE AND NAME
# ============================================================
#
# General format:
#
# kubectl describe TYPE NAME
#
# Examples:
#
# Describe a Deployment:
#
kubectl describe deployment nginx
#
# Describe a Service:
#
kubectl describe service nginx
#
# Describe a ReplicaSet:
#
kubectl describe replicaset nginx
#
# Describe a StatefulSet:
#
kubectl describe statefulset mysql
#
# Describe a PersistentVolumeClaim:
#
kubectl describe pvc database-storage
#
# Describe a ConfigMap:
#
kubectl describe configmap application-config
#
# Describe a Secret:
#
kubectl describe secret database-secret
#
# Describe a Job:
#
kubectl describe job backup-job
#
# Describe a CronJob:
#
kubectl describe cronjob daily-backup
#
# NOTE:
# Resource names and types must exist in the cluster.
#
# Use this command to discover supported resource types:
#
kubectl api-resources
#
# ============================================================
# 5. DESCRIBE ALL RESOURCES OF A TYPE
# ============================================================
#
# If you specify only the resource type without a name,
# kubectl describes all resources of that type in the
# selected namespace.
#
# Example:
#
# Describe all Pods in the current namespace:
#
kubectl describe pods
#
# Describe all Deployments:
#
kubectl describe deployments
#
# Describe all Services:
#
kubectl describe services
#
# Useful when you want to inspect multiple resources
# in the same namespace.
#
# ============================================================
# 6. NAME PREFIX MATCHING
# ============================================================
#
# kubectl describe supports resource name prefixes.
#
# Example:
#
kubectl describe pods frontend
#
# How matching works:
#
# Step 1:
#   Kubernetes first checks whether a Pod named exactly
#   "frontend" exists.
#
# Step 2:
#   If no exact match exists, kubectl displays resources
#   whose names begin with "frontend".
#
# Example Pod names:
#
#   frontend-7d8f9c6b5d-a1b2c
#   frontend-7d8f9c6b5d-d3e4f
#   frontend-7d8f9c6b5d-g5h6i
#
# If there is no Pod named exactly "frontend",
# the command can display Pods with this prefix.
#
# This is useful when inspecting Pods created by
# Deployments or other controllers.
#
# IMPORTANT:
# If an exact match exists, kubectl uses that exact resource
# rather than falling back to prefix matching.
#
# ============================================================
# 7. DESCRIBE A RESOURCE USING A FILE
# ============================================================
#
# -f, --filename
#
# Specifies a filename, directory, or URL containing
# the resource to describe.
#
# Example:
#
kubectl describe -f pod.json
#
# Another example:
#
kubectl describe -f pod.yaml
#
# You can also use the long form:
#
kubectl describe --filename=pod.yaml
#
# Useful when you have a Kubernetes manifest and want
# to inspect the corresponding resource.
#
# IMPORTANT:
# The resource described must be identifiable in the cluster.
# The file is used to identify the resource; describe is
# not a command for creating or applying it.
#
# ============================================================
# 8. -l, --selector
# ============================================================
#
# Specifies a label selector to filter resources.
#
# Labels are key-value pairs attached to Kubernetes objects.
#
# Example Pod labels:
#
#   app=frontend
#   environment=production
#   tier=web
#
# Describe Pods with a particular label:
#
kubectl describe pods -l app=frontend
#
# This describes Pods whose label is:
#
#   app=frontend
#
# ------------------------------------------------------------
# LABEL SELECTOR OPERATORS
# ------------------------------------------------------------
#
# 1. Equality (=)
#
# Select objects where app equals frontend.
#
kubectl describe pods -l app=frontend
#
# 2. Equality (==)
#
# Same meaning as =.
#
kubectl describe pods -l app==frontend
#
# 3. Inequality (!=)
#
# Select objects where environment is not production.
#
kubectl describe pods -l environment!=production
#
# 4. IN
#
# Select objects where environment is one of the listed values.
#
kubectl describe pods -l 'environment in (dev,test)'
#
# 5. NOTIN
#
# Select objects where environment is not one of the
# listed values.
#
kubectl describe pods -l 'environment notin (dev,test)'
#
# ------------------------------------------------------------
# MULTIPLE LABEL CONDITIONS
# ------------------------------------------------------------
#
# You can combine multiple label requirements using commas.
#
# Example:
#
kubectl describe pods \
  -l 'app=frontend,environment=production'
#
# This selects Pods satisfying BOTH conditions:
#
#   app=frontend
#   environment=production
#
# Another example:
#
kubectl describe pods \
  -l 'app=backend,tier in (api,worker)'
#
# Matching objects must satisfy all specified constraints.
#
# Useful when a namespace contains many Pods and you
# only want to inspect a particular application.
#
# ============================================================
# 9. -A, --all-namespaces
# ============================================================
#
# Describes matching resources across all namespaces.
#
# Example:
#
kubectl describe pods --all-namespaces
#
# Short form:
#
kubectl describe pods -A
#
# Useful when:
#   - You do not know which namespace contains a Pod.
#   - You are troubleshooting a cluster-wide issue.
#   - You need to inspect resources across applications.
#
# Example:
# Describe all Pods with the label app=frontend
# across every namespace:
#
kubectl describe pods \
  --all-namespaces \
  -l app=frontend
#
# IMPORTANT:
# When -A is specified, the namespace in the current
# context is ignored, even if --namespace is specified.
#
# ============================================================
# 10. --chunk-size
# ============================================================
#
# Default: 500
#
# Controls how many resources are returned in each chunk
# when retrieving large lists.
#
# Example:
#
kubectl describe pods --chunk-size=100
#
# This requests the resource list in chunks of 100.
#
# Another example:
#
kubectl describe pods --chunk-size=50
#
# Set the value to 0 to disable chunking:
#
kubectl describe pods --chunk-size=0
#
# Useful when:
#   - A namespace contains many resources.
#   - You are working with large clusters.
#   - You want to control how large list requests are handled.
#
# IMPORTANT:
# Chunk size controls list retrieval behavior.
# It does not limit the total number of resources described.
#
# ============================================================
# 11. --show-events
# ============================================================
#
# Default behavior:
#
# For a single object:
#   Events are displayed by default.
#
# For multiple objects:
#   Events are not displayed by default.
#
# For prefix matching:
#   Events are not displayed by default.
#
# This option controls whether related Kubernetes events
# are included in the description.
#
# Example:
#
kubectl describe pod nginx --show-events=true
#
# Explicitly hide events:
#
kubectl describe pod nginx --show-events=false
#
# Example with multiple Pods:
#
kubectl describe pods --show-events=true
#
# Useful when troubleshooting:
#   - Failed scheduling.
#   - Image pull errors.
#   - Volume mount failures.
#   - Probe failures.
#   - Container restarts.
#
# Events often provide the reason behind a resource problem.
#
# ============================================================
# 12. -k, --kustomize
# ============================================================
#
# Processes a Kustomize directory.
#
# Example:
#
kubectl describe -k ./application/
#
# Kustomize is used to organize Kubernetes configurations.
#
# Useful when resources are maintained in a directory
# with a kustomization.yaml file.
#
# IMPORTANT:
# --kustomize cannot be used together with:
#
#   -f / --filename
#   -R / --recursive
#
# ============================================================
# 13. -R, --recursive
# ============================================================
#
# Processes the directory specified using -f recursively.
#
# Example:
#
kubectl describe -f ./manifests/ -R
#
# This allows kubectl to process files inside nested
# directories.
#
# Useful when Kubernetes manifests are organized like this:
#
# manifests/
#   frontend/
#     pod.yaml
#     service.yaml
#   backend/
#     deployment.yaml
#     service.yaml
#
# IMPORTANT:
# Use this option with -f / --filename.
# It cannot be combined with -k / --kustomize.
#
# ============================================================
# 14. -h, --help
# ============================================================
#
# Displays help information for the describe command.
#
kubectl describe --help
#
# ============================================================
# 15. PRACTICAL TROUBLESHOOTING SCENARIOS
# ============================================================
#
# SCENARIO 1:
# A Pod is stuck in Pending state.
#
# Step 1: Check Pod status:
#
kubectl get pods
#
# Step 2: Describe the Pod:
#
kubectl describe pod mypod
#
# Look for:
#   - FailedScheduling events.
#   - Insufficient CPU or memory.
#   - Node selector mismatch.
#   - Untolerated taints.
#   - PersistentVolumeClaim problems.
#
# ------------------------------------------------------------
# SCENARIO 2:
# A Pod is showing CrashLoopBackOff.
#
# Describe the Pod:
#
kubectl describe pod mypod
#
# Look for:
#   - Container state.
#   - Last termination state.
#   - Exit code.
#   - Restart count.
#   - Liveness probe failures.
#   - Related events.
#
# You can also inspect application logs:
#
kubectl logs mypod
#
# If the container restarted, inspect previous logs:
#
kubectl logs mypod --previous
#
# ------------------------------------------------------------
# SCENARIO 3:
# A Pod is showing ImagePullBackOff.
#
kubectl describe pod mypod
#
# Look for events such as:
#   - Failed to pull image.
#   - Image not found.
#   - Authentication failure.
#   - Registry connection failure.
#
# ------------------------------------------------------------
# SCENARIO 4:
# A Deployment is not creating the expected Pods.
#
kubectl describe deployment frontend
#
# Look for:
#   - Desired replicas.
#   - Available replicas.
#   - Updated replicas.
#   - Conditions.
#   - Events.
#
# ------------------------------------------------------------
# SCENARIO 5:
# A Kubernetes node is NotReady.
#
kubectl describe node worker-1
#
# Look for:
#   - Ready condition.
#   - MemoryPressure.
#   - DiskPressure.
#   - PIDPressure.
#   - Node events.
#
# ------------------------------------------------------------
# SCENARIO 6:
# Find frontend Pods across all namespaces.
#
kubectl describe pods \
  -A \
  -l app=frontend
#
# Useful when the application is deployed in multiple namespaces.
#
# ============================================================
# 16. COMMON RESOURCE TYPES
# ============================================================
#
# Describe a Pod:
#   kubectl describe pod nginx
#
# Describe all Pods:
#   kubectl describe pods
#
# Describe a Node:
#   kubectl describe node worker-1
#
# Describe a Deployment:
#   kubectl describe deployment frontend
#
# Describe a ReplicaSet:
#   kubectl describe rs frontend
#
# Describe a Service:
#   kubectl describe service frontend
#
# Describe a StatefulSet:
#   kubectl describe statefulset mysql
#
# Describe a DaemonSet:
#   kubectl describe daemonset monitoring
#
# Describe a PersistentVolume:
#   kubectl describe pv database-volume
#
# Describe a PersistentVolumeClaim:
#   kubectl describe pvc database-storage
#
# Describe a ConfigMap:
#   kubectl describe configmap app-config
#
# Describe a Secret:
#   kubectl describe secret app-secret
#
# Describe a Job:
#   kubectl describe job backup-job
#
# Describe a CronJob:
#   kubectl describe cronjob daily-backup
#
# Find supported resource types:
#
kubectl api-resources
#
# ============================================================
# 17. QUICK REFERENCE
# ============================================================
#
# Describe one Pod:
#   kubectl describe pod nginx
#
# Describe one Node:
#   kubectl describe node worker-1
#
# Describe all Pods:
#   kubectl describe pods
#
# Describe Pods using a label:
#   kubectl describe pods -l app=frontend
#
# Describe Pods across all namespaces:
#   kubectl describe pods -A
#
# Describe a resource using a file:
#   kubectl describe -f pod.yaml
#
# Describe with events:
#   kubectl describe pod nginx --show-events=true
#
# Describe without events:
#   kubectl describe pod nginx --show-events=false
#
# Process a directory recursively:
#   kubectl describe -f ./manifests/ -R
#
# Display help:
#   kubectl describe --help
#
# ============================================================
# 18. DESCRIBE VS GET VS LOGS
# ============================================================
#
# kubectl get:
#   Shows a resource's basic information and status.
#
# Example:
#   kubectl get pods
#
# kubectl describe:
#   Shows detailed resource information and related events.
#
# Example:
#   kubectl describe pod nginx
#
# kubectl logs:
#   Shows output produced by a container.
#
# Example:
#   kubectl logs nginx
#
# COMMON TROUBLESHOOTING WORKFLOW:
#
# Step 1: Find the problem resource:
#
kubectl get pods
#
# Step 2: Inspect detailed information:
#
kubectl describe pod nginx
#
# Step 3: Inspect application logs:
#
kubectl logs nginx
#
# Step 4: If the container restarted, inspect previous logs:
#
kubectl logs nginx --previous
#
# ============================================================
# IMPORTANT REMINDERS
# ============================================================
#
# 1. describe is a read-only inspection command.
#
# 2. If you specify only a resource type, kubectl describes
#    all matching resources in the selected namespace.
#
# 3. An exact resource name is checked before prefix matching.
#
# 4. Use -l to filter resources by labels.
#
# 5. Use -A to inspect resources across all namespaces.
#
# 6. Events are shown by default for a single object,
#    but not by default for multiple objects or prefix matches.
#
# 7. Use kubectl logs when you need application output.
#
# 8. Use kubectl describe when you need resource details,
#    status, conditions, and troubleshooting events.
#
# ============================================================
# END OF KUBECTL DESCRIBE GUIDE
# ============================================================
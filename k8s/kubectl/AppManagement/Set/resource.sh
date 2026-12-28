#!/bin/bash

# ============================================================
# KUBECTL SET RESOURCES
# ============================================================
#
# PURPOSE:
#   kubectl set resources updates CPU and memory requests and
#   limits for containers inside Kubernetes Pod templates.
#
#   It is commonly used to:
#     - Allocate CPU and memory to application containers.
#     - Restrict how much CPU or memory a container can use.
#     - Fix Pods that are consuming too many resources.
#     - Improve resource allocation across cluster nodes.
#     - Adjust resource settings for Deployments and StatefulSets.
#
# SUPPORTED RESOURCE TYPES:
#   Any supported Kubernetes resource that defines a Pod template.
#
#   Common examples:
#     pod (po)
#     deployment (deploy)
#     daemonset (ds)
#     statefulset (sts)
#     replicaset (rs)
#     replicationcontroller (rc)
#     cronjob (cj)
#
#   Use this command to see available resource types:
#
#     kubectl api-resources
#
# IMPORTANT:
#   Updating a controller's Pod template normally triggers a rollout.
#   Existing Pods are replaced with Pods using the updated resources.
#
# ============================================================
# 1. BASIC SYNTAX
# ============================================================
#
# kubectl set resources (-f FILENAME | TYPE NAME) \
#   [--limits=LIMITS] \
#   [--requests=REQUESTS]
#
# TYPE:
#   Kubernetes resource type, such as deployment or statefulset.
#
# NAME:
#   Name of the resource.
#
# FILENAME:
#   YAML or JSON file identifying the resource.
#
# --limits:
#   Sets resource limits for the selected containers.
#
# --requests:
#   Sets resource requests for the selected containers.
#
# Example:
#
#   kubectl set resources deployment nginx \
#     --requests=cpu=100m,memory=256Mi \
#     --limits=cpu=200m,memory=512Mi
#
# This sets:
#   CPU request:     100 millicores
#   Memory request:  256 MiB
#   CPU limit:       200 millicores
#   Memory limit:    512 MiB
#
# ============================================================
# 2. UNDERSTAND CPU AND MEMORY REQUESTS
# ============================================================
#
# A resource request tells Kubernetes how much CPU or memory
# a container needs.
#
# Example:
#
#   resources:
#     requests:
#       cpu: "100m"
#       memory: "256Mi"
#
# CPU request:
#   100m means 100 millicores.
#   This is one-tenth of one CPU core.
#
# Memory request:
#   256Mi means 256 mebibytes of memory.
#
# WHY REQUESTS MATTER:
#
#   Kubernetes uses resource requests when deciding which Node
#   has enough available resources to schedule a Pod.
#
#   If a Pod requests:
#
#     CPU:    500m
#     Memory: 512Mi
#
#   Kubernetes considers those requested amounts when scheduling it.
#
# IMPORTANT:
#   A request is not a hard maximum.
#   A container can sometimes use more than its CPU request
#   if CPU resources are available and no limit prevents it.
#
# ============================================================
# 3. UNDERSTAND CPU AND MEMORY LIMITS
# ============================================================
#
# A resource limit defines the maximum resource amount
# Kubernetes allows a container to use.
#
# Example:
#
#   resources:
#     limits:
#       cpu: "200m"
#       memory: "512Mi"
#
# CPU limit:
#   200m means 0.2 CPU core.
#
#   If the container tries to use more CPU than its limit,
#   it is throttled.
#
# Memory limit:
#   512Mi means 512 mebibytes.
#
#   If a container exceeds its memory limit, it may be terminated
#   by the Linux kernel with an out-of-memory (OOM) event.
#
# IMPORTANT DIFFERENCE:
#
#   CPU limit:
#     Usually causes CPU throttling when exceeded.
#
#   Memory limit:
#     Can cause the container to be terminated if memory usage
#     exceeds the limit.
#
# ============================================================
# 4. REQUESTS VS LIMITS
# ============================================================
#
# Example:
#
#   resources:
#     requests:
#       cpu: "100m"
#       memory: "256Mi"
#     limits:
#       cpu: "500m"
#       memory: "512Mi"
#
# Meaning:
#
#   CPU request = 100m
#     Kubernetes schedules the Pod based on this CPU request.
#
#   CPU limit = 500m
#     The container can use up to 500m CPU before throttling.
#
#   Memory request = 256Mi
#     Kubernetes considers this amount when scheduling the Pod.
#
#   Memory limit = 512Mi
#     The container has a memory limit of 512Mi.
#
# SIMPLE WAY TO REMEMBER:
#
#   REQUEST = How much resource the container asks Kubernetes
#             to reserve for scheduling purposes.
#
#   LIMIT   = Maximum resource usage allowed for the container.
#
# ============================================================
# 5. CPU UNITS
# ============================================================
#
# Kubernetes CPU values can be expressed in cores or millicores.
#
# Examples:
#
#   cpu: "1"
#     One full CPU core.
#
#   cpu: "2"
#     Two CPU cores.
#
#   cpu: "500m"
#     Half of one CPU core.
#
#   cpu: "250m"
#     One-quarter of one CPU core.
#
#   cpu: "100m"
#     One-tenth of one CPU core.
#
#   cpu: "50m"
#     0.05 CPU core.
#
# Conversion:
#
#   1000m = 1 CPU
#    500m = 0.5 CPU
#    250m = 0.25 CPU
#    100m = 0.1 CPU
#
# IMPORTANT:
#   The letter m means millicores.
#   It does not mean megabytes.
#
# ============================================================
# 6. MEMORY UNITS
# ============================================================
#
# Kubernetes memory values commonly use binary or decimal units.
#
# Binary units:
#
#   Ki = Kibibyte
#   Mi = Mebibyte
#   Gi = Gibibyte
#
# Examples:
#
#   memory: "128Mi"
#   memory: "256Mi"
#   memory: "512Mi"
#   memory: "1Gi"
#   memory: "2Gi"
#
# Decimal units:
#
#   K = Kilobyte
#   M = Megabyte
#   G = Gigabyte
#
# Examples:
#
#   memory: "128M"
#   memory: "512M"
#   memory: "1G"
#
# IMPORTANT:
#   Mi and M are not exactly the same.
#   Gi and G are not exactly the same.
#
#   Mi, Gi use powers of 1024.
#   M, G use powers of 1000.
#
# ============================================================
# 7. SET RESOURCE LIMITS
# ============================================================
#
# Example:
#
#   kubectl set resources deployment nginx \
#     --limits=cpu=200m,memory=512Mi
#
# Explanation:
#
#   deployment nginx:
#     Selects the Deployment named nginx.
#
#   --limits:
#     Sets container resource limits.
#
#   cpu=200m:
#     Sets the CPU limit to 200 millicores.
#
#   memory=512Mi:
#     Sets the memory limit to 512 MiB.
#
# Practical scenario:
#   Your nginx container is using too much CPU and memory.
#   You want to restrict its maximum resource usage.
#
#   kubectl set resources deployment nginx \
#     --limits=cpu=200m,memory=512Mi
#
# IMPORTANT:
#   This example changes limits but does not explicitly set requests.
#
# ============================================================
# 8. SET RESOURCE REQUESTS
# ============================================================
#
# Example:
#
#   kubectl set resources deployment nginx \
#     --requests=cpu=100m,memory=256Mi
#
# Explanation:
#
#   --requests:
#     Sets resource requests.
#
#   cpu=100m:
#     Requests 100 millicores of CPU.
#
#   memory=256Mi:
#     Requests 256 MiB of memory.
#
# Practical scenario:
#   Your application needs at least a small amount of CPU
#   and memory to run reliably.
#
#   You want Kubernetes to consider those requirements
#   when scheduling the Pod.
#
#   kubectl set resources deployment nginx \
#     --requests=cpu=100m,memory=256Mi
#
# ============================================================
# 9. SET BOTH REQUESTS AND LIMITS
# ============================================================
#
# Example:
#
#   kubectl set resources deployment nginx \
#     --requests=cpu=100m,memory=256Mi \
#     --limits=cpu=200m,memory=512Mi
#
# Result:
#
#   requests:
#     cpu: 100m
#     memory: 256Mi
#
#   limits:
#     cpu: 200m
#     memory: 512Mi
#
# Practical scenario:
#   You are deploying a small web application.
#
#   You want:
#     - A guaranteed scheduling request of 100m CPU.
#     - A guaranteed scheduling request of 256Mi memory.
#     - A maximum CPU usage of 200m.
#     - A maximum memory usage of 512Mi.
#
#   This command configures both requests and limits.
#
# ============================================================
# 10. SELECT A PARTICULAR CONTAINER USING -c
# ============================================================
#
# Example:
#
#   kubectl set resources deployment nginx \
#     -c=nginx \
#     --limits=cpu=200m,memory=512Mi
#
# Explanation:
#
#   -c or --containers:
#     Selects which containers in the Pod template should
#     receive the resource changes.
#
#   nginx:
#     The name of the container to update.
#
# Default:
#   "*" (all containers)
#
# Example Pod template with two containers:
#
#   containers:
#   - name: nginx
#     image: nginx:1.27
#   - name: log-agent
#     image: fluentd:v1.16
#
# Update only nginx:
#
#   kubectl set resources deployment nginx \
#     -c=nginx \
#     --requests=cpu=100m,memory=128Mi
#
# Update only log-agent:
#
#   kubectl set resources deployment nginx \
#     -c=log-agent \
#     --requests=cpu=50m,memory=64Mi
#
# Update all containers:
#
#   kubectl set resources deployment nginx \
#     --requests=cpu=100m,memory=128Mi
#
# Because the default container selector is "*",
# all containers are selected unless -c is specified.
#
# Wildcard example:
#
#   kubectl set resources deployment nginx \
#     -c='*' \
#     --limits=cpu=200m,memory=512Mi
#
# ============================================================
# 11. REMOVE RESOURCE REQUESTS AND LIMITS
# ============================================================
#
# The documented example uses zero values:
#
#   kubectl set resources deployment nginx \
#     --limits=cpu=0,memory=0 \
#     --requests=cpu=0,memory=0
#
# Explanation:
#   Sets the selected resource quantities to zero.
#
# IMPORTANT:
#   A zero quantity is not necessarily the same as removing
#   the requests or limits fields from the Pod specification.
#
#   If your goal is to remove resource settings entirely,
#   inspect the resulting Pod template and use an appropriate
#   manifest or patch operation if necessary.
#
# Check the result:
#
#   kubectl get deployment nginx -o yaml
#
# Look under:
#
#   spec:
#     template:
#       spec:
#         containers:
#         - name: nginx
#           resources:
#
# ============================================================
# 12. AUTOMATIC REQUEST DEFAULTING WHEN A LIMIT IS SET
# ============================================================
#
# Kubernetes documentation describes this behavior:
#
#   If a limit is specified and a request is omitted for the
#   same resource, the request defaults to the limit.
#
# Example:
#
#   kubectl set resources deployment nginx \
#     --limits=cpu=200m,memory=512Mi
#
# If no request is specified for those resources, Kubernetes
# may default the requests to the corresponding limits.
#
# Conceptual result:
#
#   requests:
#     cpu: 200m
#     memory: 512Mi
#
#   limits:
#     cpu: 200m
#     memory: 512Mi
#
# IMPORTANT:
#   Admission configuration, including LimitRange policies,
#   can also influence default resource values.
#
#   Always inspect the resulting Pod template to confirm
#   what values were applied.
#
# ============================================================
# 13. PRACTICAL SCENARIO: UPDATE A DEPLOYMENT
# ============================================================
#
# Situation:
#   Your nginx Deployment has no resource requests or limits.
#   You want to configure them.
#
# Step 1: Check the Deployment:
#
#   kubectl get deployment nginx
#
# Step 2: Inspect its current resource settings:
#
#   kubectl get deployment nginx -o yaml
#
# Step 3: Set requests and limits:
#
#   kubectl set resources deployment nginx \
#     --requests=cpu=100m,memory=256Mi \
#     --limits=cpu=200m,memory=512Mi
#
# Step 4: Wait for the Deployment rollout:
#
#   kubectl rollout status deployment/nginx
#
# Step 5: Check the new Pods:
#
#   kubectl get pods
#
# Step 6: Inspect the Deployment:
#
#   kubectl describe deployment nginx
#
# Step 7: Inspect a Pod's resource settings:
#
#   kubectl describe pod POD_NAME
#
# ============================================================
# 14. PRACTICAL SCENARIO: UPDATE ONLY ONE CONTAINER
# ============================================================
#
# Situation:
#   A Deployment contains:
#
#     nginx
#     log-agent
#
#   You want to change resource settings only for nginx.
#
# Command:
#
#   kubectl set resources deployment nginx \
#     -c=nginx \
#     --requests=cpu=200m,memory=256Mi \
#     --limits=cpu=500m,memory=512Mi
#
# Result:
#   nginx receives the new requests and limits.
#   log-agent is not selected by this command.
#
# ============================================================
# 15. PRACTICAL SCENARIO: UPDATE ALL CONTAINERS
# ============================================================
#
# Situation:
#   A Deployment has multiple containers.
#   You want to apply the same resource settings to every container.
#
# Command:
#
#   kubectl set resources deployment nginx \
#     --requests=cpu=100m,memory=128Mi \
#     --limits=cpu=200m,memory=256Mi
#
# Explanation:
#   The default container selection is "*".
#   Therefore, all containers in the selected Pod template
#   receive the resource changes.
#
# IMPORTANT:
#   Different containers may have different resource needs.
#   Applying identical values to every container may not
#   be appropriate for production workloads.
#
# ============================================================
# 16. UPDATE USING A YAML FILE
# ============================================================
#
# Example:
#
#   kubectl set resources -f deployment.yaml \
#     --limits=cpu=200m,memory=512Mi
#
# Explanation:
#   -f deployment.yaml:
#     Identifies the Kubernetes resource using a file.
#
#   --limits:
#     Updates the selected containers' resource limits.
#
# Directory example:
#
#   kubectl set resources -f ./manifests/ \
#     --requests=cpu=100m,memory=256Mi
#
# ============================================================
# 17. LOCAL MODE: DO NOT CONTACT THE API SERVER
# ============================================================
#
# Example:
#
#   kubectl set resources -f deployment.yaml \
#     --limits=cpu=200m,memory=512Mi \
#     --local -o yaml
#
# Explanation:
#
#   --local:
#     Processes the resource locally.
#     Does not contact the Kubernetes API server.
#
#   -o yaml:
#     Prints the resulting object as YAML.
#
# Practical scenario:
#   You have a Deployment YAML file on your laptop.
#   You want to preview the resource changes without modifying
#   the live cluster.
#
# IMPORTANT:
#   Local mode does not retrieve the latest live resource.
#   It operates on the local resource definition.
#
# ============================================================
# 18. DRY RUN
# ============================================================
#
# --dry-run controls whether the resource change is persisted.
#
# Default:
#   none
#
# Accepted values:
#   none
#   client
#   server
#
# A) NORMAL UPDATE
#
#   kubectl set resources deployment nginx \
#     --requests=cpu=100m,memory=256Mi \
#     --limits=cpu=200m,memory=512Mi
#
#   none:
#     Normal operation.
#     The update is sent to the API server and persisted.
#
# B) CLIENT DRY RUN
#
#   kubectl set resources deployment nginx \
#     --requests=cpu=100m,memory=256Mi \
#     --limits=cpu=200m,memory=512Mi \
#     --dry-run=client -o yaml
#
#   client:
#     Processes the change locally and prints the result.
#     Does not persist the change to the cluster.
#
# C) SERVER DRY RUN
#
#   kubectl set resources deployment nginx \
#     --requests=cpu=100m,memory=256Mi \
#     --limits=cpu=200m,memory=512Mi \
#     --dry-run=server -o yaml
#
#   server:
#     Sends a dry-run request to the API server.
#     The server processes the request without persisting it.
#
# Practical scenario:
#   Before changing production resource settings,
#   preview the resulting configuration.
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
#   Selects all resources of the specified resource types
#   in the current namespace.
#
# Example:
#
#   kubectl set resources deployments \
#     --all \
#     --limits=cpu=200m,memory=512Mi
#
# Meaning:
#   Updates all matching Deployments in the current namespace.
#
# Use carefully because multiple workloads may be affected.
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
# Example:
#
#   kubectl set resources deployment nginx \
#     --limits=cpu=200m \
#     --dry-run=client \
#     -o go-template \
#     --allow-missing-template-keys=true
#
# ------------------------------------------------------------
# -c, --containers
# ------------------------------------------------------------
#
# Default: "*"
#
# Description:
#   Selects which containers inside the Pod template
#   receive the resource changes.
#
# Example:
#
#   kubectl set resources deployment nginx \
#     -c=nginx \
#     --limits=cpu=200m,memory=512Mi
#
# Select all containers:
#
#   kubectl set resources deployment nginx \
#     -c='*' \
#     --limits=cpu=200m,memory=512Mi
#
# ------------------------------------------------------------
# --dry-run
# ------------------------------------------------------------
#
# Default: none
#
# Accepted values:
#   none
#   client
#   server
#
# Description:
#   Controls whether the change is persisted.
#
# none:
#   Normal operation; persist the update.
#
# client:
#   Process locally and print the resulting object.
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
#   Specifies the name of the manager used to track
#   field ownership.
#
# Example:
#
#   kubectl set resources deployment nginx \
#     --limits=cpu=200m,memory=512Mi \
#     --field-manager=resource-manager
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
#   kubectl set resources -f deployment.yaml \
#     --limits=cpu=200m,memory=512Mi
#
# ------------------------------------------------------------
# -h, --help
# ------------------------------------------------------------
#
# Description:
#   Displays help information for the set resources command.
#
# Example:
#
#   kubectl set resources --help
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
#   kubectl set resources -k ./overlays/production \
#     --limits=cpu=200m,memory=512Mi
#
# IMPORTANT:
#   Cannot be combined with -f or -R.
#
# ------------------------------------------------------------
# --limits
# ------------------------------------------------------------
#
# Description:
#   Sets resource limits for the selected containers.
#
# Format:
#
#   --limits=cpu=VALUE,memory=VALUE
#
# Example:
#
#   kubectl set resources deployment nginx \
#     --limits=cpu=500m,memory=1Gi
#
# Meaning:
#   CPU limit:    500 millicores.
#   Memory limit: 1 GiB.
#
# You can specify CPU and memory together.
#
# ------------------------------------------------------------
# --local
# ------------------------------------------------------------
#
# Description:
#   Runs locally without contacting the API server.
#
# Example:
#
#   kubectl set resources -f deployment.yaml \
#     --limits=cpu=200m,memory=512Mi \
#     --local -o yaml
#
# Useful for local manifest processing and previewing.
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
#   kubectl set resources deployment nginx \
#     --limits=cpu=200m,memory=512Mi \
#     --dry-run=client -o yaml
#
# JSON example:
#
#   kubectl set resources deployment nginx \
#     --limits=cpu=200m,memory=512Mi \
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
#   kubectl set resources -f ./manifests/ \
#     --recursive \
#     --limits=cpu=200m,memory=512Mi
#
# Useful when manifests are organized in nested directories.
#
# ------------------------------------------------------------
# --requests
# ------------------------------------------------------------
#
# Description:
#   Sets resource requests for the selected containers.
#
# Format:
#
#   --requests=cpu=VALUE,memory=VALUE
#
# Example:
#
#   kubectl set resources deployment nginx \
#     --requests=cpu=100m,memory=256Mi
#
# Meaning:
#   CPU request:    100 millicores.
#   Memory request: 256 MiB.
#
# Kubernetes uses requests when scheduling Pods.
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
# Example:
#
#   kubectl set resources deployment \
#     -l app=frontend \
#     --limits=cpu=200m,memory=512Mi
#
# Updates Deployments with the label app=frontend.
#
# Multiple conditions:
#
#   kubectl set resources deployment \
#     -l app=frontend,environment=production \
#     --limits=cpu=200m,memory=512Mi
#
# All specified label conditions must match.
#
# IMPORTANT:
#   The selector chooses Kubernetes resources.
#   It does not choose containers.
#   Use -c or --containers to select containers.
#
# ------------------------------------------------------------
# --show-managed-fields
# ------------------------------------------------------------
#
# Description:
#   Includes managedFields information when printing objects
#   in JSON or YAML format.
#
# Example:
#
#   kubectl set resources deployment nginx \
#     --limits=cpu=200m,memory=512Mi \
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
#   kubectl set resources deployment nginx \
#     --limits=cpu=200m \
#     --dry-run=client \
#     -o go-template \
#     --template='{{.metadata.name}}'
#
# This prints the resource name using a Go template.
#
# ============================================================
# 20. RELATED COMMANDS
# ============================================================
#
# View resource requests and limits on a Deployment:
#
#   kubectl get deployment nginx -o yaml
#
# View resource requests and limits on a Pod:
#
#   kubectl describe pod POD_NAME
#
# View CPU and memory usage of Pods:
#
#   kubectl top pod
#
# View usage of individual containers:
#
#   kubectl top pod POD_NAME --containers
#
# View CPU and memory usage of Nodes:
#
#   kubectl top node
#
# View Node resource capacity and allocatable resources:
#
#   kubectl describe node NODE_NAME
#
# View available resource types:
#
#   kubectl api-resources
#
# Check rollout status:
#
#   kubectl rollout status deployment/nginx
#
# ============================================================
# 21. IMPORTANT: RESOURCE REQUESTS AFFECT SCHEDULING
# ============================================================
#
# Suppose a Node has 4 CPU cores available for scheduling.
#
# Pod A requests:
#   CPU: 1
#
# Pod B requests:
#   CPU: 2
#
# Pod C requests:
#   CPU: 1
#
# Total CPU requests:
#   1 + 2 + 1 = 4 CPU cores.
#
# Kubernetes considers these requests when scheduling
# additional Pods on that Node.
#
# A new Pod requesting another CPU core may not fit there.
#
# IMPORTANT:
#   Scheduling is based on resource requests and Node allocatable
#   resources, along with other scheduling constraints.
#
#   It is not based simply on the Node's current CPU usage.
#
# ============================================================
# 22. IMPORTANT: RESOURCE SETTINGS ARE PER CONTAINER
# ============================================================
#
# A Pod can contain multiple containers.
#
# Example:
#
#   containers:
#   - name: web
#     resources:
#       requests:
#         cpu: "200m"
#         memory: "256Mi"
#       limits:
#         cpu: "500m"
#         memory: "512Mi"
#
#   - name: sidecar
#     resources:
#       requests:
#         cpu: "50m"
#         memory: "64Mi"
#       limits:
#         cpu: "100m"
#         memory: "128Mi"
#
# Each container can have different resource settings.
#
# Pod-level resource consumption is generally considered
# from the resources assigned to its containers, with additional
# rules applying to init containers and newer Pod-level resource
# features.
#
# ============================================================
# 23. IMPORTANT: RESOURCE SETTINGS AND ROLLOUTS
# ============================================================
#
# When you update a Deployment's Pod template:
#
#   kubectl set resources deployment nginx \
#     --requests=cpu=200m,memory=256Mi
#
# Kubernetes normally starts a new Deployment rollout.
#
# Why?
#   The Pod template has changed.
#
# The Deployment creates replacement Pods using the new template.
#
# Check rollout:
#
#   kubectl rollout status deployment/nginx
#
# Check Pods:
#
#   kubectl get pods
#
# IMPORTANT:
#   Updating a standalone Pod is different.
#   Pod resource fields may be immutable or restricted from
#   modification depending on the field and Kubernetes version.
#   A controller-managed Pod should generally be updated through
#   its owning controller's Pod template.
#
# ============================================================
# 24. COMMON ERRORS AND TROUBLESHOOTING
# ============================================================
#
# ERROR: Insufficient CPU
#
# Possible reason:
#   The Pod's CPU request is too large for available Node
#   allocatable CPU.
#
# Check:
#
#   kubectl describe pod POD_NAME
#
#   kubectl describe node NODE_NAME
#
#   kubectl get events
#
# Possible solution:
#   Review whether the CPU request is appropriate for the workload.
#
# ------------------------------------------------------------
# ERROR: Insufficient memory
# ------------------------------------------------------------
#
# Possible reason:
#   The Pod's memory request cannot fit on available Nodes.
#
# Check:
#
#   kubectl describe pod POD_NAME
#
#   kubectl describe node NODE_NAME
#
# Review the memory request and available Node allocatable memory.
#
# ------------------------------------------------------------
# ERROR: OOMKilled
# ------------------------------------------------------------
#
# Possible reason:
#   The container exceeded its memory limit.
#
# Check:
#
#   kubectl describe pod POD_NAME
#
#   kubectl get pod POD_NAME -o yaml
#
# Look for:
#
#   Last State:
#     Terminated:
#       Reason: OOMKilled
#
# Possible solution:
#   Investigate actual memory usage and increase the memory limit
#   if the workload genuinely needs more memory and the cluster
#   has sufficient capacity.
#
# ------------------------------------------------------------
# CPU throttling
# ------------------------------------------------------------
#
# Possible reason:
#   The container is reaching its CPU limit.
#
# CPU limits can throttle a container.
#
# Check usage:
#
#   kubectl top pod POD_NAME --containers
#
# Review CPU limits:
#
#   kubectl describe pod POD_NAME
#
# Possible solution:
#   Review whether the CPU limit is too restrictive.
#
# ------------------------------------------------------------
# Deployment rollout is stuck
# ------------------------------------------------------------
#
# Check:
#
#   kubectl rollout status deployment/nginx
#
#   kubectl get pods
#
#   kubectl describe deployment nginx
#
#   kubectl get events
#
# Possible causes:
#   - New Pods cannot be scheduled.
#   - Resource requests are too large.
#   - Nodes do not have enough allocatable resources.
#   - New containers are failing readiness checks.
#
# ============================================================
# 25. QUICK COMMAND CHEAT SHEET
# ============================================================
#
# Set CPU and memory limits:
#
#   kubectl set resources deployment nginx \
#     --limits=cpu=200m,memory=512Mi
#
# Set CPU and memory requests:
#
#   kubectl set resources deployment nginx \
#     --requests=cpu=100m,memory=256Mi
#
# Set both requests and limits:
#
#   kubectl set resources deployment nginx \
#     --requests=cpu=100m,memory=256Mi \
#     --limits=cpu=200m,memory=512Mi
#
# Update only one container:
#
#   kubectl set resources deployment nginx \
#     -c=nginx \
#     --limits=cpu=200m,memory=512Mi
#
# Update all containers:
#
#   kubectl set resources deployment nginx \
#     -c='*' \
#     --limits=cpu=200m,memory=512Mi
#
# Update all Deployments:
#
#   kubectl set resources deployments --all \
#     --limits=cpu=200m,memory=512Mi
#
# Update resources selected by label:
#
#   kubectl set resources deployment \
#     -l app=frontend \
#     --requests=cpu=100m,memory=256Mi
#
# Update using a YAML file:
#
#   kubectl set resources -f deployment.yaml \
#     --limits=cpu=200m,memory=512Mi
#
# Preview locally:
#
#   kubectl set resources -f deployment.yaml \
#     --limits=cpu=200m,memory=512Mi \
#     --local -o yaml
#
# Client-side dry run:
#
#   kubectl set resources deployment nginx \
#     --limits=cpu=200m,memory=512Mi \
#     --dry-run=client -o yaml
#
# Server-side dry run:
#
#   kubectl set resources deployment nginx \
#     --limits=cpu=200m,memory=512Mi \
#     --dry-run=server -o yaml
#
# Check resource usage:
#
#   kubectl top pod
#
# Check container-level usage:
#
#   kubectl top pod POD_NAME --containers
#
# Check rollout:
#
#   kubectl rollout status deployment/nginx
#
# ============================================================
# END OF KUBECTL SET RESOURCES GUIDE
# ============================================================
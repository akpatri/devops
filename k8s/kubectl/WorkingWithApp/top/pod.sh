#!/bin/bash

# =============================================================================
# KUBECTL TOP POD
# =============================================================================
#
# PURPOSE:
#   Display CPU and memory usage of Kubernetes Pods.
#
#   The kubectl top pod command helps you identify which Pods are consuming
#   the most CPU or memory in your cluster.
#
#   It is useful when:
#     - An application is consuming too much CPU.
#     - A Pod is consuming more memory than expected.
#     - You want to compare resource usage between Pods.
#     - You want to inspect individual containers inside a Pod.
#     - You want to investigate resource consumption on a specific Node.
#
# IMPORTANT:
#   kubectl top pod requires metrics to be available through the Kubernetes
#   Metrics API. Metrics Server is a common provider.
#
#   Metrics may not be available for a few minutes after a Pod is created
#   because the metrics pipeline needs time to collect and expose data.
#
# =============================================================================
# 1. BASIC SYNTAX
# =============================================================================
#
# Syntax:
#
#   kubectl top pod [NAME | -l LABEL]
#
# Explanation:
#
#   kubectl       Kubernetes command-line tool.
#
#   top           Displays resource usage metrics.
#
#   pod           Specifies that you want metrics for Pods.
#
#   NAME          Optional Pod name. Displays metrics for one specific Pod.
#
#   -l LABEL      Optional label selector. Displays metrics for Pods matching
#                 the specified labels.
#
# Examples:
#
#   kubectl top pod
#
#       Displays metrics for all Pods in the current namespace.
#
#   kubectl top pod nginx-pod
#
#       Displays metrics for the Pod named nginx-pod in the current namespace.
#
# =============================================================================
# 2. UNDERSTANDING THE OUTPUT
# =============================================================================
#
# Example:
#
#   NAME            CPU(cores)   MEMORY(bytes)
#   nginx-pod       25m          64Mi
#   mysql-pod       150m         512Mi
#   backend-pod     300m         256Mi
#
# Column explanations:
#
#   NAME
#       Name of the Pod.
#
#   CPU(cores)
#       Amount of CPU currently consumed by the Pod.
#
#       CPU is commonly displayed in millicores:
#
#         1000m = 1 CPU core
#          500m = 0.5 CPU core
#          250m = 0.25 CPU core
#          100m = 0.1 CPU core
#           25m = 0.025 CPU core
#
#       Example:
#
#         150m means approximately 0.15 CPU core is being consumed.
#
#   MEMORY(bytes)
#       Amount of memory currently consumed by the Pod.
#
#       Common memory units:
#
#         Ki = Kibibytes
#         Mi = Mebibytes
#         Gi = Gibibytes
#
#       Example:
#
#         512Mi means approximately 512 mebibytes of memory.
#
# IMPORTANT:
#   The output shows observed resource consumption.
#   It does not directly show the Pod's CPU or memory requests and limits.
#
# =============================================================================
# 3. DISPLAY METRICS FOR PODS IN THE CURRENT NAMESPACE
# =============================================================================
#
# Command:
#
#   kubectl top pod
#
# Explanation:
#
#   Displays CPU and memory usage for all Pods in the namespace selected
#   by your current kubectl context.
#
#   If your current namespace is default, it displays Pods in default.
#
# Check your current namespace:
#
#   kubectl config view --minify --output 'jsonpath={..namespace}'
#
# IMPORTANT:
#   If the command above prints nothing, the current namespace is usually
#   default.
#
# Practical scenario:
#
#   You have several Pods running in the default namespace and want to
#   identify which one is consuming the most memory.
#
#   Run:
#
#     kubectl top pod
#
# =============================================================================
# 4. DISPLAY METRICS IN A SPECIFIC NAMESPACE
# =============================================================================
#
# OPTION:
#
#   -n, --namespace
#
# Explanation:
#
#   Selects a specific namespace.
#
# Example:
#
#   kubectl top pod --namespace=production
#
# Short form:
#
#   kubectl top pod -n production
#
# Explanation:
#
#   Displays resource usage for Pods in the production namespace.
#
# Practical scenario:
#
#   Your cluster has separate namespaces for development, testing,
#   and production.
#
#   To inspect production Pods:
#
#     kubectl top pod -n production
#
#   To inspect development Pods:
#
#     kubectl top pod -n development
#
# =============================================================================
# 5. DISPLAY METRICS ACROSS ALL NAMESPACES
# =============================================================================
#
# OPTION:
#
#   -A, --all-namespaces
#
# Explanation:
#
#   Displays Pod metrics across every namespace in the cluster.
#
# Example:
#
#   kubectl top pod -A
#
#   Equivalent long form:
#
#   kubectl top pod --all-namespaces
#
# Example output:
#
#   NAMESPACE     NAME             CPU(cores)   MEMORY(bytes)
#   default       nginx-pod        25m          64Mi
#   production    backend-pod      300m         256Mi
#   monitoring    prometheus       500m         1Gi
#
# Practical scenario:
#
#   You suspect a workload in one of several namespaces is consuming
#   excessive resources.
#
#   Run:
#
#     kubectl top pod -A
#
# IMPORTANT:
#
#   -A ignores the namespace in your current context.
#   It also takes precedence over a namespace specified using -n.
#
#   For example:
#
#     kubectl top pod -A -n production
#
#   This still requests metrics across all namespaces, not only production.
#
# =============================================================================
# 6. DISPLAY RESOURCE USAGE OF INDIVIDUAL CONTAINERS
# =============================================================================
#
# OPTION:
#
#   --containers
#
# Explanation:
#
#   Displays resource usage for individual containers inside each Pod.
#
#   Without --containers:
#
#     kubectl top pod
#
#   The output shows aggregated resource usage for each Pod.
#
#   With --containers:
#
#     kubectl top pod --containers
#
#   The output includes individual container usage.
#
# Example output:
#
#   NAME             CPU(cores)   MEMORY(bytes)
#   backend-pod      250m         300Mi
#
#   NAME             CPU(cores)   MEMORY(bytes)
#   backend-pod      150m         200Mi
#   backend-pod      100m         100Mi
#
#   The second example represents two containers in the same Pod.
#
# Practical scenario:
#
#   Your Pod contains:
#
#     - application-container
#     - logging-sidecar
#
#   The Pod is consuming too much memory.
#
#   You want to determine whether the application or sidecar is responsible.
#
#   Run:
#
#     kubectl top pod backend-pod --containers
#
#   You can inspect each container's resource consumption separately.
#
# Across all namespaces:
#
#   kubectl top pod -A --containers
#
# IMPORTANT:
#
#   A Pod can contain multiple application containers and sidecars.
#   Container-level metrics help identify which container is consuming
#   the resources.
#
# =============================================================================
# 7. FILTER PODS USING FIELD SELECTORS
# =============================================================================
#
# OPTION:
#
#   --field-selector string
#
# Explanation:
#
#   Filters Pods using Kubernetes object fields rather than labels.
#
# Supported operators:
#
#   =       Equal to
#   ==      Equal to
#   !=      Not equal to
#
# Multiple field conditions can be separated by commas.
#
# Example 1: Display Pods on a specific Node
#
#   kubectl top pod -A --field-selector spec.nodeName=worker-01
#
# Explanation:
#
#   Displays metrics for Pods scheduled on worker-01 across all namespaces.
#
#   spec.nodeName is the field containing the Node name assigned to the Pod.
#
# Practical scenario:
#
#   You ran:
#
#     kubectl top node
#
#   You noticed that worker-01 has unusually high resource consumption.
#
#   Now you want to identify the Pods running on that Node.
#
#   Run:
#
#     kubectl top pod -A --field-selector spec.nodeName=worker-01
#
# Example 2: Exclude Pods on a specific Node
#
#   kubectl top pod -A --field-selector spec.nodeName!=worker-01
#
# Explanation:
#
#   Requests metrics for Pods whose spec.nodeName is not worker-01.
#
# Example 3: Combine field conditions
#
#   kubectl top pod -A \
#     --field-selector spec.nodeName=worker-01,status.phase=Running
#
# Explanation:
#
#   Requests Pods matching both field conditions.
#
# IMPORTANT:
#
#   Kubernetes supports only a limited set of field selectors for each
#   resource type.
#
#   Not every Pod field can be used as a field selector.
#
#   Field selectors and label selectors are different:
#
#     --field-selector
#         Filters using Kubernetes object fields.
#
#     -l / --selector
#         Filters using object labels.
#
# =============================================================================
# 8. FILTER PODS USING LABEL SELECTORS
# =============================================================================
#
# OPTION:
#
#   -l, --selector string
#
# Explanation:
#
#   Filters Pods using labels attached to them.
#
# Supported operators:
#
#   =       Equal to
#   ==      Equal to
#   !=      Not equal to
#   in      Value must belong to a specified set
#   notin   Value must not belong to a specified set
#
# All specified label constraints must match.
#
# Example 1: Select Pods using one label
#
#   kubectl top pod -l name=myLabel
#
# Explanation:
#
#   Displays metrics for Pods with:
#
#     name=myLabel
#
# Example 2: Select application Pods
#
#   kubectl top pod -l app=nginx
#
# Explanation:
#
#   Displays metrics for Pods labeled:
#
#     app=nginx
#
# Example 3: Filter in a specific namespace
#
#   kubectl top pod -n production -l app=backend
#
# Explanation:
#
#   Displays metrics only for backend Pods in the production namespace.
#
# Example 4: Match multiple labels
#
#   kubectl top pod -l app=backend,environment=production
#
# Explanation:
#
#   The Pod must have BOTH labels:
#
#     app=backend
#     environment=production
#
# Example 5: Exclude a label value
#
#   kubectl top pod -l environment!=development
#
# Explanation:
#
#   Selects Pods whose environment label is not development.
#
# Example 6: Match multiple possible values
#
#   kubectl top pod -l 'environment in (production,staging)'
#
# Explanation:
#
#   Selects Pods whose environment label is production or staging.
#
# Example 7: Exclude multiple values
#
#   kubectl top pod -l 'environment notin (development,testing)'
#
# Explanation:
#
#   Selects Pods whose environment label is neither development nor testing.
#
# Practical scenario:
#
#   Your cluster contains many application Pods.
#   You want to inspect only the backend application:
#
#     kubectl top pod -A -l app=backend
#
# To inspect Pod labels:
#
#   kubectl get pods -A --show-labels
#
# =============================================================================
# 9. DISPLAY METRICS WITHOUT HEADERS
# =============================================================================
#
# OPTION:
#
#   --no-headers
#
# Explanation:
#
#   Removes the column headings from the output.
#
# Without this option:
#
#   kubectl top pod
#
# Example output:
#
#   NAME          CPU(cores)   MEMORY(bytes)
#   nginx-pod     25m          64Mi
#   mysql-pod     150m         512Mi
#
# With this option:
#
#   kubectl top pod --no-headers
#
# Example output:
#
#   nginx-pod     25m          64Mi
#   mysql-pod     150m         512Mi
#
# Practical use:
#
#   Useful when processing output with scripts or command-line tools
#   that do not need column headings.
#
# =============================================================================
# 10. DISPLAY SWAP MEMORY METRICS
# =============================================================================
#
# OPTION:
#
#   --show-swap
#
# Explanation:
#
#   Includes Pod resource information related to swap memory, when
#   swap-related metrics are available.
#
# What is swap memory?
#
#   Swap is disk-backed memory that an operating system can use when
#   physical RAM is under memory pressure.
#
#   Swap is generally slower than physical RAM.
#
# Example:
#
#   kubectl top pod --show-swap
#
# Across all namespaces:
#
#   kubectl top pod -A --show-swap
#
# Practical scenario:
#
#   You are investigating memory behavior and want to inspect available
#   swap-related resource metrics for Pods.
#
# IMPORTANT:
#
#   This option does not enable swap.
#   It only requests the display of swap-related metrics when supported
#   and available.
#
# =============================================================================
# 11. SORT PODS BY CPU OR MEMORY USAGE
# =============================================================================
#
# OPTION:
#
#   --sort-by string
#
# Accepted values:
#
#   cpu
#   memory
#
# Explanation:
#
#   Sorts the list of Pods using the specified resource field.
#
# Example 1: Sort by CPU
#
#   kubectl top pod --sort-by=cpu
#
# Explanation:
#
#   Sorts Pods according to CPU usage.
#
# Example 2: Sort by memory
#
#   kubectl top pod --sort-by=memory
#
# Explanation:
#
#   Sorts Pods according to memory usage.
#
# Across all namespaces:
#
#   kubectl top pod -A --sort-by=cpu
#
#   kubectl top pod -A --sort-by=memory
#
# Practical scenario:
#
#   Your application is experiencing slow response times.
#   You suspect one Pod is consuming excessive CPU.
#
#   Run:
#
#     kubectl top pod -A --sort-by=cpu
#
#   This makes it easier to compare CPU consumption across namespaces.
#
# IMPORTANT:
#
#   The accepted values are cpu and memory.
#   Do not use values such as name or namespace.
#
# =============================================================================
# 12. DISPLAY THE SUM OF RESOURCE USAGE
# =============================================================================
#
# OPTION:
#
#   --sum
#
# Explanation:
#
#   Prints the sum of resource usage for the selected Pods.
#
#   Instead of only looking at each Pod separately, this option also
#   displays the combined resource consumption.
#
# Example:
#
#   kubectl top pod --sum
#
# Explanation:
#
#   Displays Pod resource usage and the total for the selected Pods.
#
# Across all namespaces:
#
#   kubectl top pod -A --sum
#
# Filter by label:
#
#   kubectl top pod -l app=backend --sum
#
# Practical scenario:
#
#   Your backend application has several replicas.
#   You want to understand the combined CPU and memory consumption
#   of the selected Pods.
#
#   Run:
#
#     kubectl top pod -l app=backend --sum
#
# IMPORTANT:
#
#   The sum is for the Pods selected by the command.
#   It is not automatically the resource usage of the entire cluster.
#
# =============================================================================
# 13. USE PROTOCOL BUFFERS TO ACCESS THE METRICS API
# =============================================================================
#
# OPTION:
#
#   --use-protocol-buffers
#
# Default:
#
#   true
#
# Explanation:
#
#   Enables Protocol Buffers when accessing the Kubernetes Metrics API.
#
#   Protocol Buffers are a compact data serialization format.
#
# Default behavior:
#
#   kubectl top pod
#
#   Protocol Buffers are enabled by default.
#
# Explicitly enable:
#
#   kubectl top pod --use-protocol-buffers=true
#
# Disable:
#
#   kubectl top pod --use-protocol-buffers=false
#
# Practical scenario:
#
#   If you are troubleshooting compatibility with a Metrics API
#   implementation, you can test the command with Protocol Buffers disabled.
#
# IMPORTANT:
#
#   This option does not install Metrics Server.
#   The Kubernetes Metrics API must already be available.
#
# =============================================================================
# 14. HELP OPTION
# =============================================================================
#
# OPTION:
#
#   -h, --help
#
# Explanation:
#
#   Displays help information for the top pod command.
#
# Example:
#
#   kubectl top pod --help
#
# =============================================================================
# 15. PRACTICAL SCENARIO: FIND THE POD CONSUMING THE MOST CPU
# =============================================================================
#
# Scenario:
#
#   Your application is running slowly.
#   You suspect one of the Pods is consuming excessive CPU.
#
# Step 1: Display CPU usage for all Pods.
#
#   kubectl top pod -A --sort-by=cpu
#
# Step 2: Identify the Pod with high CPU usage.
#
# Step 3: Inspect its containers individually.
#
#   kubectl top pod POD_NAME -n NAMESPACE --containers
#
# Step 4: Inspect the Pod configuration and events.
#
#   kubectl describe pod POD_NAME -n NAMESPACE
#
# Step 5: Inspect the Pod's logs.
#
#   kubectl logs POD_NAME -n NAMESPACE
#
# This helps you identify whether a particular container is responsible
# for the high CPU usage.
#
# =============================================================================
# 16. PRACTICAL SCENARIO: FIND THE POD CONSUMING THE MOST MEMORY
# =============================================================================
#
# Scenario:
#
#   Your application Pods are consuming a large amount of memory.
#
# Step 1: Sort all Pods by memory usage.
#
#   kubectl top pod -A --sort-by=memory
#
# Step 2: Inspect the selected Pod.
#
#   kubectl top pod POD_NAME -n NAMESPACE --containers
#
# Step 3: Check its configured memory requests and limits.
#
#   kubectl describe pod POD_NAME -n NAMESPACE
#
# Step 4: Inspect the owning Deployment.
#
#   kubectl describe deployment DEPLOYMENT_NAME -n NAMESPACE
#
# IMPORTANT:
#
#   High memory usage does not automatically mean a Pod is about to be
#   terminated.
#
#   Compare observed usage with configured memory limits and investigate
#   events such as OOMKilled.
#
# =============================================================================
# 17. PRACTICAL SCENARIO: FIND PODS ON A SPECIFIC NODE
# =============================================================================
#
# Scenario:
#
#   You ran:
#
#     kubectl top node
#
#   You discovered that worker-01 has high resource consumption.
#
#   Now you want to see which Pods are running on worker-01.
#
# Command:
#
#   kubectl top pod -A --field-selector spec.nodeName=worker-01
#
# Explanation:
#
#   -A
#       Includes all namespaces.
#
#   --field-selector
#       Filters Pods using a Kubernetes object field.
#
#   spec.nodeName=worker-01
#       Selects Pods assigned to worker-01.
#
# To inspect individual containers:
#
#   kubectl top pod -A \
#     --field-selector spec.nodeName=worker-01 \
#     --containers
#
# =============================================================================
# 18. PRACTICAL SCENARIO: CHECK TOTAL BACKEND RESOURCE CONSUMPTION
# =============================================================================
#
# Scenario:
#
#   Your backend application has multiple replicas.
#   You want to inspect their resource usage and combined consumption.
#
# Command:
#
#   kubectl top pod -n production -l app=backend --sum
#
# Explanation:
#
#   -n production
#       Selects the production namespace.
#
#   -l app=backend
#       Selects Pods with the app=backend label.
#
#   --sum
#       Prints the combined resource usage of the selected Pods.
#
# To inspect each container:
#
#   kubectl top pod -n production -l app=backend --containers
#
# =============================================================================
# 19. TROUBLESHOOTING: METRICS NOT AVAILABLE
# =============================================================================
#
# Possible error:
#
#   error: Metrics API not available
#
# Possible reason:
#
#   Metrics Server may not be installed, may not be running, or may not
#   be successfully providing metrics.
#
# Check Metrics Server:
#
#   kubectl get deployment metrics-server -n kube-system
#
# Check Metrics API registration:
#
#   kubectl get apiservices | grep metrics
#
# Check the Metrics Server Pods:
#
#   kubectl get pods -n kube-system -l k8s-app=metrics-server
#
# Inspect Metrics Server logs:
#
#   kubectl logs -n kube-system deployment/metrics-server
#
# IMPORTANT:
#
#   The exact installation and configuration requirements depend on
#   your Kubernetes environment.
#
# =============================================================================
# 20. IMPORTANT DIFFERENCE: TOP POD VS TOP NODE
# =============================================================================
#
# NODE METRICS:
#
#   kubectl top node
#
#   Displays CPU and memory usage at the Node level.
#
# POD METRICS:
#
#   kubectl top pod
#
#   Displays CPU and memory usage at the Pod level.
#
# CONTAINER METRICS:
#
#   kubectl top pod POD_NAME --containers
#
#   Displays usage for individual containers inside a Pod.
#
# Example investigation:
#
#   1. Check which Node has high resource usage:
#
#        kubectl top node
#
#   2. Find Pods running on that Node:
#
#        kubectl top pod -A --field-selector spec.nodeName=worker-01
#
#   3. Find which container is consuming resources:
#
#        kubectl top pod POD_NAME -n NAMESPACE --containers
#
# =============================================================================
# 21. IMPORTANT CONCEPTS TO REMEMBER
# =============================================================================
#
# 1. kubectl top pod displays observed CPU and memory usage.
#
# 2. It requires metrics from the Kubernetes Metrics API.
#
# 3. Metrics may take a few minutes to become available after Pod creation.
#
# 4. Without -A, the command uses the current namespace.
#
# 5. -A displays Pods across all namespaces.
#
# 6. --containers displays individual container usage.
#
# 7. --field-selector filters using Kubernetes object fields.
#
# 8. -l filters using labels.
#
# 9. --sort-by accepts cpu or memory.
#
# 10. --sum displays combined resource usage for the selected Pods.
#
# 11. --show-swap displays available swap-related metrics; it does not
#     enable swap.
#
# 12. --no-headers removes column headings.
#
# 13. --use-protocol-buffers defaults to true.
#
# 14. kubectl top pod is a snapshot of recent metrics, not a continuous
#     monitoring dashboard.
#
# 15. The output does not directly show resource requests or limits.
#     Use kubectl describe pod or inspect the Pod specification for those.
#
# =============================================================================
# 22. QUICK COMMAND REFERENCE
# =============================================================================
#
# Display Pods in the current namespace:
#
#   kubectl top pod
#
# Display Pods in a specific namespace:
#
#   kubectl top pod -n production
#
# Display Pods across all namespaces:
#
#   kubectl top pod -A
#
# Display one Pod:
#
#   kubectl top pod nginx-pod
#
# Display individual container usage:
#
#   kubectl top pod nginx-pod --containers
#
# Display all containers across all namespaces:
#
#   kubectl top pod -A --containers
#
# Filter using a label:
#
#   kubectl top pod -l app=nginx
#
# Filter using a field:
#
#   kubectl top pod -A --field-selector spec.nodeName=worker-01
#
# Hide headers:
#
#   kubectl top pod --no-headers
#
# Include swap-related metrics:
#
#   kubectl top pod --show-swap
#
# Sort by CPU:
#
#   kubectl top pod --sort-by=cpu
#
# Sort by memory:
#
#   kubectl top pod --sort-by=memory
#
# Display combined resource usage:
#
#   kubectl top pod --sum
#
# Disable Protocol Buffers:
#
#   kubectl top pod --use-protocol-buffers=false
#
# Display help:
#
#   kubectl top pod --help
#
# =============================================================================
# END OF KUBECTL TOP POD GUIDE
# =============================================================================
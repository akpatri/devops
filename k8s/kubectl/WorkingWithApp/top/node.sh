#!/bin/bash

# =============================================================================
# KUBECTL TOP NODE
# =============================================================================
#
# PURPOSE:
#   Display CPU and memory usage of Kubernetes Nodes.
#
#   This command helps you understand how much CPU and memory each Node
#   is currently consuming.
#
#   It is useful when:
#     - A Node appears overloaded.
#     - Pods are slow because the Node has high resource usage.
#     - You want to compare resource consumption across Nodes.
#     - You need to identify which Node has the highest CPU or memory usage.
#
# IMPORTANT:
#   kubectl top node requires Kubernetes resource metrics to be available.
#   These metrics are commonly provided by Metrics Server.
#
#   If metrics are unavailable, you may see an error such as:
#     error: Metrics API not available
#
#   Check whether Metrics Server is running:
#     kubectl get deployment metrics-server -n kube-system
#
# =============================================================================
# 1. BASIC SYNTAX
# =============================================================================
#
# Syntax:
#
#   kubectl top node [NAME | -l LABEL]
#
# Explanation:
#
#   kubectl       Kubernetes command-line tool.
#
#   top           Displays resource usage metrics.
#
#   node          Specifies that you want metrics for Kubernetes Nodes.
#
#   NAME          Optional Node name. Displays metrics for one specific Node.
#
#   -l LABEL      Optional label selector. Displays metrics for Nodes matching
#                 the specified labels.
#
# Examples:
#
#   kubectl top node
#
#       Displays CPU and memory usage for all Nodes.
#
#   kubectl top node worker-01
#
#       Displays CPU and memory usage for the Node named worker-01.
#
# =============================================================================
# 2. UNDERSTANDING THE OUTPUT
# =============================================================================
#
# Example:
#
#   NAME        CPU(cores)   CPU(%)   MEMORY(bytes)   MEMORY(%)
#   worker-01   250m         12%      2048Mi          50%
#   worker-02   500m         25%      4096Mi          75%
#
# Column explanations:
#
#   NAME
#       Name of the Kubernetes Node.
#
#   CPU(cores)
#       Amount of CPU currently being consumed by the Node's workloads.
#
#       CPU is commonly displayed in millicores:
#
#         1000m = 1 CPU core
#          500m = 0.5 CPU core
#          250m = 0.25 CPU core
#          100m = 0.1 CPU core
#
#       Example:
#
#         500m means approximately half of one CPU core is being consumed.
#
#   CPU(%)
#       CPU usage expressed as a percentage of the Node's Allocatable CPU
#       by default.
#
#   MEMORY(bytes)
#       Amount of memory currently being consumed.
#
#       Common memory units:
#
#         Ki = Kibibytes
#         Mi = Mebibytes
#         Gi = Gibibytes
#
#       Example:
#
#         2048Mi is approximately 2 GiB.
#
#   MEMORY(%)
#       Memory usage expressed as a percentage of the Node's Allocatable
#       memory by default.
#
# IMPORTANT:
#   CPU and memory percentages are based on Allocatable resources by default,
#   not necessarily the Node's total physical capacity.
#
#   Actual output columns can vary depending on the Kubernetes version
#   and available metrics.
#
# =============================================================================
# 3. DISPLAY METRICS FOR ALL NODES
# =============================================================================
#
# Command:
#
#   kubectl top node
#
# Explanation:
#
#   Displays resource usage for every Node in the cluster.
#
# Practical scenario:
#
#   Your cluster has three worker Nodes. You want to find out which Node
#   is consuming the most CPU or memory.
#
#   Run:
#
#     kubectl top node
#
#   Compare the CPU and memory columns to identify heavily used Nodes.
#
# =============================================================================
# 4. DISPLAY METRICS FOR ONE NODE
# =============================================================================
#
# Command:
#
#   kubectl top node worker-01
#
# Explanation:
#
#   Displays resource usage only for the Node named worker-01.
#
# Practical scenario:
#
#   Your monitoring system reports high memory usage on worker-01.
#   You can inspect that Node directly:
#
#     kubectl top node worker-01
#
#   To investigate further, inspect the Pods running on that Node:
#
#     kubectl get pods -A -o wide --field-selector spec.nodeName=worker-01
#
#   Then inspect individual Pod resource usage:
#
#     kubectl top pod -A --containers
#
# =============================================================================
# 5. FILTER NODES USING LABEL SELECTORS
# =============================================================================
#
# OPTION:
#
#   -l, --selector string
#
# Explanation:
#
#   Filters Nodes using labels.
#
#   Only Nodes satisfying all specified label constraints are displayed.
#
# Supported selector operators:
#
#   =       Equal to
#   ==      Equal to
#   !=      Not equal to
#   in      Value must belong to a specified set
#   notin   Value must not belong to a specified set
#
# Example 1: Filter by one label
#
#   kubectl top node -l environment=production
#
# Explanation:
#
#   Displays resource usage only for Nodes with:
#
#     environment=production
#
# Example 2: Filter by multiple labels
#
#   kubectl top node -l environment=production,region=asia
#
# Explanation:
#
#   Displays Nodes that have BOTH labels:
#
#     environment=production
#     region=asia
#
#   Both conditions must match.
#
# Example 3: Exclude Nodes with a label value
#
#   kubectl top node -l environment!=development
#
# Explanation:
#
#   Selects Nodes whose environment label is not development.
#
# Example 4: Match one of several values
#
#   kubectl top node -l 'environment in (production,staging)'
#
# Explanation:
#
#   Selects Nodes whose environment label is either production or staging.
#
# Example 5: Exclude several values
#
#   kubectl top node -l 'environment notin (development,testing)'
#
# Explanation:
#
#   Selects Nodes whose environment label is neither development nor testing.
#
# Practical scenario:
#
#   Your cluster has production and development worker Nodes.
#   You want to inspect only production Node usage:
#
#     kubectl top node -l environment=production
#
# To see labels assigned to Nodes:
#
#   kubectl get nodes --show-labels
#
# =============================================================================
# 6. HIDE OUTPUT HEADERS
# =============================================================================
#
# OPTION:
#
#   --no-headers
#
# Explanation:
#
#   Prints the output without column headings.
#
# Without this option:
#
#   NAME        CPU(cores)   CPU(%)   MEMORY(bytes)   MEMORY(%)
#   worker-01   250m         12%      2048Mi          50%
#
# With this option:
#
#   kubectl top node --no-headers
#
# Example output:
#
#   worker-01   250m         12%      2048Mi          50%
#
# Practical use:
#
#   Useful when processing command output with scripts or other command-line
#   utilities that do not need the header row.
#
# Example:
#
#   kubectl top node --no-headers
#
# =============================================================================
# 7. DISPLAY CAPACITY INSTEAD OF ALLOCATABLE RESOURCES
# =============================================================================
#
# OPTION:
#
#   --show-capacity
#
# Explanation:
#
#   By default, kubectl top node displays resource percentages based on
#   the Node's Allocatable resources.
#
#   When --show-capacity is specified, resource percentages are based on
#   the Node's Capacity instead.
#
# Understand the difference:
#
#   Capacity:
#       Total amount of a resource available on the Node as reported
#       by Kubernetes.
#
#   Allocatable:
#       Amount of a resource Kubernetes makes available for Pods after
#       accounting for resources reserved for system and Kubernetes
#       components.
#
# Example:
#
#   kubectl top node --show-capacity
#
# Explanation:
#
#   Displays CPU and memory usage percentages relative to Node Capacity.
#
# Example scenario:
#
#   Suppose a Node has:
#
#     CPU Capacity:       8 cores
#     CPU Allocatable:   7 cores
#     Current CPU Usage: 1.4 cores
#
#   Default percentage:
#
#     1.4 / 7 * 100 = 20%
#
#   With --show-capacity:
#
#     1.4 / 8 * 100 = 17.5%
#
#   The percentage changes because the reference amount changes.
#
# Command:
#
#   kubectl top node --show-capacity
#
# IMPORTANT:
#
#   This option changes the resource basis used for reporting.
#   It does not increase the Node's resources or change Pod scheduling.
#
# =============================================================================
# 8. DISPLAY SWAP MEMORY METRICS
# =============================================================================
#
# OPTION:
#
#   --show-swap
#
# Explanation:
#
#   Includes Node resource information related to swap memory in the output,
#   when swap metrics are available.
#
# What is swap memory?
#
#   Swap is disk-backed memory that an operating system can use when physical
#   RAM is under memory pressure.
#
#   It is generally much slower than physical RAM.
#
# Example:
#
#   kubectl top node --show-swap
#
# Practical scenario:
#
#   You are investigating memory pressure on a Node and want to inspect
#   the swap-related metrics exposed by the Kubernetes Metrics API.
#
# IMPORTANT:
#
#   Swap information may not be available in every cluster.
#   The option displays available swap-related metrics; it does not enable
#   swap on the Node.
#
# =============================================================================
# 9. SORT NODES BY CPU OR MEMORY USAGE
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
#   Sorts the Node list using the specified resource field.
#
# Example 1: Sort by CPU
#
#   kubectl top node --sort-by=cpu
#
# Explanation:
#
#   Sorts Nodes according to CPU usage.
#
# Example 2: Sort by memory
#
#   kubectl top node --sort-by=memory
#
# Explanation:
#
#   Sorts Nodes according to memory usage.
#
# Practical scenario:
#
#   Your cluster contains many Nodes. You want to quickly compare their
#   memory consumption.
#
#   Run:
#
#     kubectl top node --sort-by=memory
#
#   This helps you identify Nodes with high memory consumption.
#
# IMPORTANT:
#
#   The accepted sort fields are cpu and memory.
#   Do not use values such as name or namespace for this option.
#
# =============================================================================
# 10. USE PROTOCOL BUFFERS TO ACCESS THE METRICS API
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
#   Enables the use of Protocol Buffers when accessing the Kubernetes
#   Metrics API.
#
#   Protocol Buffers are a compact data serialization format.
#
#   This option controls how kubectl communicates with the Metrics API.
#
# Default behavior:
#
#   kubectl top node
#
#   Protocol Buffers are enabled by default.
#
# Explicitly enable:
#
#   kubectl top node --use-protocol-buffers=true
#
# Disable:
#
#   kubectl top node --use-protocol-buffers=false
#
# Practical scenario:
#
#   If you are troubleshooting compatibility with a Metrics API implementation,
#   you may test the command with Protocol Buffers disabled.
#
# IMPORTANT:
#
#   This option does not install Metrics Server or create metrics.
#   The Metrics API must already be available.
#
# =============================================================================
# 11. DISPLAY METRICS WITHOUT HEADERS AND SORT BY CPU
# =============================================================================
#
# Command:
#
#   kubectl top node --sort-by=cpu --no-headers
#
# Explanation:
#
#   Displays Node metrics sorted by CPU without printing column headings.
#
# =============================================================================
# 12. DISPLAY MEMORY USAGE USING NODE LABELS
# =============================================================================
#
# Command:
#
#   kubectl top node -l environment=production --sort-by=memory
#
# Explanation:
#
#   1. Selects Nodes labeled environment=production.
#   2. Displays their CPU and memory usage.
#   3. Sorts the results by memory usage.
#
# Practical scenario:
#
#   You want to investigate memory consumption only among production Nodes.
#
# =============================================================================
# 13. DISPLAY CAPACITY-BASED METRICS FOR A SPECIFIC GROUP
# =============================================================================
#
# Command:
#
#   kubectl top node -l node-role.kubernetes.io/worker --show-capacity
#
# Explanation:
#
#   Selects Nodes that have the specified worker-role label and displays
#   their resource percentages relative to Capacity.
#
# IMPORTANT:
#
#   Node labels vary between clusters.
#   Check actual labels before using a selector:
#
#     kubectl get nodes --show-labels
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
#   Displays help information for the node subcommand.
#
# Example:
#
#   kubectl top node --help
#
# =============================================================================
# 15. PRACTICAL TROUBLESHOOTING WORKFLOW
# =============================================================================
#
# Scenario:
#
#   An application is running slowly. You suspect one of the Kubernetes
#   worker Nodes is consuming too much CPU or memory.
#
# Step 1: Check all Node resource usage.
#
#   kubectl top node
#
# Step 2: Sort by CPU.
#
#   kubectl top node --sort-by=cpu
#
# Step 3: Sort by memory.
#
#   kubectl top node --sort-by=memory
#
# Step 4: Inspect the Node with high resource usage.
#
#   kubectl describe node worker-01
#
# Step 5: Find Pods running on that Node.
#
#   kubectl get pods -A -o wide --field-selector spec.nodeName=worker-01
#
# Step 6: Check Pod resource usage across namespaces.
#
#   kubectl top pod -A
#
# Step 7: Display usage for individual containers.
#
#   kubectl top pod -A --containers
#
# Step 8: Inspect a specific Pod.
#
#   kubectl describe pod POD_NAME -n NAMESPACE
#
# This workflow helps you investigate whether high Node resource usage
# is associated with particular Pods or containers.
#
# =============================================================================
# 16. IMPORTANT DIFFERENCE: NODE METRICS VS POD METRICS
# =============================================================================
#
# Node metrics:
#
#   kubectl top node
#
#   Displays CPU and memory consumption at the Node level.
#
# Pod metrics:
#
#   kubectl top pod
#
#   Displays CPU and memory consumption at the Pod level.
#
# All namespaces:
#
#   kubectl top pod -A
#
# Individual containers:
#
#   kubectl top pod POD_NAME --containers
#
# Remember:
#
#   Node metrics help you understand resource consumption across a Node.
#
#   Pod metrics help you identify which Pods are consuming resources.
#
# =============================================================================
# 17. IMPORTANT CONCEPTS TO REMEMBER
# =============================================================================
#
# 1. kubectl top node displays resource usage, not resource requests.
#
# 2. Metrics are based on data exposed through the Kubernetes Metrics API.
#
# 3. Metrics Server is a common provider of these metrics.
#
# 4. Allocatable is the default basis for resource percentages.
#
# 5. --show-capacity changes the percentage basis from Allocatable to Capacity.
#
# 6. --show-swap displays available swap-related metrics; it does not enable
#    swap on the Node.
#
# 7. --sort-by accepts cpu or memory.
#
# 8. -l filters Nodes using labels.
#
# 9. --no-headers removes column headings.
#
# 10. --use-protocol-buffers defaults to true.
#
# 11. kubectl top node is a snapshot of recent metrics, not a continuous
#     monitoring dashboard.
#
# 12. High Node usage does not automatically mean a specific Pod is responsible.
#     Use kubectl top pod to investigate further.
#
# =============================================================================
# 18. QUICK COMMAND REFERENCE
# =============================================================================
#
# Display metrics for all Nodes:
#
#   kubectl top node
#
# Display metrics for one Node:
#
#   kubectl top node worker-01
#
# Filter Nodes by label:
#
#   kubectl top node -l environment=production
#
# Hide headers:
#
#   kubectl top node --no-headers
#
# Use Capacity instead of Allocatable for percentages:
#
#   kubectl top node --show-capacity
#
# Include swap-related metrics:
#
#   kubectl top node --show-swap
#
# Sort by CPU:
#
#   kubectl top node --sort-by=cpu
#
# Sort by memory:
#
#   kubectl top node --sort-by=memory
#
# Disable Protocol Buffers:
#
#   kubectl top node --use-protocol-buffers=false
#
# Show help:
#
#   kubectl top node --help
#
# =============================================================================
# END OF KUBECTL TOP NODE GUIDE
# =============================================================================
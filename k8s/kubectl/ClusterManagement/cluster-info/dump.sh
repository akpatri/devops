#!/bin/bash

# ============================================================
# KUBECTL CLUSTER-INFO DUMP
# ============================================================
#
# PURPOSE:
# Collects Kubernetes cluster information for debugging
# and troubleshooting.
#
# It can collect:
#   - Kubernetes resource information.
#   - Cluster state.
#   - Information from selected namespaces.
#   - Information from kube-system.
#   - Logs from pods in the cluster.
#
# By default:
#   - Dumps information from the current namespace.
#   - Also dumps information from kube-system.
#   - Prints the collected information to stdout.
#
# You can save the collected information into files by
# specifying --output-directory.
#
# IMPORTANT:
# Cluster dumps may contain sensitive information, such as
# resource configurations, internal addresses, and application
# logs. Protect the dump files before sharing them.
#
# ============================================================
# 1. BASIC SYNTAX
# ============================================================
#
# kubectl cluster-info dump [flags]
#
# Unlike commands such as get or describe, this command
# collects a broader set of information for diagnosis.
#
# ============================================================
# 2. DUMP CURRENT CLUSTER STATE TO THE TERMINAL
# ============================================================
#
# Example:
#
kubectl cluster-info dump
#
# This collects information from:
#   - Your current namespace.
#   - The kube-system namespace.
#
# The collected information is printed to stdout
# (normally your terminal).
#
# Useful for quickly checking cluster information.
#
# ============================================================
# 3. --output-directory
# ============================================================
#
# Specifies the directory where dump files should be saved.
#
# Syntax:
#   --output-directory=DIRECTORY
#
# If a directory is specified:
#   - Kubernetes creates a directory hierarchy.
#   - Collected resource information is saved into files.
#   - Pod logs are organized into directories based on
#     namespace and pod name.
#
# Example:
#
kubectl cluster-info dump \
  --output-directory=/tmp/cluster-state
#
# After running, inspect the generated files:
#
ls -R /tmp/cluster-state
#
# You can also use a relative directory:
#
kubectl cluster-info dump \
  --output-directory=./cluster-debug
#
# Special behavior:
#
# If --output-directory is empty or '-',
# output is written to stdout.
#
# ============================================================
# 4. -A, --all-namespaces
# ============================================================
#
# Dumps information from every namespace in the cluster.
#
# Example:
#
kubectl cluster-info dump --all-namespaces
#
# Useful when:
#   - You do not know which namespace has the problem.
#   - Multiple applications are affected.
#   - You are investigating a cluster-wide issue.
#
# IMPORTANT:
# If --all-namespaces is true, --namespaces is ignored.
#
# Example:
#
kubectl cluster-info dump \
  --all-namespaces \
  --output-directory=./all-cluster-data
#
# This collects information across all namespaces
# and saves it in the specified directory.
#
# ============================================================
# 5. --namespaces
# ============================================================
#
# Specifies a comma-separated list of namespaces to dump.
#
# Syntax:
#   --namespaces=namespace1,namespace2
#
# Example:
#
kubectl cluster-info dump \
  --namespaces=default,kube-system
#
# This collects information from:
#   - default
#   - kube-system
#
# Example with multiple application namespaces:
#
kubectl cluster-info dump \
  --namespaces=frontend,backend,database
#
# Save selected namespace information to a directory:
#
kubectl cluster-info dump \
  --namespaces=default,kube-system \
  --output-directory=./selected-namespaces
#
# Useful when troubleshooting a specific application
# without collecting information from every namespace.
#
# IMPORTANT:
# If --all-namespaces is enabled, the --namespaces
# selection is ignored.
#
# ============================================================
# 6. -o, --output
# ============================================================
#
# Default: json
#
# Controls the output format of the collected resource data.
#
# Supported formats:
#
# json
#   Displays information as JSON.
#
# yaml
#   Displays information as YAML.
#
# kyaml
#   Displays information in Kubernetes YAML format.
#
# name
#   Displays resource names and types.
#
# go-template
#   Uses a Go template string to format output.
#
# go-template-file
#   Uses a Go template stored in a file.
#
# template
#   Uses a template to format output.
#
# templatefile
#   Uses a template file.
#
# jsonpath
#   Extracts selected fields using JSONPath.
#
# jsonpath-as-json
#   Displays JSONPath results as JSON.
#
# jsonpath-file
#   Reads JSONPath instructions from a file.
#
# Examples:
#
# Dump in JSON format:
#
kubectl cluster-info dump -o json
#
# Dump in YAML format:
#
kubectl cluster-info dump -o yaml
#
# Save YAML output to a directory:
#
kubectl cluster-info dump \
  -o yaml \
  --output-directory=./cluster-yaml
#
# NOTE:
# The output format controls how resource information
# is represented. Pod logs are collected separately.
#
# ============================================================
# 7. --pod-running-timeout
# ============================================================
#
# Default: 20s
#
# Specifies how long kubectl waits for at least one pod
# to be running.
#
# Accepted duration examples:
#   5s   = 5 seconds
#   20s  = 20 seconds
#   2m   = 2 minutes
#   3h   = 3 hours
#
# The duration must be greater than zero.
#
# Example:
#
kubectl cluster-info dump \
  --pod-running-timeout=60s
#
# This allows kubectl to wait up to 60 seconds for
# at least one pod to be running.
#
# Another example:
#
kubectl cluster-info dump \
  --pod-running-timeout=2m
#
# Useful when pods take longer than usual to start.
#
# IMPORTANT:
# This is a waiting timeout, not a command execution
# timeout for the entire cluster dump.
#
# ============================================================
# 8. --show-managed-fields
# ============================================================
#
# If true, includes managedFields when printing objects
# in JSON or YAML format.
#
# managedFields contains information about field ownership,
# including which manager manages particular fields.
#
# Example:
#
kubectl cluster-info dump \
  -o yaml \
  --show-managed-fields=true
#
# Useful when investigating resource ownership
# and field-management issues.
#
# ============================================================
# 9. --template
# ============================================================
#
# Accepts a template string or a path to a template file.
#
# Used with:
#   -o=go-template
#   -o=go-template-file
#
# Example:
#
kubectl cluster-info dump \
  -o=go-template \
  --template='{{.metadata.name}}{{"\n"}}'
#
# This is a Go template example that prints a resource name
# when applied to an object containing metadata.name.
#
# Example using a template file:
#
kubectl cluster-info dump \
  -o=go-template-file \
  --template=./cluster-template.txt
#
# Useful when you want to customize displayed information.
#
# ============================================================
# 10. --allow-missing-template-keys
# ============================================================
#
# Default: true
#
# If true, ignores errors when a field or map key is missing
# from a template.
#
# Applies only to:
#   - Go template output.
#   - JSONPath output.
#
# Example:
#
kubectl cluster-info dump \
  -o=go-template \
  --allow-missing-template-keys=true \
  --template='{{.metadata.name}}'
#
# Set it to false if missing fields should produce an error:
#
kubectl cluster-info dump \
  -o=go-template \
  --allow-missing-template-keys=false \
  --template='{{.metadata.name}}'
#
# ============================================================
# 11. -h, --help
# ============================================================
#
# Displays help information for the dump command.
#
kubectl cluster-info dump --help
#
# ============================================================
# 12. PRACTICAL EXAMPLES
# ============================================================
#
# Example 1:
# Dump current namespace and kube-system to stdout.
#
kubectl cluster-info dump
#
# Example 2:
# Dump current cluster information into a directory.
#
kubectl cluster-info dump \
  --output-directory=/tmp/cluster-state
#
# Example 3:
# Dump all namespaces to stdout.
#
kubectl cluster-info dump --all-namespaces
#
# Example 4:
# Dump only default and kube-system namespaces.
#
kubectl cluster-info dump \
  --namespaces=default,kube-system
#
# Example 5:
# Dump selected namespaces and save the result.
#
kubectl cluster-info dump \
  --namespaces=default,kube-system \
  --output-directory=/tmp/selected-cluster-state
#
# Example 6:
# Dump all namespaces and save the result.
#
kubectl cluster-info dump \
  --all-namespaces \
  --output-directory=/tmp/full-cluster-state
#
# Example 7:
# Dump all namespaces in YAML format.
#
kubectl cluster-info dump \
  --all-namespaces \
  -o yaml \
  --output-directory=/tmp/cluster-yaml
#
# ============================================================
# 13. PRACTICAL TROUBLESHOOTING SCENARIO
# ============================================================
#
# Scenario:
# Several applications in your Kubernetes cluster are failing.
# You need to collect information for troubleshooting.
#
# Step 1: Check cluster nodes:
#
kubectl get nodes
#
# Step 2: Check pods in all namespaces:
#
kubectl get pods -A
#
# Step 3: Collect information from all namespaces:
#
kubectl cluster-info dump \
  --all-namespaces \
  --output-directory=/tmp/cluster-debug
#
# Step 4: Inspect the generated directory:
#
ls -R /tmp/cluster-debug
#
# Step 5: Search collected files for errors:
#
grep -Rni "error" /tmp/cluster-debug
#
# Step 6: Search for warning messages:
#
grep -Rni "warning" /tmp/cluster-debug
#
# The dump can help provide context about resource states
# and pod logs when investigating cluster problems.
#
# ============================================================
# 14. QUICK REFERENCE
# ============================================================
#
# Dump current namespace and kube-system:
#   kubectl cluster-info dump
#
# Dump all namespaces:
#   kubectl cluster-info dump -A
#
# Dump selected namespaces:
#   kubectl cluster-info dump --namespaces=default,kube-system
#
# Save dump to a directory:
#   kubectl cluster-info dump --output-directory=./cluster-state
#
# Dump all namespaces and save:
#   kubectl cluster-info dump -A \
#     --output-directory=./cluster-state
#
# Use YAML output:
#   kubectl cluster-info dump -o yaml
#
# Change pod-running wait timeout:
#   kubectl cluster-info dump --pod-running-timeout=60s
#
# Display help:
#   kubectl cluster-info dump --help
#
# ============================================================
# 15. IMPORTANT REMINDERS
# ============================================================
#
# 1. By default, the dump includes the current namespace
#    and kube-system.
#
# 2. Use --namespaces to select specific namespaces.
#
# 3. Use -A / --all-namespaces to collect from every namespace.
#
# 4. When -A is enabled, --namespaces is ignored.
#
# 5. Without --output-directory, information goes to stdout.
#
# 6. Pod logs are organized by namespace and pod name
#    when output is saved into directories.
#
# 7. A full cluster dump can be large and may contain
#    sensitive application information.
#
# 8. Store dump files securely and review them before
#    sharing with anyone.
#
# ============================================================
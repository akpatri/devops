#!/bin/bash

###############################################################################
# KUBECTL TAINT
#
# PURPOSE:
# Add, update, or remove taints on Kubernetes Nodes.
#
# A taint tells Kubernetes:
#   "Do not schedule ordinary Pods on this Node unless they tolerate
#    this taint."
#
# Taints are used to control which Pods can be scheduled on which Nodes.
#
# IMPORTANT:
# - Taints are applied to Nodes, not directly to Pods.
# - Pods use tolerations to allow scheduling onto tainted Nodes.
# - A toleration allows a Pod to tolerate a taint; it does not guarantee
#   that the Pod will be scheduled onto that Node.
###############################################################################


###############################################################################
# 1. BASIC SYNTAX
###############################################################################

# General syntax:
#
# kubectl taint nodes NODE_NAME KEY=VALUE:EFFECT
#
# You can add, update, or remove multiple taints in one command.
#
# Example:
kubectl taint nodes worker-1 dedicated=payments:NoSchedule

# Breakdown:
#
# worker-1       = Node name
# dedicated      = Taint key
# payments       = Taint value
# NoSchedule     = Taint effect
#
# General taint format:
#
# KEY=VALUE:EFFECT
#
# The value is optional.
#
# Example without a value:
kubectl taint nodes worker-1 dedicated:NoSchedule


###############################################################################
# 2. UNDERSTANDING TAINTS
###############################################################################

# Imagine your Kubernetes cluster has these Nodes:
#
#   worker-1
#   worker-2
#   worker-3
#
# You want worker-1 to run only payment-related workloads.
#
# Add a taint:
kubectl taint nodes worker-1 dedicated=payments:NoSchedule

# Kubernetes now prevents ordinary Pods from being scheduled on worker-1
# unless they have a matching toleration.
#
# A Pod with the matching toleration can be considered for scheduling
# on worker-1.
#
# IMPORTANT:
# A taint does not automatically attract matching Pods.
# It only affects whether Pods can tolerate scheduling restrictions.


###############################################################################
# 3. UNDERSTANDING THE THREE TAINT EFFECTS
###############################################################################

# Kubernetes supports three taint effects:
#
# 1. NoSchedule
# 2. PreferNoSchedule
# 3. NoExecute


# ---------------------------------------------------------------------------
# A. NoSchedule
# ---------------------------------------------------------------------------

# Prevents new Pods that do not tolerate the taint from being scheduled
# onto the Node.
#
# Existing Pods are not automatically removed just because this taint
# is added.
#
# Example:
kubectl taint nodes worker-1 dedicated=payments:NoSchedule

# Meaning:
# Pods without a matching toleration cannot be newly scheduled
# onto worker-1.


# ---------------------------------------------------------------------------
# B. PreferNoSchedule
# ---------------------------------------------------------------------------

# Kubernetes tries to avoid scheduling Pods that do not tolerate
# this taint onto the Node.
#
# It is a preference, not a strict scheduling prohibition.
#
# Example:
kubectl taint nodes worker-2 dedicated=payments:PreferNoSchedule

# Meaning:
# Kubernetes prefers not to place ordinary Pods on worker-2,
# but may still schedule them there if necessary.


# ---------------------------------------------------------------------------
# C. NoExecute
# ---------------------------------------------------------------------------

# Prevents new Pods without a matching toleration from being scheduled
# onto the Node.
#
# It can also evict existing Pods that do not tolerate the taint.
#
# Example:
kubectl taint nodes worker-3 maintenance=true:NoExecute

# Meaning:
# Pods without a matching toleration cannot remain on this Node.
#
# IMPORTANT:
# NoExecute can disrupt running workloads.
# Use it carefully, especially on production Nodes.


###############################################################################
# 4. ADD A TAINT TO A NODE
###############################################################################

# Add a taint with key dedicated, value special-user,
# and effect NoSchedule.
kubectl taint nodes foo dedicated=special-user:NoSchedule

# Add a taint with key environment, value production,
# and effect NoSchedule.
kubectl taint nodes worker-1 environment=production:NoSchedule

# Add a taint with key gpu, value enabled,
# and effect NoSchedule.
kubectl taint nodes gpu-worker gpu=enabled:NoSchedule

# Add a taint without specifying a value.
kubectl taint nodes worker-1 maintenance:NoSchedule

# IMPORTANT:
# The value is optional.
# The key and effect are required.


###############################################################################
# 5. UPDATE AN EXISTING TAINT
###############################################################################

# A taint is identified by its key and effect.
#
# If a taint with the same key and effect already exists,
# its value can be replaced.
#
# Example:
#
# Existing taint:
# dedicated=payments:NoSchedule
#
# Update its value to analytics.
kubectl taint nodes worker-1 dedicated=analytics:NoSchedule --overwrite

# Another example:
kubectl taint nodes worker-1 environment=staging:NoSchedule --overwrite

# IMPORTANT:
# --overwrite allows an existing taint to be updated.
# Without it, an update that overwrites an existing taint is rejected.
#
# Use --overwrite when you intentionally want to replace an existing value.


###############################################################################
# 6. REMOVE A TAINT USING KEY AND EFFECT
###############################################################################

# To remove a taint, add a minus (-) after the effect.
#
# Format:
#
# KEY:EFFECT-
#
# Example:
# Remove the dedicated taint with effect NoSchedule.
kubectl taint nodes worker-1 dedicated:NoSchedule-

# Remove a maintenance taint with effect NoExecute.
kubectl taint nodes worker-2 maintenance:NoExecute-

# IMPORTANT:
# The value is not required when removing a taint by key and effect.


###############################################################################
# 7. REMOVE ALL TAINTS WITH A PARTICULAR KEY
###############################################################################

# Add a minus (-) directly after the key.
#
# Format:
#
# KEY-
#
# Example:
# Remove all taints with key dedicated from worker-1.
kubectl taint nodes worker-1 dedicated-

# Remove all taints with key maintenance.
kubectl taint nodes worker-1 maintenance-

# IMPORTANT:
# This removes all taints with that key, regardless of their values
# or effects.
#
# Be careful if the same key is used with multiple effects.


###############################################################################
# 8. APPLY TAINTS TO MULTIPLE NODES
###############################################################################

# You can specify multiple Node names.
#
# Example: Apply the same taint to three Nodes.
kubectl taint nodes worker-1 worker-2 worker-3 \
  dedicated=payments:NoSchedule

# Apply a maintenance taint to multiple Nodes.
kubectl taint nodes worker-1 worker-2 \
  maintenance=true:NoExecute

# You can also specify multiple taints in one command.
kubectl taint nodes worker-1 \
  dedicated=payments:NoSchedule \
  environment=production:PreferNoSchedule

# IMPORTANT:
# Each taint argument must use the correct KEY=VALUE:EFFECT format.


###############################################################################
# 9. --all
###############################################################################

# Selects all Nodes in the cluster.
#
# Example: Apply a taint to every Node.
kubectl taint nodes --all maintenance=true:PreferNoSchedule

# Example: Apply a NoSchedule taint to all Nodes.
kubectl taint nodes --all maintenance=true:NoSchedule

# CAUTION:
# This can affect scheduling across the entire cluster.
# New Pods without matching tolerations may not be scheduled.
#
# Before using --all, inspect your Nodes.
kubectl get nodes

# IMPORTANT:
# --all selects every Node in the cluster.
# It is not limited to the current namespace.


###############################################################################
# 10. -l, --selector
###############################################################################

# Selects Nodes using labels.
#
# Supported operators:
#   =       Equal to
#   ==      Equal to
#   !=      Not equal to
#   in      Value is in a set
#   notin   Value is not in a set
#
# Multiple label conditions are combined using AND logic.


# Example: Taint Nodes labeled node-type=gpu.
kubectl taint nodes -l node-type=gpu \
  gpu=enabled:NoSchedule

# Example: Taint production Nodes.
kubectl taint nodes -l environment=production \
  maintenance=true:PreferNoSchedule

# Example: Select GPU Nodes in the production environment.
kubectl taint nodes \
  -l 'node-type=gpu,environment=production' \
  gpu=enabled:NoSchedule

# Example: Select Nodes whose environment is production or staging.
kubectl taint nodes \
  -l 'environment in (production,staging)' \
  maintenance=true:PreferNoSchedule

# Check Node labels.
kubectl get nodes --show-labels

# Check which Nodes match a selector.
kubectl get nodes -l node-type=gpu

# IMPORTANT:
# A selector can match multiple Nodes.
# Check the matching Nodes before applying a taint.


###############################################################################
# 11. TAINT KEY AND VALUE RULES
###############################################################################

# A taint consists of:
#
#   KEY
#   VALUE
#   EFFECT
#
# Example:
#
#   dedicated=payments:NoSchedule
#
# Key:
#   dedicated
#
# Value:
#   payments
#
# Effect:
#   NoSchedule


# ---------------------------------------------------------------------------
# KEY RULES
# ---------------------------------------------------------------------------

# The key:
# - Must begin with a letter or number.
# - Can contain letters.
# - Can contain numbers.
# - Can contain hyphens (-).
# - Can contain dots (.).
# - Can contain underscores (_).
# - Can be up to 253 characters.
#
# A key can optionally include a DNS subdomain prefix followed by /.
#
# Example:
kubectl taint nodes worker-1 \
  example.com/dedicated=payments:NoSchedule

# Another example:
kubectl taint nodes worker-1 \
  company.example.com/team=finance:NoSchedule

# The prefix identifies a domain-controlled key namespace.
# Use a domain you control when creating your own organization-specific keys.


# ---------------------------------------------------------------------------
# VALUE RULES
# ---------------------------------------------------------------------------

# The value is optional.
#
# If provided:
# - Must begin with a letter or number.
# - Can contain letters.
# - Can contain numbers.
# - Can contain hyphens (-).
# - Can contain dots (.).
# - Can contain underscores (_).
# - Can be up to 63 characters.
#
# Examples:
kubectl taint nodes worker-1 dedicated=payments:NoSchedule
kubectl taint nodes worker-1 environment=production:NoSchedule
kubectl taint nodes worker-1 gpu=enabled:NoSchedule

# Example without a value:
kubectl taint nodes worker-1 dedicated:NoSchedule


# ---------------------------------------------------------------------------
# EFFECT RULES
# ---------------------------------------------------------------------------

# The effect must be one of:
#
#   NoSchedule
#   PreferNoSchedule
#   NoExecute
#
# Examples:
kubectl taint nodes worker-1 dedicated=payments:NoSchedule

kubectl taint nodes worker-2 dedicated=payments:PreferNoSchedule

kubectl taint nodes worker-3 dedicated=payments:NoExecute


###############################################################################
# 12. --overwrite
###############################################################################

# Allows existing taints to be overwritten.
#
# Example:
kubectl taint nodes worker-1 \
  dedicated=analytics:NoSchedule \
  --overwrite

# Without --overwrite, kubectl rejects an update that overwrites
# an existing taint.
#
# Use this option when you intentionally need to change the value
# of a taint with the same key and effect.


###############################################################################
# 13. --dry-run
###############################################################################

# Default: none
#
# Controls whether the operation is actually persisted.
#
# Available values:
#
#   none    = Perform the real operation.
#   client  = Print the object that would be sent, without sending it.
#   server  = Submit the request for server-side processing without
#             persisting the resource.


# Client-side dry run.
kubectl taint nodes worker-1 \
  dedicated=payments:NoSchedule \
  --dry-run=client \
  -o yaml

# Server-side dry run.
kubectl taint nodes worker-1 \
  dedicated=payments:NoSchedule \
  --dry-run=server \
  -o yaml

# Real operation.
kubectl taint nodes worker-1 \
  dedicated=payments:NoSchedule

# IMPORTANT:
# Dry-run does not permanently change the Node's taints.
# Use it to preview or validate the operation first.


###############################################################################
# 14. -o, --output
###############################################################################

# Controls the output format.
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


# Display the updated Node as YAML.
kubectl taint nodes worker-1 \
  dedicated=payments:NoSchedule \
  -o yaml

# Display the updated Node as JSON.
kubectl taint nodes worker-1 \
  dedicated=payments:NoSchedule \
  -o json

# Display the Node name.
kubectl taint nodes worker-1 \
  dedicated=payments:NoSchedule \
  -o name

# Display Node taints using JSONPath.
kubectl get node worker-1 \
  -o jsonpath='{.spec.taints}'

# IMPORTANT:
# Output format controls how the result is displayed.
# It does not change the taint behavior.


###############################################################################
# 15. --field-manager
###############################################################################

# Default: kubectl-taint
#
# Specifies the manager name used to track field ownership.
#
# Kubernetes uses managed fields to record which manager manages
# particular fields of an object.
#
# Example:
kubectl taint nodes worker-1 \
  dedicated=payments:NoSchedule \
  --field-manager=cluster-admin

# Another example:
kubectl taint nodes worker-1 \
  maintenance=true:NoSchedule \
  --field-manager=node-maintenance-tool

# Useful when tracking which client or tool manages object fields.


###############################################################################
# 16. --show-managed-fields
###############################################################################

# Includes managedFields in JSON or YAML output.
#
# managedFields contains field-management information.
#
# Example:
kubectl taint nodes worker-1 \
  dedicated=payments:NoSchedule \
  -o yaml \
  --show-managed-fields

# Useful when troubleshooting field ownership.
# Usually unnecessary for ordinary taint operations.


###############################################################################
# 17. --allow-missing-template-keys
###############################################################################

# Default: true
#
# Controls how template output handles missing fields or map keys.
#
# true:
#   Ignore errors caused by missing template fields or keys.
#
# false:
#   Report errors when required template fields or keys are missing.
#
# Applies only to Go-template and JSONPath output formats.


# Example:
kubectl taint nodes worker-1 \
  dedicated=payments:NoSchedule \
  -o go-template \
  --template='{{.metadata.name}}'

# Example: Do not ignore missing template keys.
kubectl taint nodes worker-1 \
  dedicated=payments:NoSchedule \
  -o go-template \
  --template='{{.metadata.name}}' \
  --allow-missing-template-keys=false


###############################################################################
# 18. --template
###############################################################################

# Specifies a template string or path to a template file.
#
# Used with Go-template output formats.
#
# Example: Display the Node name.
kubectl taint nodes worker-1 \
  dedicated=payments:NoSchedule \
  -o go-template \
  --template='{{.metadata.name}}'

# Example: Display Node taints.
kubectl taint nodes worker-1 \
  dedicated=payments:NoSchedule \
  -o go-template \
  --template='{{.spec.taints}}'

# Example: Display the Node name and taints.
kubectl taint nodes worker-1 \
  dedicated=payments:NoSchedule \
  -o go-template \
  --template='Node: {{.metadata.name}}, Taints: {{.spec.taints}}{{"\n"}}'


###############################################################################
# 19. --validate
###############################################################################

# Default: strict
#
# Controls schema validation of the input.
#
# Supported values:
#
#   strict
#   true
#   warn
#   ignore
#   false
#
# strict / true:
#   Validate input using a schema.
#   Fail the request if invalid.
#
# warn:
#   Warn about unknown or duplicate fields when server-side validation
#   is enabled.
#   Otherwise, behavior falls back to ignore.
#
# ignore / false:
#   Do not perform schema validation.
#   Unknown or duplicate fields may be silently dropped.


# Example: Strict validation (default).
kubectl taint nodes worker-1 \
  dedicated=payments:NoSchedule \
  --validate=strict

# Example: Warn about validation problems.
kubectl taint nodes worker-1 \
  dedicated=payments:NoSchedule \
  --validate=warn

# Example: Ignore schema validation.
kubectl taint nodes worker-1 \
  dedicated=payments:NoSchedule \
  --validate=ignore

# IMPORTANT:
# --validate controls schema validation.
# It does not determine whether a Pod tolerates a taint.


###############################################################################
# 20. -h, --help
###############################################################################

# Displays help for kubectl taint.
kubectl taint --help

# Shows command syntax, options, and examples.


###############################################################################
# 21. UNDERSTANDING TAINTS AND TOLERATIONS
###############################################################################

# Taints are applied to Nodes.
# Tolerations are configured in Pod specifications.
#
# Example:
#
# Node:
#   worker-1
#
# Taint:
#   dedicated=payments:NoSchedule
#
# A normal Pod without a matching toleration cannot be scheduled
# onto worker-1.
#
# A Pod with a matching toleration can be scheduled there,
# provided the other scheduling requirements are satisfied.


# Example Pod YAML with a matching toleration:
#
# apiVersion: v1
# kind: Pod
# metadata:
#   name: payment-pod
# spec:
#   tolerations:
#     - key: "dedicated"
#       operator: "Equal"
#       value: "payments"
#       effect: "NoSchedule"
#   containers:
#     - name: payment-container
#       image: nginx
#
# Save this example as payment-pod.yaml.
#
# Create the Pod:
# kubectl apply -f payment-pod.yaml
#
# IMPORTANT:
# A toleration does not force the Pod onto worker-1.
# It only permits the Pod to tolerate the matching taint.
#
# To target a particular Node, you may also need nodeSelector,
# node affinity, or another scheduling constraint.


###############################################################################
# 22. PRACTICAL SCENARIO: DEDICATED GPU NODES
###############################################################################

# Imagine your cluster has:
#
#   worker-1 = General-purpose Node
#   worker-2 = General-purpose Node
#   gpu-1    = GPU Node
#   gpu-2    = GPU Node
#
# You want GPU workloads to use GPU Nodes.
#
# Step 1: Check the Nodes.
kubectl get nodes

# Step 2: Check labels.
kubectl get nodes --show-labels

# Step 3: Add a GPU label if it does not already exist.
kubectl label nodes gpu-1 node-type=gpu
kubectl label nodes gpu-2 node-type=gpu

# Step 4: Taint GPU Nodes.
kubectl taint nodes -l node-type=gpu \
  gpu=enabled:NoSchedule

# Step 5: Verify the taints.
kubectl describe nodes gpu-1
kubectl describe nodes gpu-2

# Step 6: GPU workloads must have an appropriate toleration.
#
# They may also need nodeSelector or node affinity to target GPU Nodes.
#
# Example Pod scheduling fields:
#
# spec:
#   nodeSelector:
#     node-type: gpu
#   tolerations:
#     - key: "gpu"
#       operator: "Equal"
#       value: "enabled"
#       effect: "NoSchedule"


###############################################################################
# 23. PRACTICAL SCENARIO: NODE MAINTENANCE
###############################################################################

# You want to prevent new ordinary Pods from being scheduled
# onto worker-1 while preparing it for maintenance.
#
# Step 1: Add a NoSchedule taint.
kubectl taint nodes worker-1 \
  maintenance=true:NoSchedule

# Step 2: Verify the taint.
kubectl describe node worker-1

# Step 3: Check existing Pods on the Node.
kubectl get pods -A -o wide

# IMPORTANT:
# NoSchedule prevents new non-tolerating Pods from being scheduled.
# It does not evict existing Pods.
#
# For planned maintenance, consider using cordon and drain too.
#
# Cordon:
# kubectl cordon worker-1
#
# Drain:
# kubectl drain worker-1 --ignore-daemonsets
#
# Cordon and drain are separate operations from tainting.
# Review PodDisruptionBudgets and workload availability before draining.


###############################################################################
# 24. PRACTICAL SCENARIO: REMOVE MAINTENANCE TAINT
###############################################################################

# After maintenance is complete, remove the maintenance taint.
kubectl taint nodes worker-1 maintenance:NoSchedule-

# Check the Node.
kubectl describe node worker-1

# If the Node was also cordoned, make it schedulable again.
kubectl uncordon worker-1

# IMPORTANT:
# Removing a taint does not automatically uncordon a Node.
# Taints and the Node scheduling state are separate settings.


###############################################################################
# 25. PRACTICAL SCENARIO: RESTRICT A NODE USING NOEXECUTE
###############################################################################

# Add a NoExecute taint.
kubectl taint nodes worker-1 \
  maintenance=true:NoExecute

# This has two effects:
# 1. New Pods without a matching toleration cannot be scheduled there.
# 2. Existing Pods without a matching toleration can be evicted.
#
# Check the Node and its Pods.
kubectl describe node worker-1
kubectl get pods -A -o wide

# Remove the taint when appropriate.
kubectl taint nodes worker-1 maintenance:NoExecute-

# CAUTION:
# NoExecute can cause workload disruption.
# Understand the eviction impact before applying it.


###############################################################################
# 26. USEFUL COMMANDS TO CHECK NODE TAINTS
###############################################################################

# List all Nodes.
kubectl get nodes

# Display detailed information about one Node.
kubectl describe node worker-1

# Display all taints on one Node.
kubectl get node worker-1 \
  -o jsonpath='{.spec.taints}'

# Display taints for every Node.
kubectl get nodes \
  -o custom-columns=NAME:.metadata.name,TAINTS:.spec.taints

# Display Node labels.
kubectl get nodes --show-labels

# Display Pods and the Nodes where they are running.
kubectl get pods -A -o wide

# Display all Nodes with scheduling status.
kubectl get nodes


###############################################################################
# 27. IMPORTANT DIFFERENCE: TAINTS VS NODE SELECTORS
###############################################################################

# TAINTS:
# Applied to Nodes.
# Repel Pods that do not have matching tolerations.
#
# TOLERATIONS:
# Configured on Pods.
# Allow Pods to tolerate matching Node taints.
#
# NODE SELECTORS:
# Configured on Pods.
# Restrict Pods to Nodes with matching labels.
#
# Example:
#
# Node label:
#   node-type=gpu
#
# Node taint:
#   gpu=enabled:NoSchedule
#
# Pod nodeSelector:
#   node-type: gpu
#
# Pod toleration:
#   key: gpu
#   operator: Equal
#   value: enabled
#   effect: NoSchedule
#
# Together:
# - nodeSelector targets GPU Nodes.
# - toleration allows the Pod onto tainted GPU Nodes.
#
# Remember:
# A toleration alone does not select a Node.


###############################################################################
# 28. IMPORTANT THINGS TO REMEMBER
###############################################################################

# 1. kubectl taint currently applies taints to Nodes.
#
# 2. Taint format:
#      KEY=VALUE:EFFECT
#
# 3. The value is optional.
#
# 4. Supported effects:
#      NoSchedule
#      PreferNoSchedule
#      NoExecute
#
# 5. NoSchedule:
#      Blocks new Pods without a matching toleration.
#
# 6. PreferNoSchedule:
#      Kubernetes tries to avoid placing non-tolerating Pods there.
#
# 7. NoExecute:
#      Blocks new non-tolerating Pods and can evict existing ones.
#
# 8. Use --overwrite when intentionally changing an existing taint value.
#
# 9. Remove one taint by key and effect:
#      kubectl taint nodes worker-1 dedicated:NoSchedule-
#
# 10. Remove all taints with a key:
#       kubectl taint nodes worker-1 dedicated-
#
# 11. Use --all carefully because it affects every Node.
#
# 12. Use -l to select Nodes by labels.
#
# 13. Tolerations allow Pods to tolerate taints but do not guarantee
#     that Pods will be scheduled onto those Nodes.
#
# 14. Taints do not replace nodeSelector, node affinity, cordon, or drain.
#
# 15. Always verify changes with:
#       kubectl describe node NODE_NAME


###############################################################################
# END OF KUBECTL TAINT GUIDE
###############################################################################
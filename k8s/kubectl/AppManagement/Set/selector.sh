#!/bin/bash

# ============================================================
# KUBECTL SET SELECTOR
# ============================================================
#
# PURPOSE:
#   kubectl set selector changes the selector of a Kubernetes
#   resource.
#
#   A selector determines which Kubernetes objects or Pods
#   a resource matches.
#
# IMPORTANT:
#   According to the command documentation, selectors can
#   currently only be set on Service objects using this command.
#
#   A Service selector determines which Pods receive traffic
#   through that Service.
#
#   The new selector REPLACES the old selector.
#   It does not simply add another condition to the old selector.
#
# ============================================================
# 1. BASIC SYNTAX
# ============================================================
#
# kubectl set selector (-f FILENAME | TYPE NAME) \
#   EXPRESSIONS \
#   [--resource-version=VERSION]
#
# TYPE:
#   Kubernetes resource type.
#   For this command, use service.
#
# NAME:
#   Name of the Service.
#
# EXPRESSIONS:
#   New label selector expressions.
#
# --resource-version:
#   Optionally specifies the resource version that must match
#   the current resource version for the update to succeed.
#
# Example:
#
#   kubectl set selector service/my-service app=frontend
#
# Explanation:
#   service/my-service:
#     Selects the Service named my-service.
#
#   app=frontend:
#     Sets its selector to match Pods with the label:
#
#       app: frontend
#
# ============================================================
# 2. UNDERSTAND LABELS AND SELECTORS
# ============================================================
#
# LABEL:
#   A key-value pair attached to a Kubernetes object.
#
# Example Pod:
#
#   apiVersion: v1
#   kind: Pod
#   metadata:
#     name: frontend-pod
#     labels:
#       app: frontend
#       environment: production
#
# This Pod has two labels:
#
#   app=frontend
#   environment=production
#
# SELECTOR:
#   A rule used to find objects with matching labels.
#
# Example:
#
#   app=frontend
#
# This selector matches Pods that have:
#
#   app: frontend
#
# A Service uses its selector to identify the Pods
# that should receive traffic.
#
# ============================================================
# 3. HOW A SERVICE SELECTOR WORKS
# ============================================================
#
# Imagine you have three Pods:
#
# Pod 1:
#   name: frontend-1
#   labels:
#     app: frontend
#
# Pod 2:
#   name: frontend-2
#   labels:
#     app: frontend
#
# Pod 3:
#   name: backend-1
#   labels:
#     app: backend
#
# You create a Service:
#
#   apiVersion: v1
#   kind: Service
#   metadata:
#     name: frontend-service
#   spec:
#     selector:
#       app: frontend
#
# The Service matches:
#
#   frontend-1
#   frontend-2
#
# It does not match:
#
#   backend-1
#
# WHY?
#
#   The Service selector is:
#
#     app=frontend
#
#   Only Pods with that label are selected.
#
# ============================================================
# 4. SET A SERVICE SELECTOR
# ============================================================
#
# Example:
#
#   kubectl set selector service/frontend-service app=frontend
#
# Explanation:
#
#   service/frontend-service:
#     Selects the Service named frontend-service.
#
#   app=frontend:
#     Replaces the Service selector with app=frontend.
#
# Resulting Service selector:
#
#   selector:
#     app: frontend
#
# Practical scenario:
#   Your Service currently selects Pods labeled app=backend.
#   You want it to select Pods labeled app=frontend instead.
#
#   kubectl set selector service/my-service app=frontend
#
# IMPORTANT:
#   The old selector is overwritten.
#
# ============================================================
# 5. REPLACING AN EXISTING SELECTOR
# ============================================================
#
# Suppose your Service currently has:
#
#   selector:
#     app: frontend
#     environment: staging
#
# You run:
#
#   kubectl set selector service/my-service app=frontend
#
# The new selector becomes:
#
#   selector:
#     app: frontend
#
# The environment=staging condition is removed.
#
# IMPORTANT:
#   This command replaces the selector.
#   It does not preserve old selector conditions automatically.
#
# Before changing a selector, inspect the existing Service:
#
#   kubectl get service my-service -o yaml
#
# ============================================================
# 6. SET MULTIPLE SELECTOR EXPRESSIONS
# ============================================================
#
# You can provide multiple key=value expressions.
#
# Example:
#
#   kubectl set selector service/my-service \
#     app=frontend environment=production
#
# Result:
#
#   selector:
#     app: frontend
#     environment: production
#
# Meaning:
#   The Service selects Pods that have BOTH labels:
#
#     app=frontend
#     environment=production
#
# Example Pod that matches:
#
#   labels:
#     app: frontend
#     environment: production
#
# Example Pod that does not match:
#
#   labels:
#     app: frontend
#     environment: staging
#
# All specified selector conditions must match.
#
# IMPORTANT:
#   The expressions supplied here define the new selector.
#   They replace the previous selector completely.
#
# ============================================================
# 7. SELECTOR NAME RULES
# ============================================================
#
# The selector must begin with a letter or number.
#
# It may contain:
#
#   Letters
#   Numbers
#   Hyphens (-)
#   Dots (.)
#   Underscores (_)
#
# Maximum length:
#
#   63 characters
#
# Valid examples:
#
#   app=frontend
#   environment=production
#   app-version=v2
#   team_name=platform
#   service.name=frontend
#
# Invalid examples:
#
#   -app=frontend
#     Starts with a hyphen.
#
#   _app=frontend
#     Starts with an underscore.
#
#   .app=frontend
#     Starts with a dot.
#
# IMPORTANT:
#   These rules concern selector label keys and values.
#   Kubernetes label syntax has additional validation rules,
#   including rules for qualified label keys.
#
# ============================================================
# 8. SET SELECTOR USING A YAML FILE
# ============================================================
#
# Example:
#
#   kubectl set selector -f service.yaml app=frontend
#
# Explanation:
#
#   -f service.yaml:
#     Identifies the Service using a YAML file.
#
#   app=frontend:
#     Sets the new selector.
#
# You can also use a directory:
#
#   kubectl set selector -f ./services/ app=frontend
#
# IMPORTANT:
#   This command is intended for Service objects.
#   Do not assume it can change selectors on Deployments,
#   ReplicaSets, or other workload resources.
#
# ============================================================
# 9. LOCAL MODE
# ============================================================
#
# Example:
#
#   kubectl set selector --local \
#     -f service.yaml \
#     app=frontend \
#     -o yaml
#
# Explanation:
#
#   --local:
#     Processes the resource locally.
#     It does not contact the Kubernetes API server.
#
#   -f service.yaml:
#     Reads the Service definition from a local file.
#
#   app=frontend:
#     Sets the new selector.
#
#   -o yaml:
#     Prints the modified object as YAML.
#
# Practical scenario:
#   You have a Service manifest on your laptop.
#   You want to change its selector and preview the updated YAML
#   without changing anything in the cluster.
#
# IMPORTANT:
#   Local mode works with the local file.
#   It does not fetch the latest live Service from Kubernetes.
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
#   kubectl set selector service/my-service app=frontend
#
#   none:
#     Sends the update to the API server and persists it.
#
# B) CLIENT DRY RUN
#
#   kubectl set selector service/my-service app=frontend \
#     --dry-run=client -o yaml
#
#   client:
#     Processes the change locally and prints the resulting object.
#     Does not persist the change to the cluster.
#
# C) SERVER DRY RUN
#
#   kubectl set selector service/my-service app=frontend \
#     --dry-run=server -o yaml
#
#   server:
#     Sends a dry-run request to the API server.
#     The server processes the request without persisting it.
#
# Practical scenario:
#   Preview a Service selector update before applying it.
#
# ============================================================
# 11. RESOURCE VERSION
# ============================================================
#
# Flag:
#
#   --resource-version
#
# Description:
#   Specifies the resource version that must match the current
#   version of the object for the update to succeed.
#
# Example:
#
#   kubectl set selector service/my-service \
#     app=frontend \
#     --resource-version=12345
#
# Explanation:
#
#   12345:
#     An example resource version.
#
#   Kubernetes checks whether this is still the current
#   resource version for the Service.
#
#   If the Service has changed since that version,
#   the update will not succeed.
#
# WHY USE IT?
#
#   It helps prevent accidentally overwriting changes made
#   by another user or automation process.
#
# HOW TO FIND THE RESOURCE VERSION:
#
#   kubectl get service my-service \
#     -o jsonpath='{.metadata.resourceVersion}'
#
# Example workflow:
#
#   VERSION=$(kubectl get service my-service \
#     -o jsonpath='{.metadata.resourceVersion}')
#
#   kubectl set selector service/my-service \
#     app=frontend \
#     --resource-version="$VERSION"
#
# IMPORTANT:
#   --resource-version is only valid when specifying
#   a single resource.
#
#   Do not use it with --all or a selector that matches
#   multiple resources.
#
# ============================================================
# 12. IMPORTANT: SERVICE SELECTOR AND POD LABELS MUST MATCH
# ============================================================
#
# Suppose your Pods have:
#
#   labels:
#     app: frontend
#
# But you set the Service selector to:
#
#   app=backend
#
# Command:
#
#   kubectl set selector service/frontend-service app=backend
#
# Result:
#   The Service will not select those frontend Pods.
#
# It may have no matching endpoints.
#
# Check the Service:
#
#   kubectl get service frontend-service
#
# Check its selector:
#
#   kubectl get service frontend-service -o yaml
#
# Check Pod labels:
#
#   kubectl get pods --show-labels
#
# Check Service endpoints:
#
#   kubectl get endpoints frontend-service
#
# Or inspect EndpointSlices:
#
#   kubectl get endpointslices \
#     -l kubernetes.io/service-name=frontend-service
#
# IMPORTANT:
#   A Service can exist and have a ClusterIP even when
#   its selector matches no Pods.
#
#   In that situation, traffic cannot be routed to matching
#   Pods through that Service.
#
# ============================================================
# 13. UNDERSTAND THE EXAMPLE: CREATE A SERVICE WITH A SELECTOR
# ============================================================
#
# Documentation example:
#
#   kubectl create service clusterip my-svc \
#     --clusterip="None" \
#     -o yaml \
#     --dry-run=client |
#   kubectl set selector --local \
#     -f - \
#     'environment=qa' \
#     -o yaml |
#   kubectl create -f -
#
# This command uses a pipeline.
#
# STEP 1:
#
#   kubectl create service clusterip my-svc \
#     --clusterip="None" \
#     -o yaml \
#     --dry-run=client
#
# Meaning:
#   Generates a Service YAML definition named my-svc.
#
#   clusterip:
#     Creates a ClusterIP-type Service.
#
#   --clusterip=None:
#     Requests a headless Service.
#
#   -o yaml:
#     Prints YAML.
#
#   --dry-run=client:
#     Generates the YAML without creating the Service.
#
# STEP 2:
#
#   |
#
# Meaning:
#   Sends the generated YAML to the next command through stdin.
#
# STEP 3:
#
#   kubectl set selector --local -f - \
#     'environment=qa' -o yaml
#
# Explanation:
#
#   --local:
#     Processes the Service YAML locally.
#
#   -f -:
#     Reads the resource definition from standard input.
#
#   environment=qa:
#     Sets the new Service selector.
#
#   -o yaml:
#     Prints the modified Service YAML.
#
# STEP 4:
#
#   |
#
# Sends the modified YAML to the final command.
#
# STEP 5:
#
#   kubectl create -f -
#
# Meaning:
#   Reads the YAML from standard input and creates the Service
#   in the Kubernetes cluster.
#
# OVERALL RESULT:
#
#   Generate Service YAML
#       |
#       v
#   Add selector locally
#       |
#       v
#   Create Service in Kubernetes
#
# IMPORTANT:
#   --clusterip=None creates a headless Service.
#   A headless Service does not receive a normal ClusterIP.
#
# ============================================================
# 14. UNDERSTAND THE EXAMPLE: CREATE A DEPLOYMENT WITH LABELS
# ============================================================
#
# Documentation example:
#
#   kubectl create deployment my-dep \
#     --image=nginx \
#     -o yaml \
#     --dry-run=client |
#   kubectl label --local \
#     -f - \
#     environment=qa \
#     -o yaml |
#   kubectl create -f -
#
# STEP 1:
#
#   kubectl create deployment my-dep \
#     --image=nginx \
#     -o yaml \
#     --dry-run=client
#
# Generates a Deployment YAML definition.
#
# It does not create the Deployment yet.
#
# STEP 2:
#
#   kubectl label --local -f - environment=qa -o yaml
#
# Reads the generated YAML and adds the label:
#
#   environment: qa
#
# This example uses kubectl label, not kubectl set selector.
#
# STEP 3:
#
#   kubectl create -f -
#
# Creates the resulting Deployment in the cluster.
#
# WHY IS THIS USEFUL?
#
#   The Service selector and the Pod labels must match.
#   You can create resources with matching labels and selectors
#   so the Service can find the intended Pods.
#
# IMPORTANT:
#   The label must be applied to the Pod template metadata
#   for the Deployment's Pods to receive it.
#
#   A label on the Deployment's own metadata is not automatically
#   the same as a label on its Pods.
#
# ============================================================
# 15. OPTIONS AND FLAGS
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
# Example syntax:
#
#   kubectl set selector service --all app=frontend
#
# IMPORTANT:
#   The command currently supports setting selectors on Services.
#   Changing selectors on many Services can affect traffic routing.
#
#   Inspect the target Services before using --all.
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
#   Normal operation; persist the change.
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
#   Sets the name of the manager used to track field ownership.
#
# Example:
#
#   kubectl set selector service/my-service \
#     app=frontend \
#     --field-manager=service-selector-manager
#
# Useful when multiple tools or automation systems manage
# Kubernetes resources.
#
# ------------------------------------------------------------
# -f, --filename
# ------------------------------------------------------------
#
# Description:
#   Identifies the resource using a file.
#
# Example:
#
#   kubectl set selector -f service.yaml app=frontend
#
# The documentation describes this option as identifying
# the resource.
#
# ------------------------------------------------------------
# -h, --help
# ------------------------------------------------------------
#
# Description:
#   Displays help information for the set selector command.
#
# Example:
#
#   kubectl set selector --help
#
# ------------------------------------------------------------
# --local
# ------------------------------------------------------------
#
# Description:
#   Processes the resource locally without contacting
#   the API server.
#
# Example:
#
#   kubectl set selector --local \
#     -f service.yaml \
#     app=frontend \
#     -o yaml
#
# Useful for editing a local manifest and previewing the result.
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
#   kubectl set selector service/my-service \
#     app=frontend \
#     --dry-run=client -o yaml
#
# JSON example:
#
#   kubectl set selector service/my-service \
#     app=frontend \
#     --dry-run=client -o json
#
# ------------------------------------------------------------
# -R, --recursive
# ------------------------------------------------------------
#
# Default: true (as documented)
#
# Description:
#   Processes the directory used with -f recursively.
#
# Example:
#
#   kubectl set selector -f ./services/ \
#     --recursive \
#     app=frontend
#
# Useful when manifests are organized in nested directories.
#
# IMPORTANT:
#   The flag is relevant when processing files with -f.
#   Confirm the behavior of your installed kubectl version
#   with kubectl set selector --help.
#
# ------------------------------------------------------------
# --resource-version
# ------------------------------------------------------------
#
# Description:
#   Requires the resource to have the specified current
#   resource version before the update succeeds.
#
# Example:
#
#   kubectl set selector service/my-service \
#     app=frontend \
#     --resource-version=12345
#
# If the current resource version is different,
# the update will fail rather than overwrite a newer version.
#
# Only valid when specifying one resource.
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
#   kubectl set selector service/my-service \
#     app=frontend \
#     --dry-run=client -o yaml \
#     --show-managed-fields
#
# managedFields records field ownership information.
#
# ------------------------------------------------------------
# --template
# ------------------------------------------------------------
#
# Description:
#   Specifies a Go template string or a template file.
#
# Used with:
#   -o go-template
#   -o go-template-file
#
# Example:
#
#   kubectl set selector service/my-service \
#     app=frontend \
#     --dry-run=client \
#     -o go-template \
#     --template='{{.metadata.name}}'
#
# Prints the Service name using a Go template.
#
# ============================================================
# 16. RELATED COMMANDS
# ============================================================
#
# View Services:
#
#   kubectl get services
#
# View Service YAML:
#
#   kubectl get service my-service -o yaml
#
# View Pod labels:
#
#   kubectl get pods --show-labels
#
# Add a label to a resource:
#
#   kubectl label pod frontend-pod environment=qa
#
# Change an existing label:
#
#   kubectl label pod frontend-pod environment=production \
#     --overwrite
#
# View matching Pods:
#
#   kubectl get pods -l app=frontend
#
# View Service endpoints:
#
#   kubectl get endpoints my-service
#
# View EndpointSlices:
#
#   kubectl get endpointslices \
#     -l kubernetes.io/service-name=my-service
#
# Describe a Service:
#
#   kubectl describe service my-service
#
# ============================================================
# 17. IMPORTANT DIFFERENCE: SET SELECTOR VS LABEL
# ============================================================
#
# kubectl set selector:
#   Changes the selector of a supported resource.
#
# Example:
#
#   kubectl set selector service/my-service app=frontend
#
# kubectl label:
#   Adds, updates, or removes labels on a resource.
#
# Example:
#
#   kubectl label pod frontend-pod app=frontend
#
# SIMPLE DIFFERENCE:
#
#   LABEL:
#     Identifies or categorizes an object.
#
#   SELECTOR:
#     Defines which labeled objects should match.
#
# Example:
#
#   Pod label:
#     app=frontend
#
#   Service selector:
#     app=frontend
#
#   The Service selects the Pod because the label matches.
#
# ============================================================
# 18. IMPORTANT DIFFERENCE: SERVICE SELECTOR VS DEPLOYMENT SELECTOR
# ============================================================
#
# A Service selector:
#
#   Determines which Pods receive traffic through the Service.
#
# A Deployment selector:
#
#   Determines which Pods belong to the Deployment.
#
# Example Deployment:
#
#   spec:
#     selector:
#       matchLabels:
#         app: frontend
#
# Example Service:
#
#   spec:
#     selector:
#       app: frontend
#
# Both use app=frontend, but they serve different purposes.
#
# IMPORTANT:
#   kubectl set selector currently supports Service objects only.
#   Do not use it to try to change a Deployment's selector.
#
#   Deployment selectors are generally immutable after creation.
#
# ============================================================
# 19. COMMON ERRORS AND TROUBLESHOOTING
# ============================================================
#
# ERROR: No matching Pods behind the Service
#
# Possible reason:
#   The Service selector does not match Pod labels.
#
# Check Service selector:
#
#   kubectl get service my-service -o yaml
#
# Check Pod labels:
#
#   kubectl get pods --show-labels
#
# Check endpoints:
#
#   kubectl get endpoints my-service
#
# Possible solution:
#   Set the Service selector to match the intended Pod labels.
#
# ------------------------------------------------------------
# ERROR: Selector update fails
# ------------------------------------------------------------
#
# Possible reason:
#   The supplied resource version is no longer current.
#
# Check the latest resource version:
#
#   kubectl get service my-service \
#     -o jsonpath='{.metadata.resourceVersion}'
#
# Retry using the current version if appropriate.
#
# ------------------------------------------------------------
# ERROR: Invalid selector
# ------------------------------------------------------------
#
# Possible reasons:
#   - Invalid label key or value.
#   - Selector exceeds the allowed length.
#   - Selector starts with an invalid character.
#
# Check the selector syntax and Kubernetes label rules.
#
# ------------------------------------------------------------
# WARNING: Service traffic changes unexpectedly
# ------------------------------------------------------------
#
# Possible reason:
#   The new selector replaced the old selector.
#
# Check:
#
#   kubectl describe service my-service
#
#   kubectl get service my-service -o yaml
#
#   kubectl get pods --show-labels
#
# Remember:
#   The new selector does not automatically preserve old conditions.
#
# ============================================================
# 20. QUICK COMMAND CHEAT SHEET
# ============================================================
#
# Set a Service selector:
#
#   kubectl set selector service/my-service app=frontend
#
# Set multiple selector expressions:
#
#   kubectl set selector service/my-service \
#     app=frontend environment=production
#
# Set selector using a YAML file:
#
#   kubectl set selector -f service.yaml app=frontend
#
# Local update and YAML output:
#
#   kubectl set selector --local \
#     -f service.yaml app=frontend -o yaml
#
# Client-side dry run:
#
#   kubectl set selector service/my-service app=frontend \
#     --dry-run=client -o yaml
#
# Server-side dry run:
#
#   kubectl set selector service/my-service app=frontend \
#     --dry-run=server -o yaml
#
# Get current resource version:
#
#   kubectl get service my-service \
#     -o jsonpath='{.metadata.resourceVersion}'
#
# Update using a resource version:
#
#   kubectl set selector service/my-service \
#     app=frontend \
#     --resource-version=12345
#
# View Service:
#
#   kubectl get service my-service -o yaml
#
# View Pod labels:
#
#   kubectl get pods --show-labels
#
# View Service endpoints:
#
#   kubectl get endpoints my-service
#
# ============================================================
# END OF KUBECTL SET SELECTOR GUIDE
# ============================================================
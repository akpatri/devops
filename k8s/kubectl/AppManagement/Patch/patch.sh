#!/bin/bash

###############################################################################
# KUBECTL PATCH
#
# PURPOSE:
# Update specific fields of an existing Kubernetes resource without
# replacing the entire resource configuration.
#
# You can use kubectl patch to update:
#   - Pod container images
#   - Deployment replica counts
#   - Node scheduling settings
#   - Service configuration
#   - Labels and annotations
#   - Other supported resource fields
#
# IMPORTANT:
# kubectl patch changes only the fields included in the patch,
# according to the selected patch strategy.
#
# You do not need to download, edit and reapply the complete YAML file.
#
# Supported patch formats:
#   1. strategic   - Strategic merge patch
#   2. merge       - JSON merge patch
#   3. json        - JSON patch
#
# JSON and YAML patch documents are accepted.
#
# IMPORTANT:
# Strategic merge patch is NOT supported for Custom Resources (CRDs).
###############################################################################


###############################################################################
# 1. BASIC SYNTAX
###############################################################################

# General syntax:
#
# kubectl patch (-f FILENAME | TYPE NAME) [-p PATCH | --patch-file FILE]
#
# TYPE:
#   Kubernetes resource type.
#
# NAME:
#   Name of the resource.
#
# -f / --filename:
#   File, directory or URL identifying the resource.
#
# -p / --patch:
#   Patch content provided directly in the command.
#
# --patch-file:
#   Path to a file containing the patch.
#
# Example:
kubectl patch deployment nginx -p '{"spec":{"replicas":3}}'

# Explanation:
#
# deployment:
#   Resource type.
#
# nginx:
#   Resource name.
#
# -p:
#   Provides the patch directly.
#
# {"spec":{"replicas":3}}:
#   Changes the Deployment replica count to 3.


###############################################################################
# 2. UNDERSTAND KUBERNETES RESOURCE STRUCTURE
###############################################################################

# Before patching, understand the resource's YAML structure.
#
# Example Deployment:
#
# apiVersion: apps/v1
# kind: Deployment
# metadata:
#   name: nginx
# spec:
#   replicas: 2
#   template:
#     spec:
#       containers:
#         - name: nginx
#           image: nginx:1.25
#
# The main sections are:
#
# metadata:
#   Resource identity, labels and annotations.
#
# spec:
#   Desired configuration.
#
# status:
#   Current observed state, normally maintained by Kubernetes.
#
# Example:
#
# To change replicas:
#   spec.replicas
#
# To change a container image:
#   spec.template.spec.containers
#
# To change a label:
#   metadata.labels
#
# kubectl patch uses the field paths and structure of the resource.


###############################################################################
# 3. --type
###############################################################################

# Option:
# --type string
#
# Default:
# strategic
#
# Specifies the patch strategy.
#
# Accepted values:
#
# strategic:
#   Strategic merge patch.
#
# merge:
#   JSON merge patch.
#
# json:
#   JSON patch.
#
# Each strategy handles updates differently.
#
# Choose the patch type carefully because arrays, missing fields
# and null values can behave differently.


###############################################################################
# 4. STRATEGIC MERGE PATCH
###############################################################################

# Type:
# --type=strategic
#
# This is the default patch type.
#
# Strategic merge patch understands certain Kubernetes resource
# structures and merge rules.
#
# It can merge selected list entries using their configured merge keys.
#
# Example:
#
# Existing Pod:
#
# spec:
#   containers:
#     - name: nginx
#       image: nginx:1.25
#     - name: sidecar
#       image: busybox
#
# Patch only the nginx container:
kubectl patch pod mypod \
    --type=strategic \
    -p '{"spec":{"containers":[{"name":"nginx","image":"nginx:1.26"}]}}'

# Explanation:
#
# name: nginx:
#   Identifies the container to update.
#
# image: nginx:1.26:
#   Changes its image.
#
# The other container is preserved by the strategic merge behavior.
#
# IMPORTANT:
# For this container list, name is a merge key.
# It tells Kubernetes which existing container should be updated.
#
# Strategic merge patch is useful for many built-in Kubernetes resources.
#
# IMPORTANT:
# Strategic merge patch is not supported for Custom Resources.
# Use JSON merge patch or JSON patch for CRDs.


###############################################################################
# 5. JSON MERGE PATCH
###############################################################################

# Type:
# --type=merge
#
# Uses JSON Merge Patch behavior.
#
# It updates object fields using a JSON object.
#
# Example:
kubectl patch deployment nginx \
    --type=merge \
    -p '{"spec":{"replicas":3}}'

# Explanation:
#
# spec:
#   Selects the Deployment specification.
#
# replicas:
#   Changes the desired replica count to 3.
#
# Fields not included in the patch are generally left unchanged.
#
# IMPORTANT:
# JSON merge patch does not use Kubernetes strategic merge keys.
#
# Arrays are generally replaced as complete values rather than
# merged by an item key.
#
# Example:
#
# If a Pod has two containers and you patch its containers array
# using JSON merge patch with only one container, the array may
# be replaced with that one-container array.
#
# Be careful when patching arrays using --type=merge.


###############################################################################
# 6. JSON PATCH
###############################################################################

# Type:
# --type=json
#
# Uses JSON Patch operations.
#
# JSON Patch describes specific operations to perform on a resource.
#
# Common operations:
#
# add:
#   Add a value.
#
# remove:
#   Remove a value.
#
# replace:
#   Replace an existing value.
#
# move:
#   Move a value from one path to another.
#
# copy:
#   Copy a value from one path to another.
#
# test:
#   Check whether a path has an expected value.
#
# JSON Patch uses:
#   op     = Operation.
#   path   = JSON pointer to the field.
#   value  = New value, when required by the operation.
#
# IMPORTANT:
# JSON Patch paths use slash-separated JSON Pointer syntax.
# Array positions are numbered starting at 0.


# EXAMPLE 1: REPLACE A CONTAINER IMAGE
kubectl patch pod mypod \
    --type=json \
    -p='[{"op":"replace","path":"/spec/containers/0/image","value":"nginx:1.26"}]'

# Explanation:
#
# op: replace
#   Replace an existing value.
#
# path:
#   /spec/containers/0/image
#
#   spec:
#     Pod specification.
#
#   containers:
#     Container list.
#
#   0:
#     First container in the list.
#
#   image:
#     Image field.
#
# value:
#   nginx:1.26
#
# IMPORTANT:
# JSON Patch uses array positions.
# Make sure the correct container is at index 0 before patching.


# EXAMPLE 2: ADD A LABEL
kubectl patch pod mypod \
    --type=json \
    -p='[{"op":"add","path":"/metadata/labels/environment","value":"production"}]'

# Adds:
#
# metadata:
#   labels:
#     environment: production
#
# If the labels map does not exist, the parent path must be handled
# appropriately before adding a nested key.


# EXAMPLE 3: REPLACE REPLICA COUNT
kubectl patch deployment nginx \
    --type=json \
    -p='[{"op":"replace","path":"/spec/replicas","value":4}]'

# Changes the Deployment replica count to 4.


# EXAMPLE 4: REMOVE A LABEL
kubectl patch pod mypod \
    --type=json \
    -p='[{"op":"remove","path":"/metadata/labels/environment"}]'

# Removes the environment label.
#
# IMPORTANT:
# The path must exist for a replace or remove operation to succeed.


# EXAMPLE 5: TEST A VALUE BEFORE REPLACING IT
kubectl patch deployment nginx \
    --type=json \
    -p='[
      {"op":"test","path":"/spec/replicas","value":2},
      {"op":"replace","path":"/spec/replicas","value":3}
    ]'

# First operation:
#   Checks whether replicas currently equals 2.
#
# Second operation:
#   Changes replicas to 3.
#
# If the test fails, the patch is not successfully applied.
#
# This is useful when you want the update to happen only
# if the resource currently has an expected value.


###############################################################################
# 7. -p / --patch
###############################################################################

# Option:
# -p, --patch string
#
# Specifies the patch content directly in the command.
#
# Accepts:
#   JSON
#   YAML
#
# EXAMPLE 1: JSON PATCH CONTENT
kubectl patch node k8s-node-1 \
    -p '{"spec":{"unschedulable":true}}'

# Explanation:
#
# node k8s-node-1:
#   Selects the Node named k8s-node-1.
#
# spec.unschedulable:
#   Controls whether the Node is marked unschedulable.
#
# true:
#   Marks the Node unschedulable for normal Pod scheduling.
#
# This does not automatically evict existing Pods.


# EXAMPLE 2: YAML PATCH CONTENT
kubectl patch node k8s-node-1 \
    -p $'spec:\n unschedulable: true'

# Explanation:
#
# $'...' is Bash syntax that interprets \n as a newline.
#
# The resulting patch is:
#
# spec:
#   unschedulable: true
#
# YAML is useful when a patch is easier to read across multiple lines.


# EXAMPLE 3: PATCH MULTIPLE FIELDS
kubectl patch deployment nginx \
    -p '{"spec":{"replicas":3,"template":{"metadata":{"labels":{"environment":"production"}}}}}'

# This patch updates:
#   - Deployment replicas.
#   - A label in the Pod template metadata.
#
# IMPORTANT:
# A Pod template label is different from a label on the Deployment
# object itself.
#
# Changing the Pod template can trigger a new Deployment rollout.


###############################################################################
# 8. --patch-file
###############################################################################

# Option:
# --patch-file FILE
#
# Specifies a file containing the patch document.
#
# Use this when the patch is large or when you want to keep it
# separate from the kubectl command.
#
# Example patch file: replicas-patch.yaml
#
# spec:
#   replicas: 4
#
# Apply the patch:
kubectl patch deployment nginx \
    --type=merge \
    --patch-file=replicas-patch.yaml

# Explanation:
#
# deployment nginx:
#   Selects the Deployment.
#
# --type=merge:
#   Uses JSON merge patch behavior.
#
# --patch-file:
#   Reads the patch from replicas-patch.yaml.
#
# Practical advantage:
# You can review and reuse the patch file without rewriting
# the patch content in the terminal.


# Example JSON patch file: image-patch.json
#
# [
#   {
#     "op": "replace",
#     "path": "/spec/containers/0/image",
#     "value": "nginx:1.26"
#   }
# ]
#
# Apply it:
kubectl patch pod mypod \
    --type=json \
    --patch-file=image-patch.json


###############################################################################
# 9. -f / --filename
###############################################################################

# Option:
# -f, --filename strings
#
# Specifies a file, directory or URL identifying the resource to update.
#
# You can use a manifest file instead of writing TYPE NAME.
#
# Example resource file: node.json
#
# {
#   "apiVersion": "v1",
#   "kind": "Node",
#   "metadata": {
#     "name": "k8s-node-1"
#   }
# }
#
# Patch the resource identified by the file:
kubectl patch -f node.json \
    -p '{"spec":{"unschedulable":true}}'

# Explanation:
#
# -f node.json:
#   Reads the resource identity from node.json.
#
# -p:
#   Provides the patch to apply.
#
# The file identifies the resource.
# The patch contains the fields to update.
#
# IMPORTANT:
# The file is used to identify the resource.
# This does not mean that the entire file is applied as a replacement.


# Example with a directory:
kubectl patch -f ./manifests/ \
    -p '{"metadata":{"labels":{"managed-by":"kubectl"}}}' \
    -R

# Processes manifests in the directory recursively.
# See the -R option below.
#
# IMPORTANT:
# Make sure the patch is appropriate for every resource being processed.


###############################################################################
# 10. -R / --recursive
###############################################################################

# Option:
# -R, --recursive
#
# Processes the directory specified with -f recursively.
#
# Useful when manifests are organized into subdirectories.
#
# Example directory:
#
# manifests/
#   |
#   |-- deployment.yaml
#   |-- service.yaml
#   |
#   |-- database/
#       |
#       |-- database-deployment.yaml
#       |-- database-service.yaml
#
# Example:
kubectl patch -f ./manifests/ \
    --recursive \
    -p '{"metadata":{"labels":{"managed-by":"kubectl"}}}'

# kubectl processes resource manifests in the directory tree.
#
# IMPORTANT:
# A patch must make sense for each selected resource.
# A patch intended for a Deployment may fail or be inappropriate
# when applied to a Service or another resource type.


###############################################################################
# 11. --kustomize
###############################################################################

# Option:
# -k, --kustomize string
#
# Processes a Kustomization directory.
#
# A Kustomization directory contains a kustomization.yaml file
# describing Kubernetes resources and customizations.
#
# Example directory:
#
# application/
#   |
#   |-- kustomization.yaml
#   |-- deployment.yaml
#   |-- service.yaml
#
# Example:
kubectl patch -k ./application/ \
    -p '{"metadata":{"labels":{"managed-by":"kubectl"}}}'

# IMPORTANT:
# According to the documentation:
# -k cannot be used together with -f.
# -k cannot be used together with -R.
#
# Use either:
#   -f for resource files/directories
#
# OR:
#   -k for a Kustomization directory.


###############################################################################
# 12. --local
###############################################################################

# Option:
# --local
#
# If true, patch operates on the content of the file rather than
# patching the resource stored in the Kubernetes API server.
#
# This is useful when you want to modify a local resource document.
#
# EXAMPLE:
kubectl patch -f deployment.yaml \
    --local \
    -p '{"spec":{"replicas":5}}' \
    -o yaml

# Explanation:
#
# -f deployment.yaml:
#   Reads the local resource file.
#
# --local:
#   Performs the patch locally instead of sending the resource update
#   to the Kubernetes API server.
#
# -p:
#   Changes replicas to 5.
#
# -o yaml:
#   Prints the patched object as YAML.
#
# IMPORTANT:
# --local does not update the live Kubernetes resource.
# Save or redirect the output if you want to keep the modified document.
#
# Example:
kubectl patch -f deployment.yaml \
    --local \
    -p '{"spec":{"replicas":5}}' \
    -o yaml > deployment-updated.yaml


###############################################################################
# 13. --dry-run
###############################################################################

# Option:
# --dry-run string[="unchanged"]
#
# Default:
# none
#
# Controls whether the patch is actually persisted.
#
# Accepted values:
#
# none:
#   Normal behavior. Apply the patch and persist the change.
#
# client:
#   Print the object that would be sent without sending it
#   to the server.
#
# server:
#   Submit the request to the server but do not persist the resource.
#
# IMPORTANT:
# Server dry-run can check server-side processing and validation
# without saving the change.
#
# It still sends a request to the API server.


# EXAMPLE 1: NORMAL PATCH
kubectl patch deployment nginx \
    -p '{"spec":{"replicas":3}}'

# Updates the live Deployment.


# EXAMPLE 2: CLIENT DRY-RUN
kubectl patch deployment nginx \
    --dry-run=client \
    -p '{"spec":{"replicas":3}}'

# Prints the object that would be sent.
# Does not send the patch to the API server.


# EXAMPLE 3: SERVER DRY-RUN
kubectl patch deployment nginx \
    --dry-run=server \
    -p '{"spec":{"replicas":3}}'

# Sends the request to the API server for server-side processing.
# The resource is not persisted.
#
# Practical scenario:
# You want to check whether a patch is accepted by the server
# without permanently changing the resource.


###############################################################################
# 14. --field-manager
###############################################################################

# Option:
# --field-manager string
#
# Default:
# kubectl-patch
#
# Specifies the name of the manager used to track field ownership.
#
# Kubernetes uses managed fields to track which manager manages
# particular fields of an object.
#
# Example:
kubectl patch deployment nginx \
    --field-manager=deployment-maintenance \
    -p '{"spec":{"replicas":3}}'

# Explanation:
#
# deployment-maintenance:
#   Custom manager name recorded for field management.
#
# Practical scenario:
# You want to identify updates made by a particular automation tool
# or operational workflow.
#
# IMPORTANT:
# The field manager is tracking metadata.
# It is not the Kubernetes username or authentication identity.


###############################################################################
# 15. --subresource
###############################################################################

# Option:
# --subresource string
#
# Specifies that the patch should operate on a subresource
# of the requested object.
#
# A subresource is a separately exposed API endpoint associated
# with a Kubernetes resource.
#
# Examples include:
#
# status:
#   Updates the status subresource when supported.
#
# scale:
#   Updates the scaling subresource when supported.
#
# EXAMPLE 1: PATCH DEPLOYMENT SCALE
kubectl patch deployment nginx-deployment \
    --subresource=scale \
    --type=merge \
    -p '{"spec":{"replicas":2}}'

# Explanation:
#
# deployment nginx-deployment:
#   Selects the Deployment.
#
# --subresource=scale:
#   Targets its scale subresource.
#
# spec.replicas:
#   Sets the desired replica count to 2.
#
# Practical scenario:
# You want to change the number of replicas through the scale API.


# EXAMPLE 2: PATCH A STATUS SUBRESOURCE
kubectl patch deployment nginx \
    --subresource=status \
    --type=merge \
    -p '{"status":{"someField":"someValue"}}'

# This is an illustrative example of the syntax.
#
# IMPORTANT:
# Whether a field can be updated depends on the resource's API
# and its status subresource behavior.
#
# Most Kubernetes status fields are maintained by controllers.
# Do not assume that manually patching status changes the actual
# desired configuration.


###############################################################################
# 16. -o / --output
###############################################################################

# Option:
# -o, --output string
#
# Specifies the output format.
#
# Supported values:
#
# json:
#   Prints JSON.
#
# yaml:
#   Prints YAML.
#
# kyaml:
#   Prints Kubernetes YAML format.
#
# name:
#   Prints resource name and type.
#
# go-template:
#   Uses a Go template expression.
#
# go-template-file:
#   Uses a Go template file.
#
# template:
#   Uses a template expression.
#
# templatefile:
#   Uses a template file.
#
# jsonpath:
#   Uses JSONPath.
#
# jsonpath-as-json:
#   Uses JSONPath and returns JSON-formatted output.
#
# jsonpath-file:
#   Uses a JSONPath template file.


# EXAMPLE 1: JSON OUTPUT
kubectl patch deployment nginx \
    -p '{"spec":{"replicas":3}}' \
    -o json

# Prints the patched object as JSON.


# EXAMPLE 2: YAML OUTPUT
kubectl patch deployment nginx \
    -p '{"spec":{"replicas":3}}' \
    -o yaml

# Prints the patched object as YAML.


# EXAMPLE 3: NAME OUTPUT
kubectl patch deployment nginx \
    -p '{"spec":{"replicas":3}}' \
    -o name

# Prints the resource identifier.


# EXAMPLE 4: JSONPATH OUTPUT
kubectl patch deployment nginx \
    -p '{"spec":{"replicas":3}}' \
    -o jsonpath='{.spec.replicas}'

# Prints the replicas field from the returned object.


# EXAMPLE 5: GO TEMPLATE OUTPUT
kubectl patch deployment nginx \
    -p '{"spec":{"replicas":3}}' \
    -o go-template='{{.spec.replicas}}'

# Prints the replica count using a Go template expression.
#
# IMPORTANT:
# Output formats are useful when you want to inspect the returned
# object or extract particular fields.


###############################################################################
# 17. --show-managed-fields
###############################################################################

# Option:
# --show-managed-fields
#
# Default:
# Managed fields are normally omitted from JSON/YAML output.
#
# If true, includes managedFields when printing objects in JSON or YAML.
#
# managedFields:
#   Kubernetes metadata that tracks field ownership information.
#
# Example:
kubectl patch deployment nginx \
    -p '{"spec":{"replicas":3}}' \
    -o yaml \
    --show-managed-fields

# The returned YAML includes managedFields.
#
# Practical scenario:
# You want to inspect which managers own or manage fields
# of the Kubernetes resource.
#
# IMPORTANT:
# managedFields can make the output much longer.


###############################################################################
# 18. --template
###############################################################################

# Option:
# --template string
#
# Specifies a template string or template file.
#
# Used with:
#   -o=go-template
#   -o=go-template-file
#
# Go templates allow you to select and format fields.
#
# EXAMPLE:
kubectl patch deployment nginx \
    -p '{"spec":{"replicas":3}}' \
    -o go-template \
    --template='{{.metadata.name}} has {{.spec.replicas}} replicas'

# Example output:
#
# nginx has 3 replicas
#
# You can also provide a template file:
#
# kubectl patch deployment nginx \
#     -p '{"spec":{"replicas":3}}' \
#     -o go-template-file \
#     --template=deployment-template.txt
#
# Practical scenario:
# You want a short custom output instead of printing the entire resource.


###############################################################################
# 19. --allow-missing-template-keys
###############################################################################

# Option:
# --allow-missing-template-keys bool
#
# Default:
# true
#
# Controls how missing fields or map keys are handled in templates.
#
# If true:
#   Ignore errors caused by missing fields or map keys.
#
# If false:
#   Report errors when a referenced field or map key is missing.
#
# IMPORTANT:
# This option applies only to:
#   - Go templates
#   - JSONPath output formats
#
# It does not control patch field validation.
#
# EXAMPLE 1: DEFAULT BEHAVIOR
kubectl patch deployment nginx \
    -p '{"spec":{"replicas":3}}' \
    -o go-template \
    --template='{{.metadata.name}}'

# Missing template keys are allowed by default.


# EXAMPLE 2: DO NOT ALLOW MISSING TEMPLATE KEYS
kubectl patch deployment nginx \
    -p '{"spec":{"replicas":3}}' \
    -o go-template \
    --template='{{.metadata.name}}' \
    --allow-missing-template-keys=false

# Missing fields referenced by the template can cause an error.


###############################################################################
# 20. -h / --help
###############################################################################

# Option:
# -h, --help
#
# Displays help information for kubectl patch.
#
# Example:
kubectl patch --help


###############################################################################
# 21. PRACTICAL EXAMPLE: MARK A NODE UNSCHEDULABLE
###############################################################################

# Scenario:
# You need to prevent Kubernetes from scheduling new Pods
# onto a particular Node.
#
# Step 1: List Nodes.
kubectl get nodes

# Step 2: Inspect the target Node.
kubectl describe node k8s-node-1

# Step 3: Patch the Node.
kubectl patch node k8s-node-1 \
    -p '{"spec":{"unschedulable":true}}'

# Step 4: Verify the change.
kubectl get node k8s-node-1

# Or:
kubectl describe node k8s-node-1

# Expected result:
# The Node should be marked SchedulingDisabled in kubectl get nodes.
#
# IMPORTANT:
# Marking a Node unschedulable prevents normal scheduling of new Pods.
# It does not automatically evict Pods already running on that Node.
#
# To safely prepare a Node for maintenance, consider:
#
# kubectl cordon k8s-node-1
#
# kubectl drain k8s-node-1
#
# Cordon is the usual command for marking a Node unschedulable.


###############################################################################
# 22. PRACTICAL EXAMPLE: MAKE A NODE SCHEDULABLE AGAIN
###############################################################################

# Scenario:
# Maintenance is complete and you want Kubernetes to schedule
# new Pods on the Node again.
#
# Patch the Node:
kubectl patch node k8s-node-1 \
    -p '{"spec":{"unschedulable":false}}'

# Verify:
kubectl get nodes
#
# Alternative:
kubectl uncordon k8s-node-1


###############################################################################
# 23. PRACTICAL EXAMPLE: UPDATE A DEPLOYMENT'S REPLICAS
###############################################################################

# Scenario:
# Your Deployment currently runs 2 replicas.
# You want 5 replicas.
#
# Step 1: Check the Deployment.
kubectl get deployment nginx

# Step 2: Patch the replica count.
kubectl patch deployment nginx \
    -p '{"spec":{"replicas":5}}'

# Step 3: Verify.
kubectl get deployment nginx

# Step 4: Watch Pods.
kubectl get pods -w

# Explanation:
#
# spec.replicas:
#   Desired number of Pod replicas.
#
# Kubernetes Deployment controller attempts to maintain
# the requested number of replicas.
#
# IMPORTANT:
# If an HPA manages this Deployment, the HPA may later adjust
# the replica count based on its scaling configuration.


###############################################################################
# 24. PRACTICAL EXAMPLE: UPDATE A CONTAINER IMAGE
###############################################################################

# Scenario:
# Your Pod is using nginx:1.25.
# You want to update it to nginx:1.26.
#
# Step 1: Inspect the Pod.
kubectl get pod mypod -o yaml

# Step 2: Patch the image using strategic merge patch.
kubectl patch pod mypod \
    --type=strategic \
    -p '{"spec":{"containers":[{"name":"nginx","image":"nginx:1.26"}]}}'

# Explanation:
#
# containers:
#   List of containers in the Pod.
#
# name:
#   Identifies the container to update.
#
# image:
#   New container image.
#
# IMPORTANT:
# A Pod's container image may be changed through the Pod API,
# but this does not update the Deployment or other controller
# that originally created the Pod.
#
# If the Pod is managed by a Deployment, update the Deployment
# Pod template instead.


###############################################################################
# 25. PRACTICAL EXAMPLE: UPDATE A DEPLOYMENT IMAGE
###############################################################################

# Scenario:
# A Deployment manages your application Pods.
# You want to update the image for future Pods.
#
# Step 1: Inspect the Deployment.
kubectl get deployment nginx -o yaml

# Step 2: Patch the Deployment's Pod template.
kubectl patch deployment nginx \
    --type=strategic \
    -p '{"spec":{"template":{"spec":{"containers":[{"name":"nginx","image":"nginx:1.26"}]}}}}'

# Step 3: Watch the rollout.
kubectl rollout status deployment/nginx

# Step 4: Check the updated image.
kubectl get deployment nginx \
    -o jsonpath='{.spec.template.spec.containers[?(@.name=="nginx")].image}'

# IMPORTANT:
# Updating spec.template changes the Pod template.
# This normally triggers a new Deployment rollout.


###############################################################################
# 26. PRACTICAL EXAMPLE: ADD A LABEL
###############################################################################

# Scenario:
# You want to label a Deployment as production.
#
# Patch:
kubectl patch deployment nginx \
    --type=merge \
    -p '{"metadata":{"labels":{"environment":"production"}}}'

# Result:
#
# metadata:
#   labels:
#     environment: production
#
# Verify:
kubectl get deployment nginx --show-labels
#
# IMPORTANT:
# This adds a label to the Deployment object.
# It does not automatically add the label to the Pods.
#
# To label Pods created by the Deployment, patch the Pod template:
kubectl patch deployment nginx \
    --type=merge \
    -p '{"spec":{"template":{"metadata":{"labels":{"environment":"production"}}}}}'

# Changing the Pod template normally triggers a rollout.


###############################################################################
# 27. PRACTICAL EXAMPLE: UPDATE A SERVICE FIELD
###############################################################################

# Scenario:
# You want to update a Service's session affinity.
#
# Patch:
kubectl patch service myservice \
    --type=merge \
    -p '{"spec":{"sessionAffinity":"ClientIP"}}'

# Accepted sessionAffinity values include:
#
# None:
#   No client-IP-based session affinity.
#
# ClientIP:
#   Routes requests using client IP affinity behavior.
#
# Verify:
kubectl get service myservice -o yaml


###############################################################################
# 28. PRACTICAL EXAMPLE: PATCH THE SCALE SUBRESOURCE
###############################################################################

# Scenario:
# You want to scale a Deployment using its scale subresource.
#
# Command from the documentation:
kubectl patch deployment nginx-deployment \
    --subresource=scale \
    --type=merge \
    -p '{"spec":{"replicas":2}}'

# Verify:
kubectl get deployment nginx-deployment
#
# The scale subresource provides a dedicated API interface
# for reading and updating replica counts.
#
# Alternative:
kubectl scale deployment nginx-deployment --replicas=2


###############################################################################
# 29. PRACTICAL EXAMPLE: USE A PATCH FILE
###############################################################################

# Create a patch file named deployment-patch.yaml:
#
# spec:
#   replicas: 4
#
# Apply it:
kubectl patch deployment nginx \
    --type=merge \
    --patch-file=deployment-patch.yaml

# Verify:
kubectl get deployment nginx
#
# Advantage:
# Patch files are easier to review, store in version control,
# reuse and share with a team.


###############################################################################
# 30. COMMON PATCHING ERRORS
###############################################################################

# ERROR 1:
# Resource not found.
#
# Possible reasons:
#   - Incorrect resource name.
#   - Incorrect resource type.
#   - Wrong namespace.
#
# Check:
kubectl get pods
kubectl get deployments
kubectl get services
#
# Specify a namespace when necessary:
kubectl patch deployment nginx \
    -n production \
    -p '{"spec":{"replicas":3}}'


# ERROR 2:
# Invalid patch format.
#
# Possible reasons:
#   - Invalid JSON syntax.
#   - Invalid YAML indentation.
#   - Incorrect JSON Patch operation.
#
# Check JSON carefully:
#
# Correct:
#   {"spec":{"replicas":3}}
#
# Incorrect:
#   {"spec":{"replicas":3}
#
# The incorrect example is missing a closing brace.


# ERROR 3:
# JSON Patch path does not exist.
#
# Example:
# /spec/containers/5/image
#
# The Pod may not have a container at index 5.
#
# Inspect the resource:
kubectl get pod mypod -o yaml
#
# Check the actual container order before using positional indexes.


# ERROR 4:
# Strategic merge patch does not work with a Custom Resource.
#
# Reason:
# Strategic merge patch is not supported for custom resources.
#
# Use JSON merge patch:
kubectl patch mycustomresource myresource \
    --type=merge \
    -p '{"spec":{"enabled":true}}'
#
# Or use JSON Patch:
kubectl patch mycustomresource myresource \
    --type=json \
    -p='[{"op":"replace","path":"/spec/enabled","value":true}]'
#
# IMPORTANT:
# Replace mycustomresource and myresource with the actual
# custom resource type and name.
# The field must exist in the custom resource schema.


# ERROR 5:
# Patch succeeds but the change does not remain.
#
# Possible reasons:
#   - A controller manages the resource.
#   - An HPA changes the replica count.
#   - GitOps software reconciles the resource from source control.
#   - Another automation process updates the same field.
#
# Inspect the resource and its controllers:
kubectl describe deployment nginx
kubectl get deployment nginx -o yaml
#
# A manual patch may be overwritten by the controller or
# automation that manages the desired configuration.


###############################################################################
# 31. IMPORTANT DIFFERENCES BETWEEN PATCH TYPES
###############################################################################

# STRATEGIC MERGE PATCH:
#
# --type=strategic
#
# - Understands Kubernetes-specific merge behavior.
# - Can merge certain list entries using merge keys.
# - Useful for many built-in Kubernetes resources.
# - Not supported for Custom Resources.
#
# Example:
kubectl patch pod mypod \
    --type=strategic \
    -p '{"spec":{"containers":[{"name":"nginx","image":"nginx:1.26"}]}}'


# JSON MERGE PATCH:
#
# --type=merge
#
# - Uses JSON Merge Patch behavior.
# - Updates object fields.
# - Arrays are generally replaced as complete values.
# - Can be used with Custom Resources.
#
# Example:
kubectl patch deployment nginx \
    --type=merge \
    -p '{"spec":{"replicas":3}}'


# JSON PATCH:
#
# --type=json
#
# - Uses explicit operations such as add, remove and replace.
# - Uses JSON Pointer paths.
# - Uses array indexes when targeting list items.
# - Can be used with Custom Resources.
#
# Example:
kubectl patch deployment nginx \
    --type=json \
    -p='[{"op":"replace","path":"/spec/replicas","value":3}]'


###############################################################################
# 32. QUICK REFERENCE
###############################################################################

# Patch Deployment replicas:
kubectl patch deployment nginx \
    -p '{"spec":{"replicas":3}}'

# Patch using strategic merge:
kubectl patch pod mypod \
    --type=strategic \
    -p '{"spec":{"containers":[{"name":"nginx","image":"nginx:1.26"}]}}'

# Patch using JSON merge:
kubectl patch deployment nginx \
    --type=merge \
    -p '{"spec":{"replicas":3}}'

# Patch using JSON Patch:
kubectl patch deployment nginx \
    --type=json \
    -p='[{"op":"replace","path":"/spec/replicas","value":3}]'

# Patch using YAML:
kubectl patch node k8s-node-1 \
    -p $'spec:\n unschedulable: true'

# Patch using a file:
kubectl patch deployment nginx \
    --patch-file=deployment-patch.yaml

# Identify resource using a manifest:
kubectl patch -f deployment.yaml \
    -p '{"spec":{"replicas":3}}'

# Patch locally without changing the cluster:
kubectl patch -f deployment.yaml \
    --local \
    -p '{"spec":{"replicas":3}}' \
    -o yaml

# Client-side dry-run:
kubectl patch deployment nginx \
    --dry-run=client \
    -p '{"spec":{"replicas":3}}'

# Server-side dry-run:
kubectl patch deployment nginx \
    --dry-run=server \
    -p '{"spec":{"replicas":3}}'

# Custom field manager:
kubectl patch deployment nginx \
    --field-manager=my-automation \
    -p '{"spec":{"replicas":3}}'

# Patch scale subresource:
kubectl patch deployment nginx \
    --subresource=scale \
    --type=merge \
    -p '{"spec":{"replicas":2}}'

# Display YAML output:
kubectl patch deployment nginx \
    -p '{"spec":{"replicas":3}}' \
    -o yaml

# Display help:
kubectl patch --help


###############################################################################
# FINAL REMINDER
###############################################################################

# kubectl patch updates selected fields of an existing resource.
#
# IMPORTANT OPTIONS:
#
# -p / --patch:
#   Provide patch content directly.
#
# --patch-file:
#   Read patch content from a file.
#
# --type:
#   Select strategic, merge or json patch behavior.
#
# -f / --filename:
#   Identify the resource using a manifest file.
#
# --local:
#   Patch local file content instead of the live resource.
#
# --dry-run:
#   Preview or server-test a patch without persisting it.
#
# --field-manager:
#   Set the field manager name.
#
# --subresource:
#   Patch a supported resource subresource such as scale.
#
# -o / --output:
#   Choose the output format.
#
# KEY RULES:
#
# 1. Strategic merge patch is the default.
#
# 2. Strategic merge patch is not supported for Custom Resources.
#
# 3. JSON merge patch generally replaces arrays rather than merging
#    individual array entries.
#
# 4. JSON Patch uses explicit operations and positional array indexes.
#
# 5. Always inspect the resource before patching complicated fields.
#
# 6. Be careful when patching resources managed by controllers,
#    HPA or GitOps tools.
#
# 7. Use --dry-run when you want to test a patch before applying it.
#
# BASIC WORKFLOW:
#
#   1. Inspect the resource:
#        kubectl get deployment nginx -o yaml
#
#   2. Test the patch:
#        kubectl patch deployment nginx \
#          --dry-run=server \
#          -p '{"spec":{"replicas":3}}'
#
#   3. Apply the patch:
#        kubectl patch deployment nginx \
#          -p '{"spec":{"replicas":3}}'
#
#   4. Verify the result:
#        kubectl get deployment nginx
#
# Remember:
# PATCH = Update selected fields without replacing the entire resource.
###############################################################################
#!/bin/bash

###############################################################################
# KUBECTL ROLLOUT HISTORY
#
# PURPOSE:
# View the rollout history of Kubernetes workload resources.
#
# A rollout happens when Kubernetes updates a workload's Pod template.
#
# Examples of changes that can create a new Deployment revision:
#   - Updating a container image.
#   - Changing environment variables in the Pod template.
#   - Changing container resource requests or limits.
#   - Changing volumes or other Pod template settings.
#
# Rollout history helps you:
#   - See previous Deployment revisions.
#   - Check when a revision was created.
#   - Inspect the configuration of a particular revision.
#   - Understand what changed between application versions.
#   - Identify a revision that you may want to roll back to.
#
# IMPORTANT:
# Rollout history is especially useful for Deployments.
# DaemonSets and StatefulSets also support rollout history.
###############################################################################


###############################################################################
# 1. BASIC SYNTAX
###############################################################################

# General syntax:
#
# kubectl rollout history (TYPE NAME | TYPE/NAME) [FLAGS]
#
# TYPE:
#   Kubernetes workload resource type.
#
# NAME:
#   Name of the workload.
#
# TYPE/NAME:
#   Combined resource type and name.
#
# Examples of supported workload types:
#   deployment
#   daemonset
#   statefulset
#
# Example:
kubectl rollout history deployment nginx

# Explanation:
#
# deployment:
#   Resource type.
#
# nginx:
#   Resource name.
#
# Displays the rollout history of the nginx Deployment.


###############################################################################
# 2. VIEW DEPLOYMENT ROLLOUT HISTORY
###############################################################################

# Example from the documentation:
kubectl rollout history deployment/abc

# Displays previous rollout revisions of the Deployment named abc.
#
# Example output may look like:
#
# deployment.apps/abc
#
# REVISION  CHANGE-CAUSE
# 1         <none>
# 2         <none>
# 3         <none>
#
# Explanation:
#
# REVISION:
#   Revision number of the Deployment's rollout history.
#
# CHANGE-CAUSE:
#   Description of why the revision was created, when available.
#
# IMPORTANT:
# Change-cause information may be empty.
# It is not automatically guaranteed to contain a useful explanation.
#
# The exact output depends on the resource and Kubernetes version.


###############################################################################
# 3. UNDERSTAND ROLLOUT REVISIONS
###############################################################################

# A revision represents a recorded version of a workload's Pod template.
#
# Example:
#
# Revision 1:
#   nginx:1.24
#
# Revision 2:
#   nginx:1.25
#
# Revision 3:
#   nginx:1.26
#
# If you update the Deployment's Pod template, Kubernetes may create
# another revision.
#
# Example workflow:
#
# 1. Create a Deployment using nginx:1.24.
# 2. Update the image to nginx:1.25.
# 3. Update the image again to nginx:1.26.
#
# You can then inspect the recorded revisions:
kubectl rollout history deployment/nginx
#
# IMPORTANT:
# A change to the Deployment's Pod template normally creates a new
# revision.
#
# Changing only metadata outside the Pod template does not normally
# create a new Deployment revision.
#
# Revision numbers are not the same as application version numbers.


###############################################################################
# 4. --revision
###############################################################################

# Option:
# --revision int
#
# Specifies which rollout revision you want to inspect.
#
# If you omit this option:
#   kubectl displays the rollout history.
#
# If you provide a revision number:
#   kubectl displays details of that specific revision.
#
# The details include the Pod template configuration.
#
# EXAMPLE FROM THE DOCUMENTATION:
kubectl rollout history daemonset/abc --revision=3

# Explanation:
#
# daemonset/abc:
#   Selects the DaemonSet named abc.
#
# --revision=3:
#   Displays details of revision number 3.
#
# The output includes the Pod template recorded for that revision.


# EXAMPLE 2: INSPECT DEPLOYMENT REVISION 1
kubectl rollout history deployment/nginx --revision=1

# Displays the configuration recorded for revision 1.


# EXAMPLE 3: INSPECT DEPLOYMENT REVISION 2
kubectl rollout history deployment/nginx --revision=2

# Displays the configuration recorded for revision 2.


# EXAMPLE 4: INSPECT THE LATEST REVISION
kubectl rollout history deployment/nginx

# Without --revision, displays the revision history.
#
# Check the output to identify the latest revision number.
# Then use --revision to inspect its Pod template.


###############################################################################
# 5. UNDERSTAND THE REVISION DETAILS
###############################################################################

# Example command:
kubectl rollout history deployment/nginx --revision=2

# Example output may look like:
#
# deployment.apps/nginx with revision #2
#
# Pod Template:
#   Labels:       app=nginx
#   Containers:
#    nginx:
#     Image:      nginx:1.25
#     Port:       80/TCP
#
# Explanation:
#
# Pod Template:
#   The Pod configuration recorded for that revision.
#
# Labels:
#   Labels applied to Pods created from the template.
#
# Containers:
#   Container definitions in the Pod template.
#
# Image:
#   Container image used by that revision.
#
# Port:
#   Container port configuration, if present.
#
# IMPORTANT:
# The actual output depends on the workload's Pod template.
# It may contain more or fewer fields than this example.


###############################################################################
# 6. PRACTICAL WORKFLOW: CREATE MULTIPLE DEPLOYMENT REVISIONS
###############################################################################

# Scenario:
# You have an nginx application.
# You want to update its image several times and inspect the history.


# STEP 1: CREATE A DEPLOYMENT
kubectl create deployment nginx --image=nginx:1.24

# Creates a Deployment named nginx using nginx:1.24.


# STEP 2: CHECK THE DEPLOYMENT
kubectl get deployment nginx

# Displays Deployment status.


# STEP 3: UPDATE THE IMAGE TO nginx:1.25
kubectl set image deployment/nginx nginx=nginx:1.25

# Explanation:
#
# deployment/nginx:
#   Selects the Deployment.
#
# nginx=nginx:1.25:
#   Updates the container named nginx to use image nginx:1.25.
#
# This changes the Pod template and normally creates a new revision.


# STEP 4: WAIT FOR THE ROLLOUT
kubectl rollout status deployment/nginx

# Waits for the Deployment rollout to complete.


# STEP 5: UPDATE THE IMAGE AGAIN
kubectl set image deployment/nginx nginx=nginx:1.26

# Updates the container image again.
# This normally creates another revision.


# STEP 6: CHECK THE ROLLOUT HISTORY
kubectl rollout history deployment/nginx

# Displays the recorded revisions.


# STEP 7: INSPECT REVISION 1
kubectl rollout history deployment/nginx --revision=1

# Shows the original Pod template.


# STEP 8: INSPECT REVISION 2
kubectl rollout history deployment/nginx --revision=2

# Shows the Pod template from revision 2.


###############################################################################
# 7. PRACTICAL WORKFLOW: COMPARE PREVIOUS AND CURRENT CONFIGURATIONS
###############################################################################

# Scenario:
# Your application worked before an image update.
# After the update, the application started failing.
#
# You want to find out which image was used in the previous revision.


# STEP 1: VIEW HISTORY
kubectl rollout history deployment/nginx

# Identify the revision numbers.


# STEP 2: INSPECT THE PREVIOUS REVISION
kubectl rollout history deployment/nginx --revision=1

# Check the previous image and Pod template configuration.


# STEP 3: INSPECT THE NEWER REVISION
kubectl rollout history deployment/nginx --revision=2

# Check the updated image and other Pod template fields.


# STEP 4: COMPARE THE OUTPUTS
#
# Example:
#
# Revision 1:
#   Image: nginx:1.24
#
# Revision 2:
#   Image: nginx:1.25
#
# You can identify that the container image changed.
#
# IMPORTANT:
# kubectl rollout history displays revision information.
# It does not automatically produce a side-by-side difference report.
#
# You can inspect the revision outputs and compare their Pod templates.


###############################################################################
# 8. PRACTICAL WORKFLOW: VIEW DAEMONSET HISTORY
###############################################################################

# A DaemonSet ensures that Pods run on selected Nodes.
#
# Example:
kubectl rollout history daemonset/fluentd

# Displays rollout history for the fluentd DaemonSet.


# Inspect a particular revision:
kubectl rollout history daemonset/fluentd --revision=3

# Displays the Pod template for revision 3.
#
# Practical scenario:
# You updated the logging agent image and want to inspect
# the configuration used by an earlier revision.


###############################################################################
# 9. PRACTICAL WORKFLOW: VIEW STATEFULSET HISTORY
###############################################################################

# A StatefulSet manages stateful applications such as databases.
#
# Example:
kubectl rollout history statefulset/mysql

# Displays rollout history for the mysql StatefulSet.


# Inspect a specific revision:
kubectl rollout history statefulset/mysql --revision=2

# Displays the Pod template recorded for revision 2.
#
# Practical scenario:
# You updated a database container image or Pod template setting
# and want to inspect an earlier revision.
#
# IMPORTANT:
# StatefulSet rollout and rollback behavior has workload-specific
# considerations.
# Inspect the revision before making changes.


###############################################################################
# 10. -f / --filename
###############################################################################

# Option:
# -f, --filename strings
#
# Specifies a filename, directory or URL identifying the resource
# to retrieve from the Kubernetes API server.
#
# Example file: deployment.yaml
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
#           image: nginx:1.25
#
# View history using the manifest:
kubectl rollout history -f deployment.yaml

# The file identifies the resource whose history you want to view.
#
# IMPORTANT:
# This does not apply the manifest.
# It uses the resource identity to retrieve information from the server.


###############################################################################
# 11. -R / --recursive
###############################################################################

# Option:
# -R, --recursive
#
# Processes the directory specified with -f recursively.
#
# Useful when related manifests are organized in subdirectories.
#
# Example directory:
#
# manifests/
#   |
#   |-- deployment.yaml
#   |-- daemonset.yaml
#   |
#   |-- applications/
#       |
#       |-- api.yaml
#       |-- worker.yaml
#
# Example:
kubectl rollout history \
    -f ./manifests/ \
    --recursive

# kubectl processes resource manifests in the directory tree.
#
# IMPORTANT:
# The files must identify resources that support rollout history.
# This command does not mean that every Kubernetes resource
# has rollout revisions.


###############################################################################
# 12. --kustomize
###############################################################################

# Option:
# -k, --kustomize string
#
# Processes a Kustomization directory.
#
# A Kustomization directory normally contains:
#
# application/
#   |
#   |-- kustomization.yaml
#   |-- deployment.yaml
#   |-- service.yaml
#
# Example:
kubectl rollout history -k ./application/

# The Kustomization directory identifies the resources.
#
# IMPORTANT:
# -k cannot be combined with -f.
# -k cannot be combined with -R.
#
# Use -k for a Kustomization directory.
# Use -f for ordinary resource files or directories.


###############################################################################
# 13. -l / --selector
###############################################################################

# Option:
# -l, --selector string
#
# Specifies a label selector to filter resources.
#
# Supported operators:
#
# = or ==:
#   Label value must equal the specified value.
#
# !=:
#   Label value must not equal the specified value.
#
# in:
#   Label value must be one of the specified values.
#
# notin:
#   Label value must not be one of the specified values.
#
# Multiple label requirements are combined using AND.
#
# EXAMPLE 1: SELECT ONE LABEL VALUE
kubectl rollout history deployments \
    -l app=nginx

# Displays rollout history for matching Deployments.


# EXAMPLE 2: SELECT MULTIPLE LABELS
kubectl rollout history deployments \
    -l app=nginx,environment=production

# Both conditions must match:
#
# app=nginx
# AND
# environment=production


# EXAMPLE 3: USE NOT EQUAL
kubectl rollout history deployments \
    -l environment!=development

# Selects Deployments whose environment label is not development.


# EXAMPLE 4: USE IN
kubectl rollout history deployments \
    -l 'environment in (production,staging)'

# Selects Deployments whose environment label is production
# or staging.


# EXAMPLE 5: USE NOTIN
kubectl rollout history deployments \
    -l 'environment notin (development,test)'

# Selects Deployments whose environment label is not development
# and not test.
#
# IMPORTANT:
# The resource selector filters which resources are selected.
# It does not select individual rollout revisions.


###############################################################################
# 14. --revision WITH LABEL SELECTORS
###############################################################################

# You can combine a label selector with a revision number.
#
# Example:
kubectl rollout history deployments \
    -l app=nginx \
    --revision=2

# Selects matching Deployments and requests details for revision 2.
#
# IMPORTANT:
# The requested revision must exist for the selected workload.
# If different selected Deployments have different revision histories,
# the requested revision may not be available for every resource.


###############################################################################
# 15. -o / --output
###############################################################################

# Option:
# -o, --output string
#
# Specifies the output format.
#
# Supported values:
#
# json:
#   JSON output.
#
# yaml:
#   YAML output.
#
# kyaml:
#   Kubernetes YAML output.
#
# name:
#   Resource name and type.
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
#   Uses JSONPath and formats the result as JSON.
#
# jsonpath-file:
#   Uses a JSONPath template file.
#
# EXAMPLE 1: JSON OUTPUT
kubectl rollout history deployment/nginx \
    -o json

# Requests JSON output.


# EXAMPLE 2: YAML OUTPUT
kubectl rollout history deployment/nginx \
    -o yaml

# Requests YAML output.


# EXAMPLE 3: INSPECT A SPECIFIC REVISION AS YAML
kubectl rollout history deployment/nginx \
    --revision=2 \
    -o yaml

# Requests revision details in YAML format.


# EXAMPLE 4: NAME OUTPUT
kubectl rollout history deployment/nginx \
    -o name

# Requests resource name output.
#
# IMPORTANT:
# The default history display is often the easiest format
# for reading revision numbers and change-cause information.
# Use JSON/YAML or templates when you need structured output.


###############################################################################
# 16. --template
###############################################################################

# Option:
# --template string
#
# Specifies a template string or a path to a template file.
#
# Used with:
#   -o=go-template
#   -o=go-template-file
#
# Go templates allow you to select and format fields.
#
# Example:
kubectl rollout history deployment/nginx \
    -o go-template \
    --template='{{.metadata.name}}'

# Prints the resource name when supported by the returned object.
#
# Example using a template file:
kubectl rollout history deployment/nginx \
    -o go-template-file \
    --template=history-template.txt
#
# Practical scenario:
# You want to format the returned information rather than
# display the complete output.


###############################################################################
# 17. --allow-missing-template-keys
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
# It does not control whether a rollout revision exists.
#
# EXAMPLE 1: DEFAULT BEHAVIOR
kubectl rollout history deployment/nginx \
    -o go-template \
    --template='{{.metadata.name}}'

# Missing template keys are allowed by default.


# EXAMPLE 2: DISALLOW MISSING TEMPLATE KEYS
kubectl rollout history deployment/nginx \
    -o go-template \
    --template='{{.metadata.name}}' \
    --allow-missing-template-keys=false

# Missing fields referenced by the template can cause an error.


###############################################################################
# 18. --show-managed-fields
###############################################################################

# Option:
# --show-managed-fields
#
# If true, includes managedFields when printing objects in JSON or YAML.
#
# managedFields:
#   Kubernetes metadata that tracks which managers manage fields.
#
# Example:
kubectl rollout history deployment/nginx \
    --revision=2 \
    -o yaml \
    --show-managed-fields

# Useful when inspecting field ownership information.
#
# IMPORTANT:
# managedFields can make the output much longer.
# This option is mainly useful with JSON or YAML output.


###############################################################################
# 19. -h / --help
###############################################################################

# Option:
# -h, --help
#
# Displays help information for rollout history.
#
# Example:
kubectl rollout history --help


###############################################################################
# 20. UNDERSTAND CHANGE-CAUSE
###############################################################################

# Rollout history may show a CHANGE-CAUSE column.
#
# This column can help explain why a revision was created.
#
# However, it may show:
#
# <none>
#
# This means no useful change-cause description is recorded.
#
# One way to record a change cause is to use:
#
# kubectl annotate deployment nginx \
#     kubernetes.io/change-cause="Updated nginx image to 1.26"
#
# Then inspect history:
kubectl rollout history deployment/nginx

# IMPORTANT:
# The change-cause annotation is metadata.
# Adding or changing this annotation does not itself change
# the Deployment Pod template or create a new rollout revision.
#
# To record meaningful revision information, update the annotation
# as part of your deployment release process.


###############################################################################
# 21. DIFFERENCE BETWEEN ROLLOUT HISTORY AND ROLLOUT STATUS
###############################################################################

# kubectl rollout history:
#
# Shows previous revisions and their configurations.
#
# Example:
kubectl rollout history deployment/nginx


# kubectl rollout status:
#
# Shows whether the current rollout has completed.
#
# Example:
kubectl rollout status deployment/nginx
#
# Remember:
#
# history = What previous revisions were recorded?
#
# status  = Has the current rollout completed?


###############################################################################
# 22. DIFFERENCE BETWEEN ROLLOUT HISTORY AND ROLLOUT UNDO
###############################################################################

# kubectl rollout history:
#
# Inspects previous revisions.
#
# Example:
kubectl rollout history deployment/nginx --revision=1


# kubectl rollout undo:
#
# Rolls back a workload to a previous revision.
#
# Example:
kubectl rollout undo deployment/nginx --to-revision=1
#
# IMPORTANT:
# rollout history only views revision information.
# It does not change the workload.
#
# rollout undo performs an actual rollback.


###############################################################################
# 23. PRACTICAL TROUBLESHOOTING
###############################################################################

# PROBLEM 1:
# No rollout history is available.
#
# Possible reasons:
#   - The workload has not created multiple revisions.
#   - The resource is not a supported workload type.
#   - Previous revision information is no longer retained.
#
# Check the workload:
kubectl get deployment nginx
#
# Check its history:
kubectl rollout history deployment/nginx


# PROBLEM 2:
# A requested revision does not exist.
#
# Example:
kubectl rollout history deployment/nginx --revision=99
#
# Revision 99 may not exist.
#
# First list available revisions:
kubectl rollout history deployment/nginx
#
# Then inspect an existing revision:
kubectl rollout history deployment/nginx --revision=2


# PROBLEM 3:
# Change-cause shows <none>.
#
# Reason:
# A useful change-cause annotation may not have been recorded.
#
# Inspect the Deployment:
kubectl get deployment nginx -o yaml
#
# You can record a description:
kubectl annotate deployment nginx \
    kubernetes.io/change-cause="Updated nginx image to 1.26"


# PROBLEM 4:
# An image changed but no new revision appeared.
#
# Check whether the Pod template actually changed:
kubectl get deployment nginx -o yaml
#
# A Deployment revision is normally created when its Pod template changes.
# Changing metadata outside the Pod template does not normally create
# a new revision.


# PROBLEM 5:
# Old revisions are missing.
#
# Deployment revision history is subject to its revision history limit.
#
# Inspect the Deployment:
kubectl get deployment nginx -o yaml
#
# Look for:
#
# spec:
#   revisionHistoryLimit: 10
#
# This setting controls how many old ReplicaSets are retained
# for Deployment revision history.
#
# IMPORTANT:
# Older revisions may no longer be available after cleanup.
# Do not assume every historical revision is retained indefinitely.


###############################################################################
# 24. QUICK REFERENCE
###############################################################################

# View Deployment rollout history:
kubectl rollout history deployment/nginx

# View a specific Deployment revision:
kubectl rollout history deployment/nginx --revision=2

# View DaemonSet rollout history:
kubectl rollout history daemonset/fluentd

# View a specific DaemonSet revision:
kubectl rollout history daemonset/fluentd --revision=3

# View StatefulSet rollout history:
kubectl rollout history statefulset/mysql

# View a specific StatefulSet revision:
kubectl rollout history statefulset/mysql --revision=2

# Identify resource using a manifest:
kubectl rollout history -f deployment.yaml

# Process a directory recursively:
kubectl rollout history -f ./manifests/ -R

# Process a Kustomization directory:
kubectl rollout history -k ./application/

# Filter Deployments by label:
kubectl rollout history deployments -l app=nginx

# Filter using multiple labels:
kubectl rollout history deployments \
    -l app=nginx,environment=production

# Request a specific revision for matching Deployments:
kubectl rollout history deployments \
    -l app=nginx \
    --revision=2

# Request YAML output:
kubectl rollout history deployment/nginx -o yaml

# Include managed fields:
kubectl rollout history deployment/nginx \
    --revision=2 \
    -o yaml \
    --show-managed-fields

# Display help:
kubectl rollout history --help


###############################################################################
# FINAL REMINDER
###############################################################################

# kubectl rollout history helps you inspect previous workload revisions.
#
# IMPORTANT OPTIONS:
#
# --revision:
#   Displays details of a particular revision.
#
# -f / --filename:
#   Identifies a resource using a file, directory or URL.
#
# -k / --kustomize:
#   Processes a Kustomization directory.
#
# -R / --recursive:
#   Processes resource files recursively.
#
# -l / --selector:
#   Filters resources using labels.
#
# -o / --output:
#   Selects the output format.
#
# --template:
#   Formats output using a template.
#
# --allow-missing-template-keys:
#   Controls missing-key errors in Go templates and JSONPath.
#
# --show-managed-fields:
#   Includes managedFields in JSON/YAML output.
#
# KEY POINTS:
#
# 1. Rollout history displays recorded revisions.
#
# 2. --revision lets you inspect a specific revision.
#
# 3. A Deployment revision normally changes when its Pod template changes.
#
# 4. Change-cause may be empty if no description was recorded.
#
# 5. Old Deployment revisions may be removed according to
#    revisionHistoryLimit.
#
# 6. Rollout history does not perform a rollback.
#
# BASIC WORKFLOW:
#
#   1. View history:
#        kubectl rollout history deployment/nginx
#
#   2. Inspect an earlier revision:
#        kubectl rollout history deployment/nginx --revision=1
#
#   3. Inspect another revision:
#        kubectl rollout history deployment/nginx --revision=2
#
#   4. If a rollback is required:
#        kubectl rollout undo deployment/nginx --to-revision=1
#
# Remember:
# ROLLOUT HISTORY = Inspect previous workload revisions and configurations.
###############################################################################
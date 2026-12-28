#!/bin/bash

#####################################################################
# KUBECTL ROLLOUT UNDO
#
# PURPOSE:
#   Roll back a Kubernetes workload to a previous rollout revision.
#
# HOW IT WORKS:
#   Kubernetes keeps rollout history for supported workload resources.
#   The undo command restores the Pod template from a previous revision.
#
# COMMON USE CASES:
#   - A newly deployed application version has bugs.
#   - New Pods are crashing.
#   - An application update caused unexpected behavior.
#   - You want to restore a previously working Deployment version.
#
# IMPORTANT:
#   Rollback changes the workload's Pod template.
#   Kubernetes then performs a rollout to replace Pods as needed.
#####################################################################


#####################################################################
# 1. BASIC SYNTAX
#####################################################################

# General syntax:
#
# kubectl rollout undo (TYPE NAME | TYPE/NAME) [flags]
#
# TYPE identifies the workload type.
# NAME identifies the workload.
#
# Examples:
#   deployment/nginx
#   daemonset/my-daemonset
#   statefulset/my-statefulset


#####################################################################
# 2. ROLLBACK TO THE PREVIOUS DEPLOYMENT REVISION
#####################################################################

# Roll back the nginx Deployment to its previous revision:
kubectl rollout undo deployment/nginx

# What happens?
# - Kubernetes identifies the previous available rollout revision.
# - The previous Pod template is restored.
# - The Deployment controller starts a new rollout.
# - Pods are replaced according to the Deployment update strategy.
#
# Example scenario:
# You deployed nginx:1.27.
# The new version has an application issue.
# You want to return to the previous working Pod template.
#
# Use rollout undo to restore the previous revision.


#####################################################################
# 3. VIEW ROLLOUT HISTORY BEFORE ROLLBACK
#####################################################################

# Display Deployment rollout history:
kubectl rollout history deployment/nginx

# Example output:
#
# REVISION  CHANGE-CAUSE
# 1         Initial deployment
# 2         Updated nginx image
# 3         Updated application
#
# This helps you understand which revisions are available.
#
# IMPORTANT:
# Kubernetes does not necessarily retain every historical revision.
# Old revisions may be removed according to the workload's
# revision history retention settings.


#####################################################################
# 4. VIEW DETAILS OF A SPECIFIC REVISION
#####################################################################

# Display details of revision 2:
kubectl rollout history deployment/nginx --revision=2

# This helps you inspect the Pod template stored in that revision.
#
# Example:
# You want to check which container image was used in revision 2
# before deciding whether to roll back to it.


#####################################################################
# 5. ROLLBACK TO A SPECIFIC REVISION
#####################################################################

# Roll back a DaemonSet to revision 3:
kubectl rollout undo daemonset/abc --to-revision=3

# Roll back a Deployment to revision 2:
kubectl rollout undo deployment/nginx --to-revision=2

# Roll back a StatefulSet to revision 1:
kubectl rollout undo statefulset/database --to-revision=1

# What does --to-revision do?
# - Specifies the historical revision to restore.
# - The specified revision must be available in rollout history.
#
# If --to-revision is not specified:
# - The default is 0.
# - Kubernetes selects the previous available revision.
#
# IMPORTANT:
# Revision numbers belong to the workload's rollout history.
# They are not container image tags or Pod numbers.


#####################################################################
# 6. DRY-RUN BEFORE ROLLBACK
#####################################################################

# Client-side dry-run:
kubectl rollout undo deployment/nginx --dry-run=client

# Server-side dry-run:
kubectl rollout undo deployment/nginx --dry-run=server

# What is dry-run?
# It allows you to preview or validate an operation without
# permanently applying the rollback.
#
# Available values:
#
# none:
#   Default behavior.
#   Perform the actual rollback.
#
# client:
#   Print the object that would be sent without sending it.
#
# server:
#   Submit the request to the API server for processing and validation,
#   but do not persist the resource.
#
# Example:
kubectl rollout undo deployment/nginx --dry-run=server
#
# IMPORTANT:
# Dry-run does not actually roll back the Deployment.
# Use the normal command when you are ready to perform the rollback.


#####################################################################
# 7. CHECK ROLLBACK PROGRESS
#####################################################################

# Roll back the Deployment:
kubectl rollout undo deployment/nginx

# Monitor rollback progress:
kubectl rollout status deployment/nginx

# Check Deployment:
kubectl get deployment nginx

# Check Pods:
kubectl get pods -l app=nginx

# Watch Pods:
kubectl get pods -l app=nginx -w

# Inspect Deployment details:
kubectl describe deployment nginx

# Check application logs if necessary:
kubectl logs deployment/nginx


#####################################################################
# 8. OPTIONS AND FLAGS
#####################################################################

# ---------------------------------------------------------------
# --allow-missing-template-keys
# Default: true
# ---------------------------------------------------------------
#
# Controls how missing fields or map keys are handled in templates.
#
# When true:
#   Ignore errors caused by missing fields or keys in a template.
#
# When false:
#   Missing fields or keys can cause template processing to fail.
#
# This option only applies to Go-template and JSONPath output formats.
#
# Example:
kubectl rollout undo deployment/nginx \
  -o go-template \
  --template='{{.metadata.name}}'
#
# This option affects template processing, not rollback behavior.


# ---------------------------------------------------------------
# --dry-run
# Default: "none"
# ---------------------------------------------------------------
#
# Controls whether the rollback is actually performed.
#
# Available values:
#   none    = Perform the actual rollback.
#   client  = Print the object without sending it.
#   server  = Send the request for server-side processing without saving.
#
# Examples:
kubectl rollout undo deployment/nginx --dry-run=client

kubectl rollout undo deployment/nginx --dry-run=server

kubectl rollout undo deployment/nginx --dry-run=none
#
# Use dry-run when you want to preview or validate an operation
# before making an actual change.


# ---------------------------------------------------------------
# -f, --filename
# ---------------------------------------------------------------
#
# Identifies resources using a manifest file, directory, or URL.
#
# Example:
kubectl rollout undo -f deployment.yaml
#
# Example:
kubectl rollout undo -f ./manifests/
#
# The file identifies the resource to roll back.
# The rollback is performed against the resource on the server.


# ---------------------------------------------------------------
# -h, --help
# ---------------------------------------------------------------
#
# Displays help information for the undo command.
#
# Example:
kubectl rollout undo --help


# ---------------------------------------------------------------
# -k, --kustomize
# ---------------------------------------------------------------
#
# Processes resources from a Kustomize directory.
#
# Example:
kubectl rollout undo -k ./kustomize/
#
# Kustomize helps organize and customize Kubernetes manifests.
#
# IMPORTANT:
# This flag cannot be used together with:
#   -f, --filename
#   -R, --recursive


# ---------------------------------------------------------------
# -o, --output
# ---------------------------------------------------------------
#
# Specifies the output format.
#
# Supported formats:
#
# json
#   Display resource information as JSON.
#
# yaml
#   Display resource information as YAML.
#
# kyaml
#   Display output using Kubernetes YAML formatting.
#
# name
#   Display the resource name and type.
#
# go-template
#   Format output using a Go template.
#
# go-template-file
#   Read a Go template from a file.
#
# template
#   Use a template format.
#
# templatefile
#   Read a template from a file.
#
# jsonpath
#   Extract fields using JSONPath.
#
# jsonpath-as-json
#   Extract fields and return JSON-formatted output.
#
# jsonpath-file
#   Read JSONPath instructions from a file.
#
# Examples:
kubectl rollout undo deployment/nginx -o yaml

kubectl rollout undo deployment/nginx -o json

kubectl rollout undo deployment/nginx -o name
#
# Output formatting controls how resource information is displayed.
# It does not change which revision is selected.


# ---------------------------------------------------------------
# -R, --recursive
# ---------------------------------------------------------------
#
# Processes directories specified with -f recursively.
#
# Example:
kubectl rollout undo -f ./manifests/ -R
#
# Useful when manifests are organized in nested directories.
#
# Only resources that support rollout undo can be rolled back.


# ---------------------------------------------------------------
# -l, --selector
# ---------------------------------------------------------------
#
# Filters resources using labels.
#
# Supported operators:
#   =       Equal to
#   ==      Equal to
#   !=      Not equal to
#   in      Value must be in a set
#   notin   Value must not be in a set
#
# Example:
kubectl rollout undo deployment -l app=nginx
#
# Example with multiple conditions:
kubectl rollout undo deployment \
  -l 'app=nginx,environment=production'
#
# Example using the in operator:
kubectl rollout undo deployment \
  -l 'environment in (test,staging)'
#
# Multiple comma-separated conditions are combined using AND.
#
# IMPORTANT:
# A selector may match multiple Deployments.
# Check the matching resources carefully before performing rollback.


# ---------------------------------------------------------------
# --show-managed-fields
# ---------------------------------------------------------------
#
# Includes managedFields when displaying resources in JSON or YAML.
#
# Example:
kubectl rollout undo deployment/nginx \
  -o yaml \
  --show-managed-fields
#
# managedFields contains information about field ownership and
# the managers that have modified resource fields.
#
# Useful for debugging field ownership.
# Usually not needed for everyday rollback operations.


# ---------------------------------------------------------------
# --template
# ---------------------------------------------------------------
#
# Specifies a template string or a template file.
# Used with Go-template output formats.
#
# Example:
kubectl rollout undo deployment/nginx \
  -o go-template \
  --template='{{.metadata.name}}'
#
# Prints the Deployment name.
#
# Another example:
kubectl rollout undo deployment/nginx \
  -o go-template \
  --template='{{.spec.replicas}}'
#
# Prints the desired replica count when that field is present.


# ---------------------------------------------------------------
# --to-revision
# ---------------------------------------------------------------
#
# Specifies the historical revision to roll back to.
#
# Default:
#   0
#
# Meaning:
#   0 = Previous available revision.
#   1 = Revision 1.
#   2 = Revision 2.
#   3 = Revision 3.
#
# Examples:
kubectl rollout undo deployment/nginx --to-revision=2

kubectl rollout undo daemonset/abc --to-revision=3

kubectl rollout undo statefulset/database --to-revision=1
#
# Use this when you know exactly which historical revision you want.
#
# The selected revision must still exist in the workload's history.


#####################################################################
# 9. PRACTICAL ROLLBACK WORKFLOW
#####################################################################

# SCENARIO:
# You deployed a new application image.
# The new version is not working correctly.
# You want to restore the previous version.

# Step 1: Check the Deployment:
kubectl get deployment nginx

# Step 2: View rollout history:
kubectl rollout history deployment/nginx

# Step 3: Inspect the previous revision:
kubectl rollout history deployment/nginx --revision=2

# Step 4: Roll back to the previous revision:
kubectl rollout undo deployment/nginx

# Step 5: Monitor rollback:
kubectl rollout status deployment/nginx

# Step 6: Verify the Deployment:
kubectl get deployment nginx

# Step 7: Check the running Pods:
kubectl get pods -l app=nginx

# Step 8: Verify the container image:
kubectl get deployment nginx \
  -o jsonpath='{.spec.template.spec.containers[*].image}{"\n"}'


#####################################################################
# 10. ROLLBACK TO A SPECIFIC REVISION WORKFLOW
#####################################################################

# Step 1: Display revision history:
kubectl rollout history deployment/nginx

# Step 2: Inspect revision 2:
kubectl rollout history deployment/nginx --revision=2

# Step 3: Roll back specifically to revision 2:
kubectl rollout undo deployment/nginx --to-revision=2

# Step 4: Monitor the rollout:
kubectl rollout status deployment/nginx

# Step 5: Verify the current image:
kubectl get deployment nginx \
  -o jsonpath='{.spec.template.spec.containers[*].image}{"\n"}'


#####################################################################
# 11. IMPORTANT: ROLLBACK DOES NOT RESTORE EVERYTHING
#####################################################################

# Rollout undo primarily restores the historical Pod template.
#
# It does not mean that the entire Kubernetes resource is restored
# to its complete historical state.
#
# For example, do not assume it restores:
# - Previous ConfigMap contents.
# - Previous Secret contents.
# - Previous Service configuration.
# - Previous PVC data.
# - Previous database contents.
# - Every field changed outside the Pod template.
#
# If an application depends on external configuration or database
# changes, those may need separate recovery steps.
#
# IMPORTANT:
# Always inspect the historical revision and understand its
# dependencies before rolling back production workloads.


#####################################################################
# 12. ROLLBACK VS RESTART VS UPDATE
#####################################################################

# Rollback:
kubectl rollout undo deployment/nginx
#
# Restores a previous available Pod template revision.


# Restart:
kubectl rollout restart deployment/nginx
#
# Triggers a new rollout without selecting an older revision.


# Update image:
kubectl set image deployment/nginx nginx=nginx:1.27
#
# Changes the container image in the Pod template.


# View history:
kubectl rollout history deployment/nginx
#
# Displays available rollout revisions.


# Monitor rollout:
kubectl rollout status deployment/nginx
#
# Watches the current rollout until it completes.


#####################################################################
# 13. IMPORTANT PRODUCTION NOTES
#####################################################################

# 1. Inspect rollout history before choosing a revision.
#
# 2. A revision must still be available to roll back to.
#
# 3. The default --to-revision=0 selects the previous available
#    revision.
#
# 4. Rollback triggers a new rollout; it does not instantly replace
#    every Pod at the same time.
#
# 5. The workload's update strategy determines how Pods are replaced.
#
# 6. Check application health after rollback.
#
# 7. Rollback does not automatically reverse database migrations
#    or changes to external configuration.
#
# 8. Be careful when rolling back production StatefulSets because
#    applications may depend on persistent data and version-specific
#    storage behavior.
#
# 9. If a Deployment is paused, resume it before expecting its
#    controller to carry out rollout changes.
#
# 10. A rollback itself creates a new rollout revision representing
#     the restored Pod template. It does not simply erase the
#     newer revision from history.


#####################################################################
# 14. QUICK REFERENCE
#####################################################################

# Roll back to the previous Deployment revision:
kubectl rollout undo deployment/nginx

# Roll back to a specific Deployment revision:
kubectl rollout undo deployment/nginx --to-revision=2

# Roll back a DaemonSet:
kubectl rollout undo daemonset/abc

# Roll back a StatefulSet:
kubectl rollout undo statefulset/database

# Preview using client-side dry-run:
kubectl rollout undo deployment/nginx --dry-run=client

# Validate using server-side dry-run:
kubectl rollout undo deployment/nginx --dry-run=server

# View rollout history:
kubectl rollout history deployment/nginx

# Inspect a specific revision:
kubectl rollout history deployment/nginx --revision=2

# Monitor rollback:
kubectl rollout status deployment/nginx

# Check Deployment:
kubectl get deployment nginx

# Get help:
kubectl rollout undo --help


#####################################################################
# END OF KUBECTL ROLLOUT UNDO GUIDE
#####################################################################
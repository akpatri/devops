#!/bin/bash

#####################################################################
# KUBECTL ROLLOUT RESUME
#
# PURPOSE:
#   Resume a previously paused Kubernetes resource.
#
# HOW IT WORKS:
#   A paused resource is not reconciled by its controller.
#   When you resume it, the controller is allowed to reconcile it again.
#
# IMPORTANT:
#   Currently, only Deployments support being resumed.
#
#   If you made changes to a Deployment while it was paused,
#   those pending changes can now be rolled out.
#####################################################################


#####################################################################
# 1. BASIC SYNTAX
#####################################################################

# General syntax:
#
# kubectl rollout resume RESOURCE
#
# RESOURCE identifies the Kubernetes resource to resume.
#
# Example:
#   deployment/nginx


#####################################################################
# 2. RESUME A PAUSED DEPLOYMENT
#####################################################################

# Resume the nginx Deployment:
kubectl rollout resume deployment/nginx

# What happens?
# - Kubernetes removes the paused state from the Deployment.
# - The Deployment controller can reconcile the resource again.
# - Pending Pod-template changes can now be rolled out.
#
# Example scenario:
# You paused a Deployment before making several updates.
# Now you are ready to allow Kubernetes to apply those changes.


#####################################################################
# 3. CHECK WHETHER THE DEPLOYMENT IS PAUSED
#####################################################################

# Display the Deployment:
kubectl get deployment nginx

# Check the paused field:
kubectl get deployment nginx \
  -o jsonpath='{.spec.paused}{"\n"}'

# Expected result:
#
# true  = Deployment is paused.
# false = Deployment is not paused.
#
# If the field is empty, it may not be explicitly set.
# An omitted paused field is treated as false.


#####################################################################
# 4. COMPLETE PAUSE AND RESUME WORKFLOW
#####################################################################

# Step 1: Pause the Deployment:
kubectl rollout pause deployment/nginx

# Step 2: Verify that it is paused:
kubectl get deployment nginx \
  -o jsonpath='{.spec.paused}{"\n"}'

# Step 3: Change the container image while paused:
kubectl set image deployment/nginx nginx=nginx:1.27

# The Pod-template change is recorded, but the paused Deployment
# does not roll out the change yet.

# Step 4: Resume the Deployment:
kubectl rollout resume deployment/nginx

# Step 5: Monitor the rollout:
kubectl rollout status deployment/nginx

# Step 6: Check the Pods:
kubectl get pods

# Result:
# The Deployment controller can now roll out the pending changes.


#####################################################################
# 5. CHECK ROLLOUT STATUS AFTER RESUMING
#####################################################################

# Check whether the Deployment rollout has completed:
kubectl rollout status deployment/nginx

# Display the Deployment:
kubectl get deployment nginx

# Display Pods:
kubectl get pods -l app=nginx

# Watch Pods as they change:
kubectl get pods -l app=nginx -w

# View detailed Deployment information:
kubectl describe deployment nginx

# IMPORTANT:
# Resuming allows reconciliation to continue.
# It does not guarantee that the rollout will succeed.
# Check events, readiness, and application logs if problems occur.


#####################################################################
# 6. OPTIONS AND FLAGS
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
kubectl rollout resume deployment/nginx \
  -o go-template \
  --template='{{.metadata.name}}'
#
# This option affects template processing, not the resume operation.


# ---------------------------------------------------------------
# --field-manager
# Default: "kubectl-rollout"
# ---------------------------------------------------------------
#
# Specifies the manager name used to track field ownership.
#
# Example:
kubectl rollout resume deployment/nginx \
  --field-manager=maintenance-tool
#
# Kubernetes tracks which manager owns or manages resource fields.
# This can help when investigating field ownership.
#
# The default manager name is kubectl-rollout.


# ---------------------------------------------------------------
# -f, --filename
# ---------------------------------------------------------------
#
# Identifies the resource using a manifest file, directory, or URL.
#
# Example:
kubectl rollout resume -f deployment.yaml
#
# Example:
kubectl rollout resume -f ./manifests/
#
# The manifest identifies the resource to resume.
# The operation is performed against the resource on the server.


# ---------------------------------------------------------------
# -h, --help
# ---------------------------------------------------------------
#
# Displays help information for the resume command.
#
# Example:
kubectl rollout resume --help


# ---------------------------------------------------------------
# -k, --kustomize
# ---------------------------------------------------------------
#
# Processes resources from a Kustomize directory.
#
# Example:
kubectl rollout resume -k ./kustomize/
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
kubectl rollout resume deployment/nginx -o yaml

kubectl rollout resume deployment/nginx -o json

kubectl rollout resume deployment/nginx -o name
#
# Output format controls how resource information is displayed.
# It does not change the resume behavior.


# ---------------------------------------------------------------
# -R, --recursive
# ---------------------------------------------------------------
#
# Processes directories specified with -f recursively.
#
# Example:
kubectl rollout resume -f ./manifests/ -R
#
# Useful when manifests are organized in nested directories.
#
# Only resources supported by rollout resume can be resumed.
# Currently, that means Deployments.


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
kubectl rollout resume deployment -l app=nginx
#
# Example with multiple conditions:
kubectl rollout resume deployment \
  -l 'app=nginx,environment=production'
#
# Example using the in operator:
kubectl rollout resume deployment \
  -l 'environment in (test,staging)'
#
# Multiple comma-separated conditions are combined using AND.
#
# Be careful when using selectors because multiple Deployments
# may match the same selector.


# ---------------------------------------------------------------
# --show-managed-fields
# ---------------------------------------------------------------
#
# Includes managedFields when displaying resources in JSON or YAML.
#
# Example:
kubectl rollout resume deployment/nginx \
  -o yaml \
  --show-managed-fields
#
# managedFields contains information about field ownership and
# the managers that have modified fields.
#
# Useful for debugging field ownership.
# Usually not needed for everyday operations.


# ---------------------------------------------------------------
# --template
# ---------------------------------------------------------------
#
# Specifies a template string or a template file.
# Used with Go-template output formats.
#
# Example:
kubectl rollout resume deployment/nginx \
  -o go-template \
  --template='{{.metadata.name}}'
#
# Prints the Deployment name.
#
# Another example:
kubectl rollout resume deployment/nginx \
  -o go-template \
  --template='{{.spec.paused}}'
#
# Prints the paused field when it is present in the returned
# resource representation.


#####################################################################
# 7. PAUSE VS RESUME
#####################################################################

# Pause a Deployment:
kubectl rollout pause deployment/nginx
#
# Stops the Deployment controller from reconciling changes.


# Resume a Deployment:
kubectl rollout resume deployment/nginx
#
# Allows the Deployment controller to reconcile changes again.
#
# Remember:
#
# PAUSE:
#   Temporarily prevents new Deployment changes from being rolled out.
#
# RESUME:
#   Allows the controller to apply pending changes and continue
#   normal reconciliation.


#####################################################################
# 8. COMMON SCENARIOS
#####################################################################

# Scenario 1:
# You paused a Deployment during maintenance.
# Maintenance is complete, so resume it:
kubectl rollout resume deployment/nginx


# Scenario 2:
# You want to resume all Deployments matching a label:
kubectl rollout resume deployment -l app=nginx


# Scenario 3:
# You resumed a Deployment and want to check progress:
kubectl rollout status deployment/nginx


# Scenario 4:
# You want to confirm that the Deployment is no longer paused:
kubectl get deployment nginx \
  -o jsonpath='{.spec.paused}{"\n"}'


#####################################################################
# 9. IMPORTANT PRODUCTION NOTES
#####################################################################

# 1. Currently, only Deployments support rollout resume.
#
# 2. Resume a Deployment that has previously been paused.
#
# 3. Resuming allows its controller to reconcile the resource again.
#
# 4. Changes made while paused may be rolled out after resuming.
#
# 5. Resuming does not guarantee that the rollout will succeed.
#    Check rollout status and Pod health.
#
# 6. If several changes were made while paused, review the resulting
#    Pod template before resuming a production Deployment.
#
# 7. Resume does not mean "restart every Pod immediately."
#    Kubernetes follows the Deployment's rollout strategy.


#####################################################################
# 10. QUICK REFERENCE
#####################################################################

# Resume one Deployment:
kubectl rollout resume deployment/nginx

# Resume Deployments matching a label:
kubectl rollout resume deployment -l app=nginx

# Resume using a manifest:
kubectl rollout resume -f deployment.yaml

# Resume using Kustomize:
kubectl rollout resume -k ./kustomize/

# Check whether Deployment is paused:
kubectl get deployment nginx \
  -o jsonpath='{.spec.paused}{"\n"}'

# Check rollout progress:
kubectl rollout status deployment/nginx

# View Deployment details:
kubectl describe deployment nginx

# Get help:
kubectl rollout resume --help


#####################################################################
# END OF KUBECTL ROLLOUT RESUME GUIDE
#####################################################################
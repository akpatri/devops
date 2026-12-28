#!/bin/bash

#####################################################################
# KUBECTL ROLLOUT PAUSE
#
# PURPOSE:
#   Pause a supported Kubernetes resource so its controller stops
#   applying new changes to it.
#
# IMPORTANT:
#   Currently, only Deployments support being paused.
#
#   Pausing does NOT stop existing Pods or interrupt the application.
#   Existing Pods continue running normally.
#   New Deployment updates will not take effect until the Deployment
#   is resumed.
#
#   Use "kubectl rollout resume" to resume the Deployment.
#####################################################################


#####################################################################
# 1. BASIC SYNTAX
#####################################################################

# General syntax:
#
# kubectl rollout pause RESOURCE
#
# RESOURCE identifies the Kubernetes resource to pause.
#
# Examples of resource identification:
#   deployment/nginx
#   deployment my-app
#
# Currently, use this command with Deployments.


#####################################################################
# 2. BASIC EXAMPLE
#####################################################################

# Pause the nginx Deployment:
kubectl rollout pause deployment/nginx

# What happens?
# - The Deployment is marked as paused.
# - Existing Pods continue running.
# - The application continues serving requests.
# - New changes to the Deployment's Pod template are not rolled out.
#
# Example scenario:
# You are investigating a production issue and want to prevent
# new Deployment updates from being rolled out temporarily.


#####################################################################
# 3. CHECK WHETHER THE DEPLOYMENT IS PAUSED
#####################################################################

# Display the Deployment:
kubectl get deployment nginx

# Display detailed Deployment information:
kubectl describe deployment nginx

# Inspect the paused field:
kubectl get deployment nginx -o jsonpath='{.spec.paused}{"\n"}'

# Expected result when paused:
# true
#
# Expected result when not paused:
# false, or an empty value if the field is not explicitly set.


#####################################################################
# 4. RESUME A PAUSED DEPLOYMENT
#####################################################################

# Resume the Deployment:
kubectl rollout resume deployment/nginx

# After resuming:
# - The Deployment controller can reconcile the Deployment again.
# - Pending Pod-template changes can be rolled out.
#
# Check rollout progress:
kubectl rollout status deployment/nginx


#####################################################################
# 5. PRACTICAL WORKFLOW
#####################################################################

# Step 1: Pause the Deployment.
kubectl rollout pause deployment/nginx

# Step 2: Verify that it is paused.
kubectl get deployment nginx -o jsonpath='{.spec.paused}{"\n"}'

# Step 3: Make a Deployment Pod-template change.
# This example changes the container image.
kubectl set image deployment/nginx nginx=nginx:1.27

# Note:
# The Deployment's new Pod-template change is recorded, but the
# paused Deployment does not roll out that change yet.

# Step 4: Resume the Deployment.
kubectl rollout resume deployment/nginx

# Step 5: Watch the rollout.
kubectl rollout status deployment/nginx

# Step 6: Check the resulting Pods.
kubectl get pods


#####################################################################
# 6. OPTIONS AND FLAGS
#####################################################################

# ---------------------------------------------------------------
# --allow-missing-template-keys
# Default: true
# ---------------------------------------------------------------
#
# Example:
kubectl rollout pause deployment/nginx \
  -o go-template='{{.metadata.name}}'
#
# When true:
# - Ignore errors caused by missing fields or map keys in a template.
#
# When false:
# - Missing fields or keys in the template can produce an error.
#
# IMPORTANT:
# This option only applies to Go-template and JSONPath output formats.
# It does not affect whether the Deployment can be paused.


# ---------------------------------------------------------------
# --field-manager
# Default: "kubectl-rollout"
# ---------------------------------------------------------------
#
# Example:
kubectl rollout pause deployment/nginx \
  --field-manager=deployment-maintenance
#
# Identifies the manager used to track field ownership in Kubernetes.
#
# Useful when tracking which tool or user manages changes to fields.
#
# The default manager name is kubectl-rollout.


# ---------------------------------------------------------------
# -f, --filename
# ---------------------------------------------------------------
#
# Identifies the resource using a manifest file, directory, or URL.
#
# Example:
kubectl rollout pause -f deployment.yaml
#
# Example with a manifest in a directory:
kubectl rollout pause -f ./manifests/deployment.yaml
#
# The manifest identifies the resource to pause.
# The operation is performed against the resource on the server.


# ---------------------------------------------------------------
# -h, --help
# ---------------------------------------------------------------
#
# Displays help information for the pause command.
#
# Example:
kubectl rollout pause --help


# ---------------------------------------------------------------
# -k, --kustomize
# ---------------------------------------------------------------
#
# Processes a Kustomize directory to identify resources.
#
# Example:
kubectl rollout pause -k ./kustomize/
#
# IMPORTANT:
# This flag cannot be used together with:
# -f, --filename
# -R, --recursive


# ---------------------------------------------------------------
# -o, --output
# ---------------------------------------------------------------
#
# Specifies the output format.
#
# Supported formats:
#
# json
#   Display output as JSON.
#
# yaml
#   Display output as YAML.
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
kubectl rollout pause deployment/nginx -o yaml

kubectl rollout pause deployment/nginx -o json

kubectl rollout pause deployment/nginx -o name
#
# Output formatting controls how the resulting resource information
# is displayed. It does not change the pause operation itself.


# ---------------------------------------------------------------
# -R, --recursive
# ---------------------------------------------------------------
#
# Processes directories specified with -f recursively.
#
# Example:
kubectl rollout pause -f ./manifests/ -R
#
# Useful when manifests are organized into nested directories.
#
# Only resources supported by rollout pause can actually be paused.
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
kubectl rollout pause deployment -l app=nginx
#
# Example with multiple label conditions:
kubectl rollout pause deployment \
  -l 'app=nginx,environment=production'
#
# Example using the in operator:
kubectl rollout pause deployment \
  -l 'environment in (test,staging)'
#
# Multiple comma-separated conditions are combined using AND.
#
# IMPORTANT:
# The selector identifies matching Deployments.
# Be careful when using selectors because multiple resources may match.


# ---------------------------------------------------------------
# --show-managed-fields
# ---------------------------------------------------------------
#
# Includes managedFields when printing resources in JSON or YAML.
#
# Example:
kubectl rollout pause deployment/nginx \
  -o yaml \
  --show-managed-fields
#
# managedFields contains information about field ownership and
# the managers that have modified fields.
#
# Useful for debugging Kubernetes field ownership.
# Usually not needed for everyday Deployment management.


# ---------------------------------------------------------------
# --template
# ---------------------------------------------------------------
#
# Specifies a template string or template file.
# Used with Go-template output formats.
#
# Example:
kubectl rollout pause deployment/nginx \
  -o go-template \
  --template='{{.metadata.name}}'
#
# This prints the Deployment name.
#
# Another example:
kubectl rollout pause deployment/nginx \
  -o go-template \
  --template='{{.spec.paused}}'
#
# This prints the paused field when it is present in the returned
# resource representation.


#####################################################################
# 7. IMPORTANT DIFFERENCE: PAUSE VS SCALE
#####################################################################

# Pause a Deployment:
kubectl rollout pause deployment/nginx

# This does NOT stop existing Pods.
# It prevents the Deployment controller from applying new changes
# while the Deployment is paused.
#
# Scale a Deployment to zero:
kubectl scale deployment/nginx --replicas=0
#
# This requests that the Deployment run zero replicas.
# It is different from pausing and can stop the application.
#
# Remember:
# PAUSE = Stop Deployment reconciliation of changes.
# SCALE  = Change the desired number of running replicas.


#####################################################################
# 8. IMPORTANT NOTES
#####################################################################

# 1. Only Deployments currently support rollout pause.
#
# 2. Pausing does not stop existing Pods.
#
# 3. New Pod-template changes do not roll out while paused.
#
# 4. Use "kubectl rollout resume" to allow reconciliation again.
#
# 5. A paused Deployment can accumulate changes that are applied
#    after it is resumed.
#
# 6. Be careful when pausing production Deployments. Changes made
#    while paused may be rolled out together after resuming.
#
# 7. Pause is not a replacement for scaling, deleting Pods, or
#    stopping an application.


#####################################################################
# 9. QUICK REFERENCE
#####################################################################

# Pause a Deployment:
kubectl rollout pause deployment/nginx

# Check whether it is paused:
kubectl get deployment nginx \
  -o jsonpath='{.spec.paused}{"\n"}'

# View Deployment details:
kubectl describe deployment nginx

# Resume a Deployment:
kubectl rollout resume deployment/nginx

# Monitor rollout:
kubectl rollout status deployment/nginx

# List Deployments:
kubectl get deployments


#####################################################################
# END OF KUBECTL ROLLOUT PAUSE GUIDE
#####################################################################
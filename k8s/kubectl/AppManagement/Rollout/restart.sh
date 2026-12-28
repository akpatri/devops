#!/bin/bash

#####################################################################
# KUBECTL ROLLOUT RESTART
#
# PURPOSE:
#   Restart a Kubernetes resource by triggering a new rollout.
#
# HOW IT WORKS:
#   For supported workload resources, kubectl updates the Pod template
#   with a restart timestamp. The workload controller then creates
#   replacement Pods according to its rollout strategy.
#
#   This is commonly used when:
#   - An application is stuck or behaving unexpectedly.
#   - Pods need to be recreated.
#   - An application must reload configuration from a mounted ConfigMap
#     or Secret.
#
# IMPORTANT:
#   Restart does not simply reboot the existing container.
#   It triggers replacement of Pods managed by the workload.
#####################################################################


#####################################################################
# 1. BASIC SYNTAX
#####################################################################

# General syntax:
#
# kubectl rollout restart RESOURCE
#
# RESOURCE identifies the Kubernetes workload to restart.
#
# Examples:
#   deployment/nginx
#   daemonset/my-daemonset
#   statefulset/my-statefulset


#####################################################################
# 2. RESTART A SINGLE DEPLOYMENT
#####################################################################

# Restart the nginx Deployment:
kubectl rollout restart deployment/nginx

# What happens?
# - Kubernetes triggers a new Deployment rollout.
# - Replacement Pods are created.
# - Old Pods are terminated according to the Deployment strategy.
#
# Example scenario:
# Your application reads configuration from a ConfigMap.
# You update the ConfigMap and want the application Pods to reload it.
# A rollout restart can recreate the Pods so the application starts
# with the updated configuration.


#####################################################################
# 3. RESTART ALL DEPLOYMENTS IN A NAMESPACE
#####################################################################

# Restart all Deployments in the test-namespace namespace:
kubectl rollout restart deployment -n test-namespace

# - deployment means all matching Deployment resources.
# - -n specifies the namespace.
#
# IMPORTANT:
# This restarts Deployments in that namespace, not every workload
# type such as DaemonSets or StatefulSets.


#####################################################################
# 4. RESTART A DAEMONSET
#####################################################################

# Restart a DaemonSet:
kubectl rollout restart daemonset/abc

# A DaemonSet manages Pods on selected nodes.
# Restarting it triggers replacement of its managed Pods according
# to its update strategy.


#####################################################################
# 5. RESTART DEPLOYMENTS USING A LABEL SELECTOR
#####################################################################

# Restart Deployments having the label app=nginx:
kubectl rollout restart deployment --selector=app=nginx

# Short form:
kubectl rollout restart deployment -l app=nginx

# Example with multiple labels:
kubectl rollout restart deployment \
  -l 'app=nginx,environment=production'

# Multiple comma-separated label requirements are combined using AND.
# A Deployment must satisfy all specified conditions to match.


#####################################################################
# 6. RESTART A STATEFULSET
#####################################################################

# Restart a StatefulSet:
kubectl rollout restart statefulset/database

# StatefulSets manage Pods with stable identities and storage
# associations.
#
# Restarting a StatefulSet can replace its Pods according to its
# configured update strategy.
#
# IMPORTANT:
# StatefulSet restarts can affect stateful applications.
# Check application availability, storage, and update strategy before
# restarting production databases.


#####################################################################
# 7. CHECK RESTART PROGRESS
#####################################################################

# Check Deployment rollout status:
kubectl rollout status deployment/nginx

# Display Pods:
kubectl get pods

# Watch Pods while they are being replaced:
kubectl get pods -w

# View detailed Deployment information:
kubectl describe deployment nginx

# Check the Deployment's updated and available replica counts:
kubectl get deployment nginx

# For a DaemonSet:
kubectl rollout status daemonset/abc

# For a StatefulSet:
kubectl rollout status statefulset/database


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
#   Missing fields or keys in a template do not cause an error.
#
# When false:
#   Missing fields or keys can cause template processing to fail.
#
# Only applies to Go-template and JSONPath output formats.
#
# Example:
kubectl rollout restart deployment/nginx \
  -o go-template \
  --template='{{.metadata.name}}'
#
# This option does not change how the restart itself works.


# ---------------------------------------------------------------
# --field-manager
# Default: "kubectl-rollout"
# ---------------------------------------------------------------
#
# Specifies the manager name used to track field ownership.
#
# Example:
kubectl rollout restart deployment/nginx \
  --field-manager=maintenance-tool
#
# Kubernetes tracks which manager owns or manages fields.
# This can help when investigating field ownership.
#
# The default manager name is kubectl-rollout.


# ---------------------------------------------------------------
# -f, --filename
# ---------------------------------------------------------------
#
# Identifies resources using a manifest file, directory, or URL.
#
# Example:
kubectl rollout restart -f deployment.yaml
#
# Example:
kubectl rollout restart -f ./manifests/
#
# The manifest identifies the resource to restart.
# The operation is performed against the resource on the server.


# ---------------------------------------------------------------
# -h, --help
# ---------------------------------------------------------------
#
# Displays help information for the restart command.
#
# Example:
kubectl rollout restart --help


# ---------------------------------------------------------------
# -k, --kustomize
# ---------------------------------------------------------------
#
# Processes resources from a Kustomize directory.
#
# Example:
kubectl rollout restart -k ./kustomize/
#
# Kustomize allows you to organize and customize Kubernetes manifests.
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
#   Display the resource information as JSON.
#
# yaml
#   Display the resource information as YAML.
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
kubectl rollout restart deployment/nginx -o yaml

kubectl rollout restart deployment/nginx -o json

kubectl rollout restart deployment/nginx -o name
#
# Output format controls how the resource information is displayed.
# It does not change the restart behavior.


# ---------------------------------------------------------------
# -R, --recursive
# ---------------------------------------------------------------
#
# Processes directories specified using -f recursively.
#
# Example:
kubectl rollout restart -f ./manifests/ -R
#
# Useful when manifests are organized in nested directories.
#
# Only resources supported by rollout restart can be restarted.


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
kubectl rollout restart deployment -l app=nginx
#
# Example:
kubectl rollout restart deployment \
  -l 'environment in (test,staging)'
#
# Example with multiple conditions:
kubectl rollout restart deployment \
  -l 'app=nginx,environment=production'
#
# Multiple comma-separated conditions are combined using AND.
#
# Be careful when using selectors because several Deployments
# may match the same selector.


# ---------------------------------------------------------------
# --show-managed-fields
# ---------------------------------------------------------------
#
# Includes managedFields when displaying resources in JSON or YAML.
#
# Example:
kubectl rollout restart deployment/nginx \
  -o yaml \
  --show-managed-fields
#
# managedFields contains information about field ownership and
# the managers that have modified fields.
#
# Useful for debugging field ownership.
# Usually not needed for everyday restarts.


# ---------------------------------------------------------------
# --template
# ---------------------------------------------------------------
#
# Specifies a template string or a template file.
# Used with Go-template output formats.
#
# Example:
kubectl rollout restart deployment/nginx \
  -o go-template \
  --template='{{.metadata.name}}'
#
# Prints the Deployment name.
#
# Another example:
kubectl rollout restart deployment/nginx \
  -o go-template \
  --template='{{.spec.replicas}}'
#
# Prints the desired replica count when that field is present.


#####################################################################
# 9. RESTART VS SCALE VS DELETE
#####################################################################

# Restart a Deployment:
kubectl rollout restart deployment/nginx
#
# Triggers a controlled rollout that replaces Pods.


# Scale a Deployment to zero:
kubectl scale deployment/nginx --replicas=0
#
# Changes the desired number of replicas to zero.
# This stops the Deployment from maintaining running Pods.


# Delete a Pod:
kubectl delete pod nginx-pod
#
# Deletes one Pod.
# If it is managed by a Deployment, ReplicaSet, or another controller,
# the controller normally creates a replacement Pod.
#
# QUICK DIFFERENCE:
#
# rollout restart:
#   Triggers a rollout to replace Pods managed by the workload.
#
# scale:
#   Changes how many replicas should run.
#
# delete pod:
#   Deletes a specific Pod; its controller may recreate it.


#####################################################################
# 10. IMPORTANT PRODUCTION NOTES
#####################################################################

# 1. Restarting can temporarily affect application availability.
#
# 2. Deployment availability depends on its rollout strategy,
#    readiness probes, replica count, and application behavior.
#
# 3. A single-replica application may experience downtime during
#    a restart.
#
# 4. Check rollout status after restarting.
#
# 5. Restarting a StatefulSet or DaemonSet can have workload-specific
#    effects. Check its update strategy first.
#
# 6. A restart does not automatically fix the underlying application
#    problem. Investigate logs and events if the issue continues.
#
# 7. If a Deployment is paused, resume it before expecting its
#    controller to carry out rollout changes.
#
# 8. Restarting is not the same as updating a container image.
#    Use "kubectl set image" when you specifically need to change
#    the image.


#####################################################################
# 11. PRACTICAL TROUBLESHOOTING WORKFLOW
#####################################################################

# Step 1: Check the Deployment:
kubectl get deployment nginx

# Step 2: Inspect its Pods:
kubectl get pods -l app=nginx

# Step 3: Restart the Deployment:
kubectl rollout restart deployment/nginx

# Step 4: Monitor the rollout:
kubectl rollout status deployment/nginx

# Step 5: Check the Pods again:
kubectl get pods -l app=nginx

# Step 6: If Pods are failing, inspect details:
kubectl describe pods -l app=nginx

# Step 7: Check logs for an application error:
kubectl logs deployment/nginx


#####################################################################
# 12. QUICK REFERENCE
#####################################################################

# Restart one Deployment:
kubectl rollout restart deployment/nginx

# Restart all Deployments in a namespace:
kubectl rollout restart deployment -n test-namespace

# Restart a DaemonSet:
kubectl rollout restart daemonset/abc

# Restart a StatefulSet:
kubectl rollout restart statefulset/database

# Restart Deployments matching a label:
kubectl rollout restart deployment -l app=nginx

# Restart using a manifest:
kubectl rollout restart -f deployment.yaml

# Restart using Kustomize:
kubectl rollout restart -k ./kustomize/

# Check rollout progress:
kubectl rollout status deployment/nginx

# Watch Pods:
kubectl get pods -w

# Get help:
kubectl rollout restart --help


#####################################################################
# END OF KUBECTL ROLLOUT RESTART GUIDE
#####################################################################
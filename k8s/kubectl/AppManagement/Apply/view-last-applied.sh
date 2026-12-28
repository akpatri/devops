#!/bin/bash

# ============================================================
# KUBECTL APPLY VIEW-LAST-APPLIED
# ============================================================
#
# PURPOSE:
#   Displays the latest last-applied-configuration annotation
#   stored on a Kubernetes resource.
#
#   Kubernetes stores the last-applied configuration in:
#
#   kubectl.kubernetes.io/last-applied-configuration
#
#   This command allows you to view that saved configuration.
#
# IMPORTANT:
#   This command only displays the saved configuration.
#   It does not modify the live resource or its annotation.
#
# BASIC SYNTAX:
#
#   kubectl apply view-last-applied <TYPE> <NAME>
#
#   OR
#
#   kubectl apply view-last-applied <TYPE>/<NAME>
#
#   OR
#
#   kubectl apply view-last-applied -f <FILENAME>
#
# ============================================================
# 1. BASIC EXAMPLES
# ============================================================

# Example 1:
# View the last-applied configuration of a Deployment.
#
# Resource type: deployment
# Resource name: nginx
#
# Default output format: YAML

kubectl apply view-last-applied deployment/nginx


# Example 2:
# View the last-applied configuration using a file.
#
# -f specifies the file containing resource information.
#
# -o json displays the result in JSON format.

kubectl apply view-last-applied -f deploy.yaml -o json


# Example 3:
# View the saved configuration in YAML format explicitly.

kubectl apply view-last-applied deployment/nginx -o yaml


# Example 4:
# View the saved configuration of resources matching
# a label selector.

kubectl apply view-last-applied deployment -l app=nginx


# Example 5:
# View the saved configuration of all resources
# of a specified type in the namespace.

kubectl apply view-last-applied deployment --all


# ============================================================
# 2. UNDERSTANDING THE OUTPUT
# ============================================================
#
# Suppose the last-applied configuration contains:
#
# apiVersion: apps/v1
# kind: Deployment
# metadata:
#   name: nginx
# spec:
#   replicas: 3
#
# Running:
#
#   kubectl apply view-last-applied deployment/nginx
#
# Displays the saved configuration in YAML format.
#
# IMPORTANT:
#
#   This is the configuration saved in the annotation.
#   It is not necessarily the complete current live resource.
#
#   Other changes made directly to the live resource may
#   not appear in this saved configuration.


# ============================================================
# 3. COMMAND OPTIONS
# ============================================================


# ------------------------------------------------------------
# --all
# ------------------------------------------------------------
#
# PURPOSE:
#   Selects all resources in the namespace of the
#   specified resource type.
#
# EXAMPLE:
#
#   kubectl apply view-last-applied deployment --all
#
# MEANING:
#
#   View the last-applied configuration of all Deployments
#   in the current namespace.
#
# IMPORTANT:
#   --all selects resources of the specified type.
#   It does not mean every resource type in the cluster.


# ------------------------------------------------------------
# -f, --filename
# ------------------------------------------------------------
#
# PURPOSE:
#   Specifies the filename, directory, or URL containing
#   the resource information.
#
#   kubectl uses this information to identify resources
#   whose last-applied configurations should be displayed.
#
# EXAMPLES:
#
#   Using a YAML file:
#
#   kubectl apply view-last-applied -f deploy.yaml
#
#   Using a JSON file:
#
#   kubectl apply view-last-applied -f deploy.json
#
#   Using a directory:
#
#   kubectl apply view-last-applied -f ./manifests/
#
#   Using a URL:
#
#   kubectl apply view-last-applied \
#     -f https://example.com/deploy.yaml
#
# NOTE:
#   The file is used to identify the resource.
#   The command displays the saved annotation from the
#   corresponding live resource.


# ------------------------------------------------------------
# -h, --help
# ------------------------------------------------------------
#
# PURPOSE:
#   Displays help information for view-last-applied.
#
# EXAMPLE:
#
#   kubectl apply view-last-applied --help
#
# USE CASE:
#   View command syntax and available options.


# ------------------------------------------------------------
# -k, --kustomize
# ------------------------------------------------------------
#
# PURPOSE:
#   Processes a Kustomize directory.
#
#   A Kustomize directory contains a kustomization.yaml
#   file that describes how Kubernetes configurations
#   are organized.
#
# EXAMPLE:
#
#   kubectl apply view-last-applied \
#     -k ./overlays/production/
#
# IMPORTANT:
#   Cannot be used together with -f or -R.


# ------------------------------------------------------------
# -o, --output
# DEFAULT: yaml
# ------------------------------------------------------------
#
# PURPOSE:
#   Specifies the format used to display the saved
#   last-applied configuration.
#
# ACCEPTED VALUES:
#
#   yaml:
#     Displays the configuration in YAML format.
#
#   json:
#     Displays the configuration in JSON format.
#
# EXAMPLES:
#
#   YAML output:
#
#   kubectl apply view-last-applied deployment/nginx -o yaml
#
#   JSON output:
#
#   kubectl apply view-last-applied deployment/nginx -o json
#
# IMPORTANT:
#   Only YAML and JSON are supported by this command.
#
#   YAML is the default format.


# ------------------------------------------------------------
# -R, --recursive
# ------------------------------------------------------------
#
# PURPOSE:
#   Processes the directory specified using -f recursively.
#
#   This means kubectl also processes files inside
#   subdirectories.
#
# EXAMPLE DIRECTORY:
#
#   manifests/
#     deployment.yaml
#     service.yaml
#     database/
#       database.yaml
#
# EXAMPLE:
#
#   kubectl apply view-last-applied \
#     -f ./manifests/ --recursive
#
# SHORT FORM:
#
#   kubectl apply view-last-applied -f ./manifests/ -R
#
# USE CASE:
#   Useful when related Kubernetes manifests are organized
#   inside multiple directories.
#
# IMPORTANT:
#   This option is used with -f.
#   It cannot be combined with -k.


# ------------------------------------------------------------
# -l, --selector
# ------------------------------------------------------------
#
# PURPOSE:
#   Filters resources using Kubernetes labels.
#
#   Only resources matching the specified label conditions
#   are selected.
#
# SUPPORTED OPERATORS:
#
#   =       Equal to
#   ==      Equal to
#   !=      Not equal to
#   in      Value must be in a list
#   notin   Value must not be in a list
#
# EXAMPLES:
#
#   Select Deployments with app=nginx:
#
#   kubectl apply view-last-applied deployment -l app=nginx
#
#   Select Deployments with environment=production:
#
#   kubectl apply view-last-applied deployment \
#     -l environment=production
#
#   Select resources matching multiple labels:
#
#   kubectl apply view-last-applied deployment \
#     -l 'app=nginx,environment=production'
#
#   Select resources where tier is frontend or backend:
#
#   kubectl apply view-last-applied deployment \
#     -l 'tier in (frontend,backend)'
#
# IMPORTANT:
#   All specified label conditions must be satisfied.


# ============================================================
# 4. PRACTICAL KUBERNETES WORKFLOW
# ============================================================

# STEP 1:
# Check the live Deployment.

kubectl get deployment nginx -o yaml


# STEP 2:
# View the saved last-applied configuration.

kubectl apply view-last-applied deployment/nginx


# STEP 3:
# View the saved configuration in JSON format.

kubectl apply view-last-applied deployment/nginx -o json


# STEP 4:
# View the saved configuration using a YAML file.

kubectl apply view-last-applied -f deploy.yaml


# STEP 5:
# View the saved configuration for Deployments
# matching a label.

kubectl apply view-last-applied deployment -l app=nginx


# ============================================================
# 5. DIFFERENCE BETWEEN APPLY COMMANDS
# ============================================================

# ------------------------------------------------------------
# kubectl apply
# ------------------------------------------------------------
#
# PURPOSE:
#   Applies configuration changes to the live resource.
#
# EXAMPLE:
#
#   kubectl apply -f deploy.yaml
#
# RESULT:
#   Updates the live resource based on the configuration.


# ------------------------------------------------------------
# kubectl apply edit-last-applied
# ------------------------------------------------------------
#
# PURPOSE:
#   Opens the saved last-applied configuration in an editor.
#
# EXAMPLE:
#
#   kubectl apply edit-last-applied deployment/nginx
#
# RESULT:
#   Allows you to edit the saved configuration annotation.


# ------------------------------------------------------------
# kubectl apply set-last-applied
# ------------------------------------------------------------
#
# PURPOSE:
#   Sets the saved last-applied configuration to match
#   the contents of a file.
#
# EXAMPLE:
#
#   kubectl apply set-last-applied -f deploy.yaml
#
# RESULT:
#   Updates the annotation without updating other
#   parts of the live resource.


# ------------------------------------------------------------
# kubectl apply view-last-applied
# ------------------------------------------------------------
#
# PURPOSE:
#   Displays the saved last-applied configuration.
#
# EXAMPLE:
#
#   kubectl apply view-last-applied deployment/nginx
#
# RESULT:
#   Shows the configuration stored in the annotation.
#   Does not modify anything.


# ============================================================
# 6. IMPORTANT THINGS TO REMEMBER
# ============================================================
#
# 1. view-last-applied displays the saved configuration
#    from the last-applied-configuration annotation.
#
# 2. YAML is the default output format.
#
# 3. Use -o json to display the configuration in JSON.
#
# 4. Use -f to identify resources through configuration files.
#
# 5. Use -l to filter resources using labels.
#
# 6. Use --all to select all resources of the specified
#    type in the namespace.
#
# 7. Use -R to process directories recursively.
#
# 8. Use -k to process a Kustomize directory.
#
# 9. This command only displays saved configuration.
#    It does not change the live resource.
#
# ============================================================
# END OF KUBECTL APPLY VIEW-LAST-APPLIED NOTES
# ============================================================
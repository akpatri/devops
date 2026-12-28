#!/bin/bash

# ============================================================
# KUBECTL APPLY EDIT-LAST-APPLIED
# ============================================================
#
# PURPOSE:
#   Edit the last-applied-configuration annotation of a
#   Kubernetes resource.
#
#   Kubernetes stores the last-applied configuration in an
#   annotation named:
#
#   kubectl.kubernetes.io/last-applied-configuration
#
#   This command opens that saved configuration in an editor
#   so you can modify it.
#
# IMPORTANT:
#   This command edits the saved last-applied configuration.
#   It is not the same as directly editing the live resource
#   using kubectl edit.
#
# BASIC SYNTAX:
#
#   kubectl apply edit-last-applied <resource>/<name>
#
#   OR
#
#   kubectl apply edit-last-applied -f <filename>
#
# ============================================================
# 1. HOW DOES THE COMMAND OPEN THE EDITOR?
# ============================================================
#
# The command opens an editor where you can modify
# the last-applied configuration.
#
# EDITOR SELECTION ORDER:
#
#   1. KUBE_EDITOR environment variable
#   2. EDITOR environment variable
#   3. Default editor
#
# DEFAULT EDITOR:
#
#   Linux:
#     vi
#
#   Windows:
#     notepad
#
# EXAMPLE:
#
#   Set vi as the editor:
#
#   export KUBE_EDITOR=vi
#
#   Set nano as the editor:
#
#   export KUBE_EDITOR=nano
#
#   Then run:
#
#   kubectl apply edit-last-applied deployment/nginx
#
# ============================================================
# 2. BASIC EXAMPLES
# ============================================================

# Example 1:
# Edit the last-applied configuration of a Deployment
# using its resource type and name.
#
# Resource type: deployment
# Resource name: nginx
#
# Default output/editing format: YAML

kubectl apply edit-last-applied deployment/nginx


# Example 2:
# Edit the last-applied configuration using a file.
#
# -f specifies the file containing the resource information.
#
# -o json opens the configuration in JSON format
# instead of the default YAML format.

kubectl apply edit-last-applied -f deploy.yaml -o json


# Example 3:
# Edit the last-applied configuration using YAML explicitly.

kubectl apply edit-last-applied deployment/nginx -o yaml


# ============================================================
# 3. IMPORTANT BEHAVIOR
# ============================================================
#
# 1. MULTIPLE OBJECTS:
#
#    You can edit multiple Kubernetes objects.
#
#    However, changes are applied one object at a time.
#
# 2. FILE REQUIREMENT:
#
#    Files passed to the command must be previously
#    saved versions of resources.
#
# 3. DEFAULT FORMAT:
#
#    YAML is the default format.
#
# 4. JSON FORMAT:
#
#    Use -o json to edit in JSON format.
#
# 5. LINE ENDINGS:
#
#    By default, the command uses the line-ending format
#    native to your operating system.
#
# 6. UPDATE ERRORS:
#
#    If an update fails, kubectl creates a temporary file
#    containing your unapplied changes.
#
#    One common reason is that another editor or user
#    changed the resource on the server while you were editing.
#
#    In that situation, you may need to apply your changes
#    to the newer resource version.
#
# ============================================================
# 4. COMMAND OPTIONS
# ============================================================


# ------------------------------------------------------------
# --allow-missing-template-keys
# DEFAULT: true
# ------------------------------------------------------------
#
# PURPOSE:
#   Controls how missing fields or map keys are handled
#   inside templates.
#
# VALUES:
#
#   true:
#     Ignore errors caused by missing fields or map keys.
#
#   false:
#     Do not ignore missing fields or map keys.
#
# IMPORTANT:
#   Applies only to:
#
#     - Go templates
#     - JSONPath output formats
#
# EXAMPLE:
#
#   kubectl apply edit-last-applied deployment/nginx \
#     --allow-missing-template-keys=true
#
# NOTE:
#   This option is mainly relevant when using template-based
#   output formats.


# ------------------------------------------------------------
# --field-manager
# DEFAULT: kubectl-client-side-apply
# ------------------------------------------------------------
#
# PURPOSE:
#   Specifies the manager name used to track field ownership.
#
#   Kubernetes uses field management to track which manager
#   is responsible for particular fields in a resource.
#
# EXAMPLE:
#
#   kubectl apply edit-last-applied deployment/nginx \
#     --field-manager=my-manager
#
# BREAKDOWN:
#
#   --field-manager:
#     Option name.
#
#   my-manager:
#     Custom manager name.
#
# DEFAULT:
#   kubectl-client-side-apply


# ------------------------------------------------------------
# -f, --filename
# ------------------------------------------------------------
#
# PURPOSE:
#   Specifies the filename, directory, or URL containing
#   the resource information.
#
# EXAMPLES:
#
#   Using a YAML file:
#
#   kubectl apply edit-last-applied -f deploy.yaml
#
#   Using a JSON file:
#
#   kubectl apply edit-last-applied -f deploy.json
#
#   Using a directory:
#
#   kubectl apply edit-last-applied -f ./manifests/
#
# IMPORTANT:
#   The files must be previously saved versions
#   of the resources.
#
#   You can also identify a resource directly by
#   resource type and name.


# ------------------------------------------------------------
# -h, --help
# ------------------------------------------------------------
#
# PURPOSE:
#   Displays help information for edit-last-applied.
#
# EXAMPLE:
#
#   kubectl apply edit-last-applied --help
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
#   The directory contains a kustomization.yaml file
#   describing how Kubernetes configurations are organized.
#
# EXAMPLE:
#
#   kubectl apply edit-last-applied \
#     -k ./overlays/production/
#
# IMPORTANT:
#   Cannot be used together with -f or -R.


# ------------------------------------------------------------
# -o, --output
# ------------------------------------------------------------
#
# PURPOSE:
#   Specifies the output format.
#
# DEFAULT:
#   YAML
#
# ACCEPTED VALUES:
#
#   json:
#     Use JSON format.
#
#   yaml:
#     Use YAML format.
#
#   kyaml:
#     Use Kubernetes YAML format.
#
#   name:
#     Display resource names.
#
#   go-template:
#     Use a Go template to format output.
#
#   go-template-file:
#     Read a Go template from a file.
#
#   template:
#     Use a template to format output.
#
#   templatefile:
#     Read a template from a file.
#
#   jsonpath:
#     Use JSONPath to select fields.
#
#   jsonpath-as-json:
#     Use JSONPath and return JSON output.
#
#   jsonpath-file:
#     Read a JSONPath expression from a file.
#
# EXAMPLES:
#
#   Edit in YAML:
#
#   kubectl apply edit-last-applied deployment/nginx -o yaml
#
#   Edit in JSON:
#
#   kubectl apply edit-last-applied deployment/nginx -o json
#
# IMPORTANT:
#   JSON is useful when you specifically want to work
#   with JSON instead of the default YAML format.


# ------------------------------------------------------------
# -R, --recursive
# ------------------------------------------------------------
#
# PURPOSE:
#   Processes the directory specified with -f recursively.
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
#   kubectl apply edit-last-applied \
#     -f ./manifests/ --recursive
#
# SHORT FORM:
#
#   kubectl apply edit-last-applied -f ./manifests/ -R
#
# USE CASE:
#   Useful when related Kubernetes manifests are organized
#   in multiple directories.


# ------------------------------------------------------------
# --show-managed-fields
# ------------------------------------------------------------
#
# PURPOSE:
#   Includes managedFields information when printing
#   resources in JSON or YAML format.
#
#   managedFields contains information about field ownership.
#
# EXAMPLE:
#
#   kubectl apply edit-last-applied deployment/nginx \
#     --show-managed-fields -o yaml
#
# USE CASE:
#   Useful when inspecting which manager owns particular
#   fields of a Kubernetes resource.


# ------------------------------------------------------------
# --template
# ------------------------------------------------------------
#
# PURPOSE:
#   Specifies a template string or the path to a template file.
#
#   Used with:
#
#     -o=go-template
#     -o=go-template-file
#
# EXAMPLE:
#
#   kubectl apply edit-last-applied deployment/nginx \
#     -o=go-template \
#     --template='{{.metadata.name}}'
#
# BREAKDOWN:
#
#   -o=go-template:
#     Selects Go template output.
#
#   --template:
#     Provides the template expression.
#
#   {{.metadata.name}}:
#     Selects the resource name.
#
# NOTE:
#   Go templates use expressions inside {{ }}.


# ------------------------------------------------------------
# --validate
# DEFAULT: strict
# ------------------------------------------------------------
#
# PURPOSE:
#   Controls validation of the resource configuration.
#
# ACCEPTED VALUES:
#
#   strict:
#     Validate the configuration.
#     Fail if the configuration is invalid.
#
#   true:
#     Same behavior as strict.
#
#   warn:
#     Warn about unknown or duplicate fields when
#     server-side field validation is available.
#
#   ignore:
#     Do not perform schema validation.
#
#   false:
#     Same behavior as ignore.
#
# EXAMPLES:
#
#   Strict validation:
#
#   kubectl apply edit-last-applied deployment/nginx \
#     --validate=strict
#
#   Warning mode:
#
#   kubectl apply edit-last-applied deployment/nginx \
#     --validate=warn
#
#   Ignore validation:
#
#   kubectl apply edit-last-applied deployment/nginx \
#     --validate=ignore
#
# IMPORTANT:
#   Strict mode can use server-side validation when supported.
#
#   If server-side validation is unavailable, kubectl may
#   fall back to client-side validation.
#
#   Warn mode may behave like ignore when server-side
#   field validation is unavailable.
#
#   Ignore mode silently drops unknown or duplicate fields.


# ------------------------------------------------------------
# --windows-line-endings
# ------------------------------------------------------------
#
# PURPOSE:
#   Forces Windows-style line endings when editing.
#
# DEFAULT:
#   Uses the line-ending format native to your operating system.
#
# EXAMPLE:
#
#   kubectl apply edit-last-applied deployment/nginx \
#     --windows-line-endings
#
# USE CASE:
#   Useful when you need Windows-style line endings
#   regardless of the operating system running kubectl.
#
# NOTE:
#   This option controls the line-ending format of the file.


# ============================================================
# 5. PRACTICAL WORKFLOW
# ============================================================

# STEP 1:
# Check the current Deployment.

kubectl get deployment nginx -o yaml


# STEP 2:
# Open the last-applied configuration in the default editor.

kubectl apply edit-last-applied deployment/nginx


# STEP 3:
# If you want JSON format instead of YAML, run:

kubectl apply edit-last-applied deployment/nginx -o json


# STEP 4:
# After editing, save and close the editor.
#
# kubectl attempts to update the last-applied configuration
# annotation on the resource.


# STEP 5:
# Inspect the resource again.

kubectl get deployment nginx -o yaml


# STEP 6:
# If you want to see the last-applied configuration
# annotation directly, use:

kubectl get deployment nginx \
  -o jsonpath='{.metadata.annotations.kubectl\.kubernetes\.io/last-applied-configuration}'

# NOTE:
#   The annotation contains the saved configuration.
#   It is different from the complete live resource.


# ============================================================
# 6. IMPORTANT DIFFERENCES
# ============================================================

# kubectl edit:
#
#   Opens and edits the live Kubernetes resource.
#
#   Example:
#
#   kubectl edit deployment nginx
#
#
# kubectl apply edit-last-applied:
#
#   Opens and edits the saved last-applied configuration
#   annotation.
#
#   Example:
#
#   kubectl apply edit-last-applied deployment/nginx
#
#
# kubectl apply:
#
#   Applies a configuration file to a Kubernetes resource.
#
#   Example:
#
#   kubectl apply -f deployment.yaml
#
# REMEMBER:
#
#   edit-last-applied changes the saved configuration.
#   It does not mean that the live resource specification
#   has automatically been changed to match your edits.
#
#   To apply a desired configuration to the live resource,
#   use kubectl apply with the appropriate manifest.


# ============================================================
# 7. IMPORTANT THINGS TO REMEMBER
# ============================================================

# 1. The command edits the last-applied-configuration
#    annotation.
#
# 2. YAML is the default editing format.
#
# 3. Use -o json to edit in JSON format.
#
# 4. KUBE_EDITOR or EDITOR controls which editor opens.
#
# 5. Multiple objects can be edited, but updates happen
#    one object at a time.
#
# 6. Files must be previously saved resource versions.
#
# 7. If an update fails, kubectl saves unapplied changes
#    in a temporary file.
#
# 8. --windows-line-endings forces Windows-style line endings.
#
# 9. Use kubectl apply to apply configuration changes
#    to the live resource.
#
# ============================================================
# END OF KUBECTL APPLY EDIT-LAST-APPLIED NOTES
# ============================================================
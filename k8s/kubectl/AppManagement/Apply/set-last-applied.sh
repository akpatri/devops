#!/bin/bash

# ============================================================
# KUBECTL APPLY SET-LAST-APPLIED
# ============================================================
#
# PURPOSE:
#   Updates the last-applied-configuration annotation
#   of an existing Kubernetes resource.
#
#   The annotation is updated to match the contents
#   of the configuration file you provide.
#
# IMPORTANT:
#   This command updates ONLY the last-applied-configuration
#   annotation.
#
#   It does NOT update the other fields of the live resource.
#
#   It behaves as though:
#
#       kubectl apply -f deploy.yaml
#
#   was used to update the saved last-applied configuration,
#   but without applying the other changes to the live object.
#
# BASIC SYNTAX:
#
#   kubectl apply set-last-applied -f <filename>
#
# ============================================================
# 1. BASIC EXAMPLES
# ============================================================

# Example 1:
# Update the last-applied-configuration annotation
# of the resource described in deploy.yaml.
#
# The annotation will match the contents of deploy.yaml.

kubectl apply set-last-applied -f deploy.yaml


# Example 2:
# Update last-applied-configuration annotations for
# resources described by configuration files in a directory.

kubectl apply set-last-applied -f path/


# Example 3:
# Update the annotation and create it if it does not
# already exist.
#
# --create-annotation=true tells kubectl to create
# the annotation when the resource does not have one.

kubectl apply set-last-applied -f deploy.yaml \
  --create-annotation=true


# ============================================================
# 2. UNDERSTANDING LAST-APPLIED-CONFIGURATION
# ============================================================
#
# Kubernetes stores the last-applied configuration
# in an annotation.
#
# Annotation name:
#
#   kubectl.kubernetes.io/last-applied-configuration
#
# EXAMPLE:
#
# Suppose deploy.yaml contains:
#
#   apiVersion: apps/v1
#   kind: Deployment
#   metadata:
#     name: nginx
#   spec:
#     replicas: 3
#
# When you run:
#
#   kubectl apply set-last-applied -f deploy.yaml
#
# Kubernetes updates the saved configuration annotation
# to match the contents of deploy.yaml.
#
# IMPORTANT:
#
#   The live Deployment's replicas are NOT changed
#   by this command.
#
#   Only the saved last-applied configuration is updated.


# ============================================================
# 3. COMMAND OPTIONS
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
#     Ignore errors when a field or map key is missing.
#
#   false:
#     Do not ignore errors caused by missing fields or keys.
#
# IMPORTANT:
#   This option applies only to:
#
#     - Go templates
#     - JSONPath output formats
#
# EXAMPLE:
#
#   kubectl apply set-last-applied -f deploy.yaml \
#     --allow-missing-template-keys=true
#
# NOTE:
#   This option is mainly relevant when using
#   template-based output formats.


# ------------------------------------------------------------
# --create-annotation
# ------------------------------------------------------------
#
# PURPOSE:
#   Creates the last-applied-configuration annotation
#   if the resource does not already have it.
#
# EXAMPLE:
#
#   kubectl apply set-last-applied -f deploy.yaml \
#     --create-annotation=true
#
# WHEN TO USE:
#
#   Use this when the existing resource does not have
#   a last-applied-configuration annotation.
#
# IMPORTANT:
#
#   This option creates the annotation.
#   It does not create a new Kubernetes resource.


# ------------------------------------------------------------
# --dry-run
# DEFAULT: none
# ------------------------------------------------------------
#
# PURPOSE:
#   Controls whether the operation is actually performed
#   or only previewed.
#
# ACCEPTED VALUES:
#
#   none:
#     Normal operation.
#     The annotation update is performed.
#
#   client:
#     Print the object that would be sent.
#     Do not send it to the API server.
#
#   server:
#     Submit the request to the API server for processing,
#     but do not persist the resource.
#
# EXAMPLES:
#
#   Client-side dry run:
#
#   kubectl apply set-last-applied -f deploy.yaml \
#     --dry-run=client
#
#   Server-side dry run:
#
#   kubectl apply set-last-applied -f deploy.yaml \
#     --dry-run=server
#
#   Normal operation:
#
#   kubectl apply set-last-applied -f deploy.yaml \
#     --dry-run=none
#
# USE CASE:
#
#   Preview the operation before updating the annotation.


# ------------------------------------------------------------
# -f, --filename
# ------------------------------------------------------------
#
# PURPOSE:
#   Specifies the file, directory, or URL containing
#   the Kubernetes configuration.
#
#   The contents of these files are used to update
#   the last-applied-configuration annotation.
#
# EXAMPLES:
#
#   Using a YAML file:
#
#   kubectl apply set-last-applied -f deploy.yaml
#
#   Using a JSON file:
#
#   kubectl apply set-last-applied -f deploy.json
#
#   Using a directory:
#
#   kubectl apply set-last-applied -f ./manifests/
#
#   Using a URL:
#
#   kubectl apply set-last-applied \
#     -f https://example.com/deploy.yaml
#
# IMPORTANT:
#
#   This is the main option used with set-last-applied.
#
#   Unlike commands that identify a resource using
#   resource/name, this command requires -f.


# ------------------------------------------------------------
# -h, --help
# ------------------------------------------------------------
#
# PURPOSE:
#   Displays help information for set-last-applied.
#
# EXAMPLE:
#
#   kubectl apply set-last-applied --help
#
# USE CASE:
#
#   View command syntax and available options.


# ------------------------------------------------------------
# -o, --output
# ------------------------------------------------------------
#
# PURPOSE:
#   Specifies the output format.
#
# ACCEPTED VALUES:
#
#   json:
#     Display output in JSON format.
#
#   yaml:
#     Display output in YAML format.
#
#   kyaml:
#     Display output in Kubernetes YAML format.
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
#   YAML output:
#
#   kubectl apply set-last-applied -f deploy.yaml -o yaml
#
#   JSON output:
#
#   kubectl apply set-last-applied -f deploy.yaml -o json
#
#   Resource name output:
#
#   kubectl apply set-last-applied -f deploy.yaml -o name
#
# NOTE:
#   The output format controls how the result is displayed.


# ------------------------------------------------------------
# --show-managed-fields
# ------------------------------------------------------------
#
# PURPOSE:
#   Includes managedFields information when printing
#   resources in JSON or YAML format.
#
#   managedFields contains information about which managers
#   own or manage particular fields of a resource.
#
# EXAMPLE:
#
#   kubectl apply set-last-applied -f deploy.yaml \
#     --show-managed-fields -o yaml
#
# USE CASE:
#
#   Useful when inspecting field ownership information.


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
#   kubectl apply set-last-applied -f deploy.yaml \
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


# ============================================================
# 4. PRACTICAL WORKFLOW
# ============================================================

# STEP 1:
# Check the current Deployment.

kubectl get deployment nginx -o yaml


# STEP 2:
# Check its last-applied-configuration annotation.

kubectl apply view-last-applied deployment/nginx


# STEP 3:
# Edit the local configuration file.
#
# Example:
#
#   nano deploy.yaml
#
# Make the required changes and save the file.


# STEP 4:
# Update only the last-applied-configuration annotation.

kubectl apply set-last-applied -f deploy.yaml


# STEP 5:
# Verify the updated last-applied configuration.

kubectl apply view-last-applied deployment/nginx


# STEP 6:
# Check the live Deployment again.

kubectl get deployment nginx -o yaml
#
# IMPORTANT:
#   The live resource specification is not changed
#   by set-last-applied.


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
# kubectl apply set-last-applied
# ------------------------------------------------------------
#
# PURPOSE:
#   Updates only the saved last-applied-configuration
#   annotation.
#
# EXAMPLE:
#
#   kubectl apply set-last-applied -f deploy.yaml
#
# RESULT:
#   Updates the annotation.
#   Does not update other parts of the live object.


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


# ============================================================
# 6. IMPORTANT THINGS TO REMEMBER
# ============================================================
#
# 1. set-last-applied updates the saved configuration
#    annotation of a live Kubernetes object.
#
# 2. It does not update the other fields of the live object.
#
# 3. Use -f to provide the configuration file.
#
# 4. Use --create-annotation=true to create the annotation
#    if it does not already exist.
#
# 5. You can provide a directory containing configuration
#    files.
#
# 6. Use --dry-run to preview the operation.
#
# 7. Use view-last-applied to inspect the saved configuration.
#
# 8. Use kubectl apply when you actually want to apply
#    configuration changes to the live resource.
#
# ============================================================
# END OF KUBECTL APPLY SET-LAST-APPLIED NOTES
# ============================================================
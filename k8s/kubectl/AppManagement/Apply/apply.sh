#!/bin/bash

# ============================================================
# KUBECTL APPLY
# ============================================================
#
# PURPOSE:
#   Apply a configuration file to a Kubernetes resource.
#
#   Kubernetes configuration files are usually written in
#   YAML or JSON format.
#
#   The apply command creates a resource if it does not exist.
#   If the resource already exists, Kubernetes updates it
#   using the configuration provided.
#
# BASIC SYNTAX:
#
#   kubectl apply -f <filename>
#
#   OR
#
#   kubectl apply -k <directory>
#
# IMPORTANT:
#   For apply, create the resource initially using either:
#
#     kubectl apply
#
#   OR
#
#     kubectl create --save-config
#
#   This allows Kubernetes to track the configuration.
#
#   Supported configuration formats:
#     - YAML
#     - JSON
#
# ============================================================
# 1. BASIC EXAMPLES
# ============================================================

# Example 1:
# Apply a Pod configuration from a JSON file.
#
# pod.json contains the Pod configuration.

kubectl apply -f ./pod.json


# Example 2:
# Apply configurations from a Kustomize directory.
#
# The directory should contain a kustomization.yaml file.

kubectl apply -k dir/


# Example 3:
# Apply JSON configuration received through standard input.
#
# The '-' tells kubectl to read the configuration from stdin.

cat pod.json | kubectl apply -f -


# Example 4:
# Apply all JSON files matching the pattern.

kubectl apply -f '*.json'


# Example 5:
# Apply a configuration and prune other matching resources.
#
# PRUNE means:
#   Delete matching resources that are not present in the
#   configuration being applied.
#
# WARNING:
#   Prune is an Alpha feature in this documentation.
#   Its functionality may be incomplete.
#   Use it only when you understand its behavior.

kubectl apply --prune -f manifest.yaml -l app=nginx


# Example 6:
# Apply a configuration and allow pruning of ConfigMaps.
#
# --all selects all resources of the specified resource types
# in the namespace.
#
# The allowlist specifies the resource type that pruning
# is allowed to affect.

kubectl apply --prune -f manifest.yaml --all \
  --prune-allowlist=core/v1/ConfigMap


# ============================================================
# 2. COMMAND OPTIONS
# ============================================================


# ------------------------------------------------------------
# --all
# ------------------------------------------------------------
#
# PURPOSE:
#   Select all resources in the namespace of the specified
#   resource types.
#
# EXAMPLE:
#
#   Select all resources of the specified type in the
#   current namespace when using prune.
#
#   kubectl apply --prune -f manifest.yaml --all \
#     --prune-allowlist=core/v1/ConfigMap
#
# NOTE:
#   --all does not mean all resources in the entire cluster.


# ------------------------------------------------------------
# --allow-missing-template-keys
# DEFAULT: true
# ------------------------------------------------------------
#
# PURPOSE:
#   Controls what happens when a template refers to a field
#   or map key that does not exist.
#
#   true:
#     Ignore missing fields or keys in the template.
#
#   false:
#     Report an error when a field or key is missing.
#
# IMPORTANT:
#   This option applies only to Go templates and JSONPath
#   output formats.
#
# EXAMPLE:
#
#   kubectl apply -f pod.yaml \
#     --allow-missing-template-keys=true


# ------------------------------------------------------------
# --cascade
# DEFAULT: background
# ------------------------------------------------------------
#
# PURPOSE:
#   Selects how dependent resources are handled during
#   deletion.
#
# ACCEPTED VALUES:
#
#   background:
#     Delete the main resource first.
#     Kubernetes deletes dependent resources in the background.
#
#   foreground:
#     Wait for dependent resources to be deleted before
#     completing deletion of the main resource.
#
#   orphan:
#     Delete the main resource but leave its dependents behind.
#
# EXAMPLE:
#
#   kubectl apply -f pod.yaml --cascade=background
#
# NOTE:
#   The default value is background.


# ------------------------------------------------------------
# --dry-run
# DEFAULT: none
# ------------------------------------------------------------
#
# PURPOSE:
#   Test or preview an operation without permanently
#   creating or changing the resource.
#
# ACCEPTED VALUES:
#
#   none:
#     Normal operation.
#     The resource is actually applied.
#
#   client:
#     Print the object that would be sent.
#     Do not send it to the Kubernetes API server.
#
#   server:
#     Send the request to the API server for processing,
#     but do not persist the resource.
#
# EXAMPLES:
#
#   Client-side dry run:
#
#   kubectl apply -f pod.yaml --dry-run=client
#
#   Server-side dry run:
#
#   kubectl apply -f pod.yaml --dry-run=server
#
#   Normal apply:
#
#   kubectl apply -f pod.yaml --dry-run=none
#
# USE CASE:
#   Check a configuration before actually applying it.


# ------------------------------------------------------------
# --field-manager
# DEFAULT: kubectl-client-side-apply
# ------------------------------------------------------------
#
# PURPOSE:
#   Specifies the manager name used to track ownership
#   of fields in a Kubernetes resource.
#
# EXAMPLE:
#
#   kubectl apply -f deployment.yaml \
#     --field-manager=my-deployment-manager
#
# USE CASE:
#   Helps Kubernetes track which manager is responsible
#   for particular fields.


# ------------------------------------------------------------
# -f, --filename
# ------------------------------------------------------------
#
# PURPOSE:
#   Specifies the file, directory, or URL containing
#   the Kubernetes configuration.
#
# EXAMPLES:
#
#   Apply a YAML file:
#
#   kubectl apply -f pod.yaml
#
#   Apply a JSON file:
#
#   kubectl apply -f pod.json
#
#   Apply a directory:
#
#   kubectl apply -f ./manifests/
#
#   Apply a configuration from a URL:
#
#   kubectl apply -f https://example.com/pod.yaml
#
#   Read configuration from standard input:
#
#   kubectl apply -f -
#
# IMPORTANT:
#   This is one of the most commonly used options
#   with kubectl apply.


# ------------------------------------------------------------
# --force
# ------------------------------------------------------------
#
# PURPOSE:
#   Immediately removes resources from the API and bypasses
#   graceful deletion.
#
# WARNING:
#   Immediate deletion may cause inconsistency or data loss.
#   Confirmation may be required.
#
# EXAMPLE:
#
#   kubectl apply -f pod.yaml --force
#
# IMPORTANT:
#   Understand the deletion behavior before using this option.


# ------------------------------------------------------------
# --force-conflicts
# ------------------------------------------------------------
#
# PURPOSE:
#   Forces server-side apply changes even when there are
#   field ownership conflicts.
#
# EXAMPLE:
#
#   kubectl apply --server-side --force-conflicts \
#     -f deployment.yaml
#
# USE CASE:
#   Useful when another manager owns fields that your
#   configuration is trying to change.
#
# WARNING:
#   Forcing conflicts can take field ownership away
#   from another manager.


# ------------------------------------------------------------
# --grace-period
# DEFAULT: -1
# ------------------------------------------------------------
#
# PURPOSE:
#   Specifies how many seconds a resource gets to terminate
#   gracefully.
#
# VALUES:
#
#   -1:
#     Use the default graceful termination period.
#
#   1:
#     Give the resource one second to terminate.
#
#   0:
#     Request immediate deletion.
#     This can only be used when --force is true.
#
# EXAMPLE:
#
#   kubectl apply -f pod.yaml --grace-period=30
#
# IMPORTANT:
#   Negative values are ignored.
#   This option is related to deletion behavior.


# ------------------------------------------------------------
# -h, --help
# ------------------------------------------------------------
#
# PURPOSE:
#   Displays help information for the apply command.
#
# EXAMPLE:
#
#   kubectl apply --help
#
# USE CASE:
#   View command syntax, options, and descriptions.


# ------------------------------------------------------------
# -k, --kustomize
# ------------------------------------------------------------
#
# PURPOSE:
#   Processes a Kustomize directory.
#
#   A Kustomize directory contains a kustomization.yaml
#   file that describes how Kubernetes configurations
#   should be combined or modified.
#
# EXAMPLE:
#
#   kubectl apply -k ./overlays/production/
#
# IMPORTANT:
#   Cannot be used together with -f or -R.
#
# DIFFERENCE:
#
#   -f:
#     Reads configuration files or directories.
#
#   -k:
#     Processes a Kustomize directory.


# ------------------------------------------------------------
# --openapi-patch
# DEFAULT: true
# ------------------------------------------------------------
#
# PURPOSE:
#   Controls whether kubectl uses OpenAPI information
#   to calculate patches.
#
#   true:
#     Use OpenAPI information when it is available and
#     the resource exists in the OpenAPI specification.
#
#   false:
#     Do not use OpenAPI for this patch calculation.
#     kubectl falls back to built-in types.
#
# EXAMPLE:
#
#   kubectl apply -f deployment.yaml --openapi-patch=true
#
# NOTE:
#   Usually, the default value is sufficient.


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
#     Use a Go template to format the output.
#
#   go-template-file:
#     Read a Go template from a file.
#
#   template:
#     Use a template to format the output.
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
#     Read JSONPath expression from a file.
#
# EXAMPLES:
#
#   kubectl apply -f pod.yaml -o yaml
#
#   kubectl apply -f pod.yaml -o json
#
#   kubectl apply -f pod.yaml -o name
#
# NOTE:
#   The output format controls how the result is displayed.


# ------------------------------------------------------------
# --overwrite
# DEFAULT: true
# ------------------------------------------------------------
#
# PURPOSE:
#   Automatically resolves conflicts between the modified
#   configuration and the live configuration by using values
#   from the modified configuration.
#
# EXAMPLE:
#
#   kubectl apply -f deployment.yaml --overwrite=true
#
# NOTE:
#   The default value is true.


# ------------------------------------------------------------
# --prune
# ------------------------------------------------------------
#
# PURPOSE:
#   Automatically deletes resources that:
#
#     1. Do not appear in the configuration being applied.
#     2. Were created using apply or create --save-config.
#
#   It should be used with either -l or --all.
#
# EXAMPLE:
#
#   kubectl apply --prune -f manifest.yaml \
#     -l app=nginx
#
# WHAT HAPPENS:
#
#   Suppose the cluster has:
#
#     nginx-pod-1
#     nginx-pod-2
#     nginx-pod-3
#
#   Your configuration contains only:
#
#     nginx-pod-1
#     nginx-pod-2
#
#   With pruning enabled, the matching resource that is
#   not present in the configuration may be deleted.
#
# WARNING:
#   Prune is an Alpha feature in this documentation.
#   Do not use it unless you understand its current behavior.


# ------------------------------------------------------------
# --prune-allowlist
# ------------------------------------------------------------
#
# PURPOSE:
#   Overrides the default allowlist of resource types
#   that can be deleted by --prune.
#
# FORMAT:
#
#   <group>/<version>/<kind>
#
# EXAMPLE:
#
#   kubectl apply --prune -f manifest.yaml \
#     --all \
#     --prune-allowlist=core/v1/ConfigMap
#
# BREAKDOWN:
#
#   core:
#     API group.
#
#   v1:
#     API version.
#
#   ConfigMap:
#     Kubernetes resource kind.
#
# NOTE:
#   The allowlist determines which resource types
#   pruning can affect.


# ------------------------------------------------------------
# -R, --recursive
# ------------------------------------------------------------
#
# PURPOSE:
#   Processes the directory specified using -f recursively.
#
#   This means kubectl also looks inside subdirectories
#   for configuration files.
#
# EXAMPLE DIRECTORY:
#
#   manifests/
#     pod.yaml
#     deployment.yaml
#     database/
#       database.yaml
#
# EXAMPLE COMMAND:
#
#   kubectl apply -f ./manifests/ --recursive
#
# SHORT FORM:
#
#   kubectl apply -f ./manifests/ -R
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
#   Select resources with app=nginx:
#
#   kubectl apply -f manifest.yaml -l app=nginx
#
#   Select resources with environment=production:
#
#   kubectl apply -f manifest.yaml -l environment=production
#
#   Select resources matching multiple conditions:
#
#   kubectl apply -f manifest.yaml \
#     -l 'app=nginx,environment=production'
#
#   Select resources where the tier is frontend or backend:
#
#   kubectl apply -f manifest.yaml \
#     -l 'tier in (frontend,backend)'
#
# IMPORTANT:
#   All specified label conditions must be satisfied.


# ------------------------------------------------------------
# --server-side
# ------------------------------------------------------------
#
# PURPOSE:
#   Runs apply on the Kubernetes API server instead
#   of using the traditional client-side apply method.
#
# EXAMPLE:
#
#   kubectl apply --server-side -f deployment.yaml
#
# USE CASE:
#   Server-side apply allows Kubernetes to track field
#   ownership and manage changes made by different managers.
#
# RELATED OPTION:
#
#   --force-conflicts
#
#   This can be used when you want to force changes
#   despite field ownership conflicts.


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
#   kubectl apply -f deployment.yaml \
#     --show-managed-fields -o yaml
#
# NOTE:
#   This is useful when inspecting field ownership.


# ------------------------------------------------------------
# --subresource
# ------------------------------------------------------------
#
# PURPOSE:
#   Applies changes to a subresource of the requested object.
#
#   A subresource is a specific part of a Kubernetes resource.
#
# EXAMPLE:
#
#   kubectl apply --server-side \
#     --subresource=status \
#     -f deployment.yaml
#
# IMPORTANT:
#   This option is allowed only when --server-side is used.


# ------------------------------------------------------------
# --template
# ------------------------------------------------------------
#
# PURPOSE:
#   Specifies a template string or template file.
#
#   Used with Go template output formats.
#
# RELATED OUTPUT FORMATS:
#
#   -o=go-template
#   -o=go-template-file
#
# EXAMPLE:
#
#   kubectl apply -f pod.yaml \
#     -o=go-template \
#     --template='{{.metadata.name}}'
#
#   This template selects the resource name.
#
# NOTE:
#   Go templates use expressions inside {{ }}.


# ------------------------------------------------------------
# --timeout
# ------------------------------------------------------------
#
# PURPOSE:
#   Specifies how long kubectl waits before giving up
#   on a delete operation.
#
#   The value is a duration.
#
# EXAMPLES:
#
#   30 seconds:
#
#   kubectl apply -f pod.yaml --timeout=30s
#
#   2 minutes:
#
#   kubectl apply -f pod.yaml --timeout=2m
#
#   1 minute:
#
#   kubectl apply -f pod.yaml --timeout=1m
#
# NOTE:
#   The documentation describes this option in relation
#   to waiting for deletion.


# ------------------------------------------------------------
# --validate
# DEFAULT: strict
# ------------------------------------------------------------
#
# PURPOSE:
#   Controls validation of the configuration before
#   it is applied.
#
# ACCEPTED VALUES:
#
#   strict:
#     Validate the configuration.
#     Fail the request if invalid.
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
#   kubectl apply -f pod.yaml --validate=strict
#
#   Warning mode:
#
#   kubectl apply -f pod.yaml --validate=warn
#
#   Ignore validation:
#
#   kubectl apply -f pod.yaml --validate=ignore
#
# IMPORTANT:
#   Strict validation can use server-side validation
#   when supported by the API server.
#
#   If server-side validation is unavailable, kubectl
#   may fall back to client-side validation.
#
#   Warn mode may behave like ignore when server-side
#   field validation is unavailable.


# ------------------------------------------------------------
# --wait
# ------------------------------------------------------------
#
# PURPOSE:
#   Waits for resources to be gone before returning.
#
#   This includes waiting for finalizers to finish.
#
#   Finalizers are used by Kubernetes to ensure that
#   required cleanup work happens before a resource
#   is completely removed.
#
# EXAMPLE:
#
#   kubectl apply -f pod.yaml --wait=true
#
# NOTE:
#   This option is related to waiting for resources
#   to be deleted.


# ============================================================
# 3. PRACTICAL KUBERNETES WORKFLOW
# ============================================================

# STEP 1:
# Create a file named pod.yaml.
#
# Example contents:
#
# apiVersion: v1
# kind: Pod
# metadata:
#   name: nginx-pod
#   labels:
#     app: nginx
# spec:
#   containers:
#     - name: nginx
#       image: nginx:latest
#       ports:
#         - containerPort: 80


# STEP 2:
# Preview the configuration without sending it to the server.

kubectl apply -f pod.yaml --dry-run=client


# STEP 3:
# Apply the configuration to Kubernetes.

kubectl apply -f pod.yaml


# STEP 4:
# Check whether the Pod was created.

kubectl get pods


# STEP 5:
# Apply the same configuration again after making changes.
#
# Kubernetes updates the existing resource based on
# the configuration.

kubectl apply -f pod.yaml


# ============================================================
# 4. IMPORTANT CONCEPTS TO REMEMBER
# ============================================================

# 1. APPLY
#
#    Applies a configuration to a Kubernetes resource.
#
# 2. FILENAME (-f)
#
#    Specifies where the configuration is located.
#
# 3. KUSTOMIZE (-k)
#
#    Processes a Kustomize directory.
#
# 4. DRY RUN
#
#    Lets you preview or test an operation without
#    permanently applying the resource.
#
# 5. SERVER-SIDE APPLY
#
#    Performs apply on the API server and tracks
#    field ownership.
#
# 6. PRUNE
#
#    Deletes eligible resources that are missing
#    from the configuration.
#    Use carefully because it is marked Alpha
#    in this documentation.
#
# 7. LABEL SELECTOR (-l)
#
#    Selects resources based on labels.
#
# 8. VALIDATION
#
#    Checks whether the configuration follows
#    the expected resource schema.
#
# ============================================================
# END OF KUBECTL APPLY NOTES
# ============================================================
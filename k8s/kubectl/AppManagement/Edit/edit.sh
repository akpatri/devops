#!/bin/bash

###############################################################################
# KUBECTL EDIT
#
# PURPOSE:
# Edit a Kubernetes resource directly on the cluster using a text editor.
#
# kubectl edit retrieves the current resource, opens it in your editor,
# and sends your changes to the Kubernetes API server when you save and exit.
#
# IMPORTANT:
# - Changes are applied to the live cluster.
# - Unlike kubectl diff, this command can actually modify resources.
# - You need permission to update the resource.
# - If an update fails, kubectl saves your unapplied changes in a temporary
#   file so you can recover them.
###############################################################################


###############################################################################
# 1. BASIC SYNTAX
###############################################################################

# General syntax:
kubectl edit RESOURCE/NAME

# Alternative syntax:
kubectl edit -f FILENAME

# RESOURCE:
# The Kubernetes resource type, such as:
#   pod
#   service
#   deployment
#   job
#   configmap
#   secret
#
# NAME:
# The name of the resource you want to edit.
#
# Example: Edit a Service named registry.
kubectl edit svc/registry

# Example: Edit a Deployment named mydeployment.
kubectl edit deployment/mydeployment

# Example: Edit a Pod named nginx.
kubectl edit pod/nginx


###############################################################################
# 2. HOW THE EDITOR IS SELECTED
###############################################################################

# kubectl edit uses an editor based on the following environment variables:
#
# 1. KUBE_EDITOR
#    Preferred editor specifically for kubectl.
#
# 2. EDITOR
#    Used when KUBE_EDITOR is not defined.
#
# 3. Operating-system default:
#    Linux   = vi
#    Windows = notepad
#
# Example: Use nano.
KUBE_EDITOR="nano" kubectl edit deployment/mydeployment

# This opens the Deployment using nano for this command only.


# Example: Set nano as the preferred kubectl editor for the current shell.
export KUBE_EDITOR="nano"

kubectl edit deployment/mydeployment
kubectl edit svc/registry

# Both commands will use nano.


# Example: Use vim.
export KUBE_EDITOR="vim"

kubectl edit deployment/mydeployment


# Example: Use EDITOR when KUBE_EDITOR is not set.
unset KUBE_EDITOR
export EDITOR="nano"

kubectl edit deployment/mydeployment


# SHELL environment variable:
#
# kubectl first attempts to use the shell defined by SHELL when opening
# the editor.
#
# If SHELL is not defined, the default shell is used:
#   Linux   = /bin/bash
#   Windows = cmd
#
# Example:
export SHELL="/bin/bash"
kubectl edit deployment/mydeployment


###############################################################################
# 3. WHAT HAPPENS WHEN YOU EDIT A RESOURCE
###############################################################################

# Example:
kubectl edit deployment/mydeployment

# kubectl performs these general steps:
#
# 1. Retrieves the current Deployment from the API server.
# 2. Opens the resource configuration in your editor.
# 3. You modify the YAML or JSON.
# 4. You save the file and exit the editor.
# 5. kubectl submits the changes to the API server.
# 6. Kubernetes validates and processes the update.
#
# Example:
#
# Original container image:
#   image: nginx:1.25
#
# Change it to:
#   image: nginx:1.26
#
# After saving successfully, the Deployment is updated.
#
# IMPORTANT:
# Editing a Deployment can trigger a new rollout if you change its Pod
# template, such as the container image.
#
# Editing metadata or other fields may not trigger a rollout.


###############################################################################
# 4. EDIT A SERVICE
###############################################################################

# Example:
kubectl edit svc/registry

# Opens the Service named registry.
#
# Possible fields you might edit:
#   spec.type
#   spec.ports
#   spec.selector
#
# Example Service configuration:
#
# spec:
#   type: ClusterIP
#   ports:
#     - port: 80
#       targetPort: 8080
#
# You could change the Service type:
#
# spec:
#   type: NodePort
#
# Save and exit to submit the update.
#
# IMPORTANT:
# Some Service fields are immutable or have restrictions.
# Kubernetes may reject changes to those fields.


###############################################################################
# 5. USE AN ALTERNATIVE EDITOR
###############################################################################

# Example from the documentation:
KUBE_EDITOR="nano" kubectl edit svc/registry

# The KUBE_EDITOR environment variable selects nano instead of the
# default editor.
#
# Other possible editors:
#
# KUBE_EDITOR="vim" kubectl edit deployment/mydeployment
# KUBE_EDITOR="vi" kubectl edit deployment/mydeployment
# KUBE_EDITOR="code --wait" kubectl edit deployment/mydeployment
#
# For editors that open a separate graphical window, an option such as
# --wait may be needed so kubectl waits until you finish editing.


###############################################################################
# 6. EDIT USING A SPECIFIC API VERSION
###############################################################################

# Example:
kubectl edit job.v1.batch/myjob -o json

# Explanation:
#
# job:
#   Resource type.
#
# v1:
#   API version.
#
# batch:
#   API group.
#
# myjob:
#   Resource name.
#
# -o json:
#   Opens/displays the resource in JSON format instead of the default YAML.
#
# Fully qualifying the resource allows you to specify the API version
# and API group used to retrieve the resource.
#
# Example using YAML:
kubectl edit deployment.v1.apps/mydeployment -o yaml
#
# IMPORTANT:
# The resource is edited using the API version used to fetch it.
# The API version must be supported by your cluster.


###############################################################################
# 7. -o / --output
###############################################################################

# Option:
# -o, --output string
#
# Specifies the output format used for the resource being edited.
#
# Default:
# YAML
#
# Accepted values:
#
# json:
#   JSON format.
#
# yaml:
#   YAML format.
#
# kyaml:
#   Kubernetes YAML-oriented output format.
#
# name:
#   Resource name format.
#
# go-template:
#   Uses a Go template string.
#
# go-template-file:
#   Uses a Go template file.
#
# template:
#   Uses a template string.
#
# templatefile:
#   Uses a template file.
#
# jsonpath:
#   Uses a JSONPath expression.
#
# jsonpath-as-json:
#   Uses JSONPath and formats the result as JSON.
#
# jsonpath-file:
#   Uses a JSONPath expression from a file.
#
# Example: Edit a Deployment in YAML.
kubectl edit deployment/mydeployment -o yaml

# Example: Edit a Job in JSON.
kubectl edit job/myjob -o json

# IMPORTANT:
# YAML is the normal choice when manually editing Kubernetes resources.
# JSON is useful when you specifically prefer JSON syntax.
#
# Template and JSONPath formats are generally intended for selecting or
# formatting output. They are not normally suitable for editing a complete
# Kubernetes resource configuration.


###############################################################################
# 8. --allow-missing-template-keys
###############################################################################

# Option:
# --allow-missing-template-keys
#
# Default: true
#
# If true, ignore errors when a field or map key is missing in a template.
#
# This option applies only to:
#   - Go template output formats.
#   - JSONPath output formats.
#
# Example:
kubectl edit deployment/mydeployment \
    -o go-template \
    --allow-missing-template-keys=true

# If a template refers to a missing field:
#   true  = Missing-key errors are ignored.
#   false = Missing-key errors can be reported.
#
# Practical scenario:
# You are using a template that reads optional fields.
# Some resources may not contain those fields.
#
# This option is not relevant to normal YAML editing.


###############################################################################
# 9. --field-manager
###############################################################################

# Option:
# --field-manager string
#
# Default: kubectl-edit
#
# Specifies the name of the manager used to track field ownership.
#
# Kubernetes tracks which managers own particular fields of an object.
# This information is especially relevant when different tools manage
# the same resource.
#
# Example:
kubectl edit deployment/mydeployment \
    --field-manager=my-team-editor

# Practical scenario:
# Your organization uses different tools to manage Kubernetes resources.
# You want edits to be associated with a recognizable manager name.
#
# The manager name can help when investigating field ownership and
# server-side apply conflicts.


###############################################################################
# 10. -f / --filename
###############################################################################

# Option:
# -f, --filename strings
#
# Specifies a filename, directory, or URL containing the resource
# configuration to use for editing.
#
# Example: Edit using a saved YAML file.
kubectl edit -f deployment.yaml

# Example: Edit using a saved JSON file.
kubectl edit -f pod.json

# Example: Edit resources from a directory.
kubectl edit -f ./manifests/

# Example: Edit resources from a URL.
kubectl edit -f https://example.com/kubernetes/deployment.yaml

# IMPORTANT:
# The files must be previously saved versions of resources.
# kubectl edit is not a general-purpose editor for creating arbitrary
# unsaved configuration files.
#
# You can also edit multiple objects.
# Changes are applied one object at a time.


###############################################################################
# 11. -h / --help
###############################################################################

# Option:
# -h, --help
#
# Displays help information for kubectl edit.
#
# Example:
kubectl edit --help


###############################################################################
# 12. -k / --kustomize
###############################################################################

# Option:
# -k, --kustomize string
#
# Processes a Kustomize directory.
#
# The directory should contain a kustomization.yaml file.
#
# Example directory:
#
# application/
#   kustomization.yaml
#   deployment.yaml
#   service.yaml
#
# Example:
kubectl edit -k ./application/

# Kustomize processes the directory's configuration.
#
# IMPORTANT:
# --kustomize cannot be combined with:
#   -f / --filename
#   -R / --recursive
#
# For direct editing of a single live resource, RESOURCE/NAME is often
# simpler than using a Kustomize directory.


###############################################################################
# 13. --output-patch
###############################################################################

# Option:
# --output-patch
#
# Outputs the patch generated when the resource is edited.
#
# A patch represents the changes made to the resource.
#
# Example:
kubectl edit deployment/mydeployment --output-patch

# Practical scenario:
# You want to inspect the changes produced by an edit operation.
#
# This can help you understand exactly which fields were modified.
#
# IMPORTANT:
# This is not the same as exporting the complete resource.
# It outputs the patch associated with the edit.


###############################################################################
# 14. -R / --recursive
###############################################################################

# Option:
# -R, --recursive
#
# Processes the directory specified by -f / --filename recursively.
#
# Useful when related resource files are organized into nested folders.
#
# Example directory:
#
# manifests/
#   frontend/
#     deployment.yaml
#     service.yaml
#   backend/
#     deployment.yaml
#     service.yaml
#
# Example:
kubectl edit -f ./manifests/ -R

# Recursive processing includes files in nested directories.
#
# IMPORTANT:
# This option is associated with -f / --filename.
# It cannot be combined with -k / --kustomize.
#
# When multiple objects are selected, kubectl edits and updates them
# one at a time.


###############################################################################
# 15. --save-config
###############################################################################

# Option:
# --save-config
#
# If true, saves the current configuration in the
# kubectl.kubernetes.io/last-applied-configuration annotation.
#
# Default behavior:
# If this flag is not provided, the annotation remains unchanged.
#
# Example:
kubectl edit deployment/mydeployment --save-config

# Practical scenario:
# You want to use kubectl apply on this resource in the future.
#
# The annotation stores the configuration that kubectl can use as the
# last-applied configuration during future apply operations.
#
# Example: Check the annotation.
kubectl get deployment mydeployment \
    -o jsonpath='{.metadata.annotations.kubectl\.kubernetes\.io/last-applied-configuration}'

# IMPORTANT:
# --save-config does not save a YAML file to your computer.
# It saves configuration information as an annotation on the live object.
#
# This annotation can become large for resources with extensive
# configuration.


###############################################################################
# 16. --show-managed-fields
###############################################################################

# Option:
# --show-managed-fields
#
# If true, keeps managedFields when printing resources in JSON or YAML.
#
# managedFields contains field-management information.
# It can help identify which manager owns particular fields.
#
# Example:
kubectl edit deployment/mydeployment \
    --show-managed-fields

# Practical scenario:
# You are investigating field ownership or a conflict between
# different Kubernetes controllers or management tools.
#
# This option exposes managedFields information in the resource output.
#
# Without this option, managedFields are normally omitted from
# displayed resource output.


###############################################################################
# 17. --subresource
###############################################################################

# Option:
# --subresource string
#
# Specifies a subresource of the requested Kubernetes object.
#
# A subresource is a separate API endpoint associated with a resource.
#
# Examples of subresources:
#   status
#   scale
#
# Example from the documentation:
kubectl edit deployment mydeployment --subresource=status

# This edits the status subresource of the Deployment.
#
# Practical scenario:
# You need to inspect or modify a supported subresource rather than
# editing the normal resource configuration.
#
# IMPORTANT:
# Kubernetes controllers commonly manage status fields.
# Manual status changes may be overwritten by the relevant controller.
#
# Not every resource supports every subresource.
# You also need the appropriate permissions.


###############################################################################
# 18. --template
###############################################################################

# Option:
# --template string
#
# Specifies a template string or path to a template file.
#
# Used with:
#   -o go-template
#   -o go-template-file
#
# Templates use Go's text/template syntax.
#
# Example:
kubectl edit deployment/mydeployment \
    -o go-template \
    --template='{{.metadata.name}}'

# This template reads the resource name.
#
# Example using a template file:
kubectl edit deployment/mydeployment \
    -o go-template-file \
    --template=./deployment-template.txt

# Practical scenario:
# You want to format resource output using a custom Go template.
#
# IMPORTANT:
# Templates are primarily for formatting or selecting output.
# They are not normally suitable for editing the complete resource.


###############################################################################
# 19. --validate
###############################################################################

# Option:
# --validate string[="strict"]
#
# Default: strict
#
# Controls schema validation of the edited resource.
#
# Accepted values:
#
# strict:
#   Validates the input using a schema.
#   Invalid input causes the request to fail.
#
# true:
#   Same behavior as strict.
#
# warn:
#   Warns about unknown or duplicate fields when server-side
#   field validation is enabled.
#   Does not block the request for those warnings.
#
# ignore:
#   Does not perform schema validation.
#   Unknown or duplicate fields may be silently dropped.
#
# false:
#   Same behavior as ignore.
#
# Example: Strict validation (default).
kubectl edit deployment/mydeployment --validate=strict

# Example: Warn about unknown or duplicate fields.
kubectl edit deployment/mydeployment --validate=warn

# Example: Ignore schema validation.
kubectl edit deployment/mydeployment --validate=ignore

# Practical scenario:
# You accidentally type a field that does not exist in the Kubernetes
# Deployment schema.
#
# strict:
#   The request fails validation.
#
# warn:
#   Kubernetes can warn about the field and continue.
#
# ignore:
#   The field may be silently dropped.
#
# IMPORTANT:
# When server-side field validation is enabled on the API server,
# validation can happen on the server.
#
# If server-side field validation is unavailable, kubectl may fall back
# to less reliable client-side validation.
#
# Recommended:
# Keep strict validation unless you have a specific reason to use
# warn or ignore.


###############################################################################
# 20. --windows-line-endings
###############################################################################

# Option:
# --windows-line-endings
#
# Forces Windows-style line endings when editing.
#
# Windows line endings:
#   CRLF
#
# Unix/Linux line endings:
#   LF
#
# Default:
# Uses the native line-ending format of your operating system.
#
# Example:
kubectl edit deployment/mydeployment --windows-line-endings

# Practical scenario:
# You are working in an environment where Windows-style line endings
# are required by your editor or workflow.
#
# This option forces Windows line endings instead of relying on the
# operating-system default.


###############################################################################
# 21. HANDLING UPDATE ERRORS AND TEMPORARY FILES
###############################################################################

# Sometimes kubectl edit cannot update the resource.
#
# Common reason:
# Another user, controller, or tool changed the resource on the server
# while you were editing your local copy.
#
# Example scenario:
#
# 1. You run:
kubectl edit deployment/mydeployment
#
# 2. kubectl retrieves the Deployment.
#
# 3. While you are editing, another user updates the same Deployment.
#
# 4. You save your changes.
#
# 5. The update may fail because the live resource changed.
#
# kubectl creates a temporary file containing your unapplied changes.
#
# WHAT TO DO:
#
# 1. Read the error message carefully.
# 2. Locate the temporary file mentioned in the message.
# 3. Open the temporary file.
# 4. Retrieve the latest live resource.
# 5. Merge your intended changes into the latest version.
# 6. Try editing or applying the corrected configuration again.
#
# Retrieve the latest Deployment:
kubectl get deployment mydeployment -o yaml
#
# IMPORTANT:
# Do not blindly replace the newer resource with your older copy.
# Doing so could overwrite changes made by another user or controller.


###############################################################################
# 22. EDIT MULTIPLE RESOURCES
###############################################################################

# kubectl edit can work with multiple objects.
#
# Example: Edit resources from a directory.
kubectl edit -f ./manifests/

# Example: Edit multiple resource files.
kubectl edit -f deployment.yaml -f service.yaml

# IMPORTANT:
# Changes are applied one object at a time.
#
# If editing one object succeeds and a later object fails:
# The earlier successful update is not automatically rolled back.
#
# Review each resource carefully.


###############################################################################
# 23. COMMON REAL-WORLD WORKFLOWS
###############################################################################

# WORKFLOW 1:
# Change the image of a running Deployment.
#
# Open the Deployment:
kubectl edit deployment/mydeployment
#
# Find:
#   spec:
#     template:
#       spec:
#         containers:
#           - name: nginx
#             image: nginx:1.25
#
# Change the image to:
#             image: nginx:1.26
#
# Save and exit.
#
# Check the updated Deployment:
kubectl get deployment mydeployment
#
# Check rollout status:
kubectl rollout status deployment/mydeployment


# WORKFLOW 2:
# Change a Service type.
#
# Open:
kubectl edit svc/my-service
#
# Find:
#   spec:
#     type: ClusterIP
#
# Change to:
#   spec:
#     type: NodePort
#
# Save and exit.
#
# Check:
kubectl get svc my-service


# WORKFLOW 3:
# Edit a resource using JSON.
kubectl edit job.v1.batch/myjob -o json

# Make the required JSON changes, save and exit.


# WORKFLOW 4:
# Save the last-applied configuration annotation.
kubectl edit deployment/mydeployment --save-config

# Useful when you plan to use kubectl apply on the object in the future.


# WORKFLOW 5:
# Edit only the status subresource.
kubectl edit deployment mydeployment --subresource=status

# Use only when you understand the resource's status behavior and
# have permission to update the subresource.


###############################################################################
# 24. IMPORTANT DIFFERENCES: edit vs apply vs patch
###############################################################################

# kubectl edit:
# Opens a live resource in an editor.
# You manually modify the resource and save it.
#
# kubectl apply:
# Creates or updates resources using configuration files.
#
# kubectl patch:
# Changes selected fields without opening a full resource in an editor.
#
# Example: Edit a Deployment interactively.
kubectl edit deployment/mydeployment

# Example: Apply a saved manifest.
kubectl apply -f deployment.yaml

# Example: Change only the replica count.
kubectl patch deployment mydeployment \
    -p '{"spec":{"replicas":3}}'


###############################################################################
# 25. QUICK REFERENCE
###############################################################################

# Edit a Deployment:
kubectl edit deployment/mydeployment

# Edit a Service:
kubectl edit svc/registry

# Edit a Pod:
kubectl edit pod/nginx

# Use nano:
KUBE_EDITOR="nano" kubectl edit deployment/mydeployment

# Use JSON:
kubectl edit job.v1.batch/myjob -o json

# Use YAML:
kubectl edit deployment/mydeployment -o yaml

# Edit using a saved file:
kubectl edit -f deployment.yaml

# Edit resources recursively:
kubectl edit -f ./manifests/ -R

# Edit using Kustomize:
kubectl edit -k ./application/

# Specify field manager:
kubectl edit deployment/mydeployment --field-manager=my-manager

# Save last-applied configuration annotation:
kubectl edit deployment/mydeployment --save-config

# Output the generated patch:
kubectl edit deployment/mydeployment --output-patch

# Show managed fields:
kubectl edit deployment/mydeployment --show-managed-fields

# Edit a subresource:
kubectl edit deployment mydeployment --subresource=status

# Validate strictly:
kubectl edit deployment/mydeployment --validate=strict

# Force Windows line endings:
kubectl edit deployment/mydeployment --windows-line-endings

# Display help:
kubectl edit --help


###############################################################################
# FINAL REMINDER
###############################################################################

# kubectl edit is useful when you need to make a quick change directly
# to a resource that already exists in the cluster.
#
# Recommended workflow:
#
#   1. Inspect the resource:
#        kubectl get deployment mydeployment -o yaml
#
#   2. Open it for editing:
#        kubectl edit deployment/mydeployment
#
#   3. Make the required changes.
#
#   4. Save and exit the editor.
#
#   5. Verify the update:
#        kubectl describe deployment mydeployment
#
#   6. If it is a Deployment, check its rollout:
#        kubectl rollout status deployment/mydeployment
#
# CAUTION:
# kubectl edit changes live cluster resources.
# Always review what you are changing, especially in production.
#
# Keep your manifests in version control so that manual cluster changes
# can be tracked and reproduced.
###############################################################################
#!/bin/bash

################################################################################
# KUBECTL REPLACE - COMPLETE BEGINNER-FRIENDLY GUIDE
#
# Purpose:
#   Replace an existing Kubernetes resource using a YAML or JSON file,
#   a directory of manifests, a URL, or input received through stdin.
#
# IMPORTANT:
#   kubectl replace is an imperative replacement operation.
#   You must provide the complete resource configuration, not just the
#   fields you want to change.
#
#   Unlike kubectl apply, replace expects a full resource definition.
################################################################################


################################################################################
# 1. BASIC SYNTAX
################################################################################

# Syntax:
#
#   kubectl replace -f FILENAME
#
# FILENAME:
#   YAML or JSON file containing the Kubernetes resource configuration.
#
# You can also provide:
#
#   - A directory containing resource files.
#   - A URL containing a resource configuration.
#   - A dash (-) to read configuration from standard input.
#
# Example:
#
#   kubectl replace -f pod.yaml
#
# This sends the complete Pod configuration to the Kubernetes API server
# to replace the existing Pod configuration.


################################################################################
# 2. IMPORTANT: REPLACE REQUIRES THE COMPLETE RESOURCE
################################################################################

# Suppose you have an existing Deployment:
#
#   kubectl get deployment nginx
#
# You want to replace it.
#
# First, obtain its complete configuration:
#
#   kubectl get deployment nginx -o yaml
#
# Save the configuration:
#
#   kubectl get deployment nginx -o yaml > nginx.yaml
#
# Now nginx.yaml contains the current Deployment configuration.
#
# You can edit the file and replace the resource:
#
#   kubectl replace -f nginx.yaml
#
# IMPORTANT:
#
#   Do not create a file containing only the field you want to change.
#
#   For example, this is not a complete Deployment:
#
#       spec:
#         replicas: 3
#
#   A replacement requires the complete resource definition, including
#   the required apiVersion, kind, metadata, and resource specification.
#
#   Some server-generated metadata should generally be removed or handled
#   carefully when preparing a manifest for replacement, such as:
#
#       metadata.creationTimestamp
#       metadata.managedFields
#       metadata.uid
#       metadata.resourceVersion
#       status
#
#   In particular, resourceVersion is important for concurrency control
#   when replacing an existing object. A resourceVersion obtained from
#   the current object helps prevent accidentally overwriting changes
#   made by another client.
#
#   When using kubectl get -o yaml as a starting point, review the output
#   and remove fields that should not be supplied as desired configuration.


################################################################################
# 3. BASIC REPLACE EXAMPLES
################################################################################

#------------------------------------------------------------------------------
# Example 1: Replace a Pod using a JSON file
#------------------------------------------------------------------------------

#   kubectl replace -f ./pod.json
#
# Reads pod.json and replaces the existing resource described in the file.
#
# The resource must already exist for ordinary replacement.
#
# Example use:
#   You exported an existing Pod configuration, changed its configuration,
#   and want to send the updated complete definition to Kubernetes.


#------------------------------------------------------------------------------
# Example 2: Replace using YAML
#------------------------------------------------------------------------------

#   kubectl replace -f ./pod.yaml
#
# YAML and JSON formats are accepted.


#------------------------------------------------------------------------------
# Example 3: Replace using stdin
#------------------------------------------------------------------------------

#   cat pod.json | kubectl replace -f -
#
# The pipe sends the contents of pod.json to kubectl.
#
# The dash (-) means:
#
#   Read the manifest from standard input instead of a file.
#
# You can also use:
#
#   kubectl replace -f - < pod.yaml
#
# Useful when another command generates or modifies the YAML before
# passing it to kubectl.


#------------------------------------------------------------------------------
# Example 4: Replace a Pod image using a pipeline
#------------------------------------------------------------------------------

#   kubectl get pod mypod -o yaml \
#     | sed 's/\(image: myimage\):.*$/\1:v4/' \
#     | kubectl replace -f -
#
# Explanation:
#
#   kubectl get pod mypod -o yaml
#       Retrieves the complete Pod configuration.
#
#   |
#       Passes the output to the next command.
#
#   sed ...
#       Changes the image tag in the YAML.
#
#   |
#       Passes the modified YAML to kubectl replace.
#
#   kubectl replace -f -
#       Replaces the Pod using the modified complete configuration.
#
# IMPORTANT:
#   This is an illustrative example. The sed expression only matches
#   the specified image pattern.
#
#   If the Pod contains multiple containers, make sure you modify the
#   intended container's image.
#
#   Also, directly replacing an existing Pod may be restricted by
#   immutable Pod fields. For application image updates, prefer:
#
#       kubectl set image deployment/myapp mycontainer=myimage:v4
#
#   Updating a Deployment's Pod template allows the Deployment controller
#   to perform a managed rollout.


################################################################################
# 4. REPLACE VS APPLY VS PATCH VS EDIT
################################################################################

# kubectl replace:
#
#   Replaces an existing resource using a complete configuration.
#
# Example:
#
#   kubectl replace -f deployment.yaml
#
#   You provide the complete resource definition.


# kubectl apply:
#
#   Creates or updates resources declaratively using the supplied
#   configuration.
#
# Example:
#
#   kubectl apply -f deployment.yaml
#
#   Commonly used for managing Kubernetes resources through manifests.


# kubectl patch:
#
#   Updates selected fields without requiring you to provide the entire
#   resource configuration.
#
# Example:
#
#   kubectl patch deployment nginx \
#     -p '{"spec":{"replicas":3}}'
#
#   Useful for targeted changes.


# kubectl edit:
#
#   Opens an existing resource in an editor so you can modify it.
#
# Example:
#
#   kubectl edit deployment nginx
#
#   Useful for manually editing a live resource.


# QUICK COMPARISON:
#
#   replace = Replace using a complete resource definition.
#   apply   = Declaratively create or update using a manifest.
#   patch   = Change selected fields.
#   edit    = Open and manually edit a live resource.


################################################################################
# 5. FORCE REPLACE
################################################################################

#------------------------------------------------------------------------------
# --force
#------------------------------------------------------------------------------

# Description:
#   Immediately removes the existing resource from the API and bypasses
#   graceful deletion.
#
# Example:
#
#   kubectl replace --force -f ./pod.json
#
# This is a delete-and-recreate operation, not an ordinary in-place update.
#
# Typical sequence:
#
#   1. Delete the existing resource.
#   2. Create a new resource from the supplied manifest.
#
# When might you use it?
#
#   - A Pod needs to be recreated.
#   - An ordinary replacement cannot update an immutable field.
#   - You intentionally want to delete and recreate the resource.
#
# IMPORTANT WARNINGS:
#
#   - The resource may become temporarily unavailable.
#   - The recreated resource may receive a different UID.
#   - Workloads may be interrupted.
#   - Data or application state can be lost if it is not stored safely.
#   - PersistentVolumeClaims and other storage-related resources require
#     particular care.
#
#   Prefer updating a Deployment or StatefulSet through its Pod template
#   when you want a controlled workload rollout.
#
#   Force replacement is not the same as a normal rolling update.


################################################################################
# 6. OPTIONS AND FLAGS
################################################################################


#------------------------------------------------------------------------------
# --allow-missing-template-keys
# Default: true
#------------------------------------------------------------------------------

# Description:
#   Controls whether missing fields or map keys in templates cause errors.
#
# Default:
#
#   true
#
# This option is relevant only to Go-template and JSONPath output formats.
#
# Example:
#
#   kubectl replace -f deployment.yaml \
#     -o go-template \
#     --allow-missing-template-keys=true
#
# If true:
#   Missing template keys are ignored rather than causing an error.
#
# If false:
#   Missing template keys can cause template processing to fail.
#
# Example:
#
#   kubectl replace -f deployment.yaml \
#     -o jsonpath='{.metadata.labels.app}' \
#     --allow-missing-template-keys=false
#
# Important:
#   This does not control whether fields are allowed in the Kubernetes
#   resource manifest.
#   It controls template output behavior.


#------------------------------------------------------------------------------
# --cascade string[="background"]
# Default: background
#------------------------------------------------------------------------------

# Description:
#   Selects the deletion cascading strategy for dependent resources.
#
# Accepted values:
#
#   background
#   foreground
#   orphan
#
# This option matters when replacement involves deleting and recreating
# a resource, particularly with --force.
#
#
# 1. background
#
#   The owner resource is deleted first.
#   Kubernetes garbage collection removes dependent resources afterward.
#
# Example:
#
#   kubectl replace --force \
#     --cascade=background \
#     -f deployment.yaml
#
#   Background deletion allows dependent cleanup to happen asynchronously.
#
#
# 2. foreground
#
#   Kubernetes waits for dependent resources to be deleted before
#   completing deletion of the owner resource.
#
# Example:
#
#   kubectl replace --force \
#     --cascade=foreground \
#     -f deployment.yaml
#
#   Useful when you want dependent resources to be deleted before
#   the owner is considered fully deleted.
#
#
# 3. orphan
#
#   Deletes the owner resource but leaves its dependent resources behind.
#
# Example:
#
#   kubectl replace --force \
#     --cascade=orphan \
#     -f deployment.yaml
#
#   The dependent resources are not automatically deleted through
#   owner-reference garbage collection.
#
# IMPORTANT:
#   The cascade setting controls dependent-resource deletion behavior.
#   It does not mean the replacement is a normal in-place update.
#
#   Be careful when orphaning resources because they may remain running
#   without the controller that originally managed them.


#------------------------------------------------------------------------------
# --dry-run string[="unchanged"]
# Default: none
#------------------------------------------------------------------------------

# Description:
#   Controls whether the replacement operation is actually performed.
#
# Accepted values:
#
#   none
#   client
#   server
#
#
# 1. none
#
#   Performs the actual replacement operation.
#
# Example:
#
#   kubectl replace -f deployment.yaml --dry-run=none
#
#   This is the default behavior.
#
#
# 2. client
#
#   Prints the object that would be sent without sending it to the
#   Kubernetes API server.
#
# Example:
#
#   kubectl replace -f deployment.yaml --dry-run=client
#
#   Useful for checking the locally prepared object.
#
#
# 3. server
#
#   Sends the request to the API server for processing without persisting
#   the resource.
#
# Example:
#
#   kubectl replace -f deployment.yaml --dry-run=server
#
#   This can test server-side validation and admission behavior without
#   saving the replacement.
#
# IMPORTANT:
#   Server dry-run requires API server support for dry-run requests.
#
#   Dry-run does not permanently update the resource.
#
#   Client dry-run and server dry-run are different:
#
#       client = Local processing.
#       server = API server processes the request without persisting it.


#------------------------------------------------------------------------------
# --field-manager string
# Default: kubectl-replace
#------------------------------------------------------------------------------

# Description:
#   Specifies the name of the manager used to track field ownership.
#
# Default:
#
#   kubectl-replace
#
# Kubernetes tracks which managers have managed fields on an object.
#
# Example:
#
#   kubectl replace -f deployment.yaml \
#     --field-manager=my-deployment-manager
#
# Why is this useful?
#
#   - Helps identify which client or process manages fields.
#   - Helps track field ownership information.
#   - Can be useful when multiple tools manage Kubernetes resources.
#
# Inspect managed fields:
#
#   kubectl get deployment nginx \
#     -o yaml \
#     --show-managed-fields
#
# Important:
#   Field management is metadata about how fields are managed.
#   It is not the same as Kubernetes RBAC permissions.


#------------------------------------------------------------------------------
# -f, --filename strings
#------------------------------------------------------------------------------

# Description:
#   Specifies the file, directory, or URL containing the resource
#   configuration to replace.
#
# Short form:
#
#   -f
#
# Long form:
#
#   --filename
#
#
# Example 1: YAML file
#
#   kubectl replace -f deployment.yaml
#
#
# Example 2: JSON file
#
#   kubectl replace -f pod.json
#
#
# Example 3: Multiple files
#
#   kubectl replace -f deployment.yaml -f service.yaml
#
#
# Example 4: Directory
#
#   kubectl replace -f ./kubernetes-manifests/
#
#
# Example 5: URL
#
#   kubectl replace -f https://example.com/manifests/pod.yaml
#
#
# Example 6: Standard input
#
#   cat deployment.yaml | kubectl replace -f -
#
# IMPORTANT:
#   The supplied configuration must contain complete resource definitions
#   for the resources being replaced.
#
#   A directory or URL must contain valid Kubernetes configuration files.


#------------------------------------------------------------------------------
# --force
#------------------------------------------------------------------------------

# Description:
#   Forces immediate removal of the existing resource and then recreates
#   it using the supplied configuration.
#
# Example:
#
#   kubectl replace --force -f pod.yaml
#
# Important:
#   This is potentially disruptive.
#   See the FORCE REPLACE section above before using it.


#------------------------------------------------------------------------------
# --grace-period int
# Default: -1
#------------------------------------------------------------------------------

# Description:
#   Specifies how many seconds Kubernetes should allow a resource to
#   terminate gracefully during deletion.
#
# Default:
#
#   -1
#
# A negative value means kubectl uses the normal/default grace period
# specified by the resource and Kubernetes behavior.
#
#
# Example 1: Use the default grace period
#
#   kubectl replace --force \
#     --grace-period=-1 \
#     -f pod.yaml
#
#
# Example 2: One-second grace period
#
#   kubectl replace --force \
#     --grace-period=1 \
#     -f pod.yaml
#
# A value of 1 requests a very short graceful termination period.
#
#
# Example 3: Zero-second grace period
#
#   kubectl replace --force \
#     --grace-period=0 \
#     -f pod.yaml
#
# A zero grace period requests immediate termination.
#
# IMPORTANT:
#
#   - A grace period of 0 can only be used with --force.
#   - A short grace period may prevent an application from shutting down
#     cleanly.
#   - Applications may need time to finish requests, flush data, or close
#     connections.
#
#   Use short grace periods only when you understand the impact.


#------------------------------------------------------------------------------
# -h, --help
#------------------------------------------------------------------------------

# Description:
#   Displays help information for kubectl replace.
#
# Example:
#
#   kubectl replace --help
#
# Useful when you want to check the available options and their descriptions.


#------------------------------------------------------------------------------
# -k, --kustomize string
#------------------------------------------------------------------------------

# Description:
#   Processes a Kustomize directory and uses the generated resources
#   for the replace operation.
#
# Example:
#
#   kubectl replace -k ./overlays/production
#
# The directory should contain a Kustomize configuration such as:
#
#   kustomization.yaml
#
# Kustomize builds the resources described by that configuration.
#
# IMPORTANT:
#
#   - This option cannot be used together with -f.
#   - This option cannot be used together with -R.
#
# Valid:
#
#   kubectl replace -k ./production
#
# Not valid:
#
#   kubectl replace -k ./production -f deployment.yaml
#
# Not valid:
#
#   kubectl replace -k ./production -R
#
# Remember:
#
#   kubectl kustomize ./production
#       Builds and prints manifests.
#
#   kubectl replace -k ./production
#       Uses the Kustomize output for replacement.
#
#   kubectl apply -k ./production
#       Uses the Kustomize output for declarative apply.


#------------------------------------------------------------------------------
# -o, --output string
#------------------------------------------------------------------------------

# Description:
#   Specifies the output format.
#
# Supported formats:
#
#   json
#   yaml
#   kyaml
#   name
#   go-template
#   go-template-file
#   template
#   templatefile
#   jsonpath
#   jsonpath-as-json
#   jsonpath-file
#
#
# Example 1: JSON output
#
#   kubectl replace -f deployment.yaml -o json
#
#
# Example 2: YAML output
#
#   kubectl replace -f deployment.yaml -o yaml
#
#
# Example 3: Resource name output
#
#   kubectl replace -f deployment.yaml -o name
#
#
# Example 4: Go template
#
#   kubectl replace -f deployment.yaml \
#     -o go-template \
#     --template='{{.metadata.name}}'
#
#
# Example 5: JSONPath
#
#   kubectl replace -f deployment.yaml \
#     -o jsonpath='{.metadata.name}'
#
# IMPORTANT:
#   Output formatting controls how the resulting object is displayed.
#   It does not change the replacement strategy.
#
#   The exact output available can depend on the command's response
#   and the selected output format.


#------------------------------------------------------------------------------
# --raw string
#------------------------------------------------------------------------------

# Description:
#   Specifies a raw URI to PUT to the Kubernetes API server.
#
# The request uses the transport and authentication configuration
# specified by the active kubeconfig.
#
# Example:
#
#   kubectl replace --raw /api/v1/namespaces/default/pods/mypod \
#     -f pod.json
#
# The raw URI identifies the API endpoint.
#
# This is a lower-level way to interact with the Kubernetes API.
#
# When might you use it?
#
#   - You need to call a specific API endpoint.
#   - You are troubleshooting API behavior.
#   - You understand the API path and request format.
#
# IMPORTANT:
#   Raw API requests require knowledge of Kubernetes API paths,
#   resource types, namespaces, and API versions.
#
#   For normal resource replacement, prefer:
#
#       kubectl replace -f pod.yaml
#
#   Use --raw only when you specifically need direct API access.


#------------------------------------------------------------------------------
# -R, --recursive
#------------------------------------------------------------------------------

# Description:
#   Processes directories recursively when using -f or --filename.
#
# Example directory:
#
#   manifests/
#   |
#   |-- deployment.yaml
#   |
#   |-- services/
#   |   |-- frontend.yaml
#   |   |-- backend.yaml
#   |
#   |-- config/
#       |-- configmap.yaml
#
# Example:
#
#   kubectl replace -R -f ./manifests
#
# kubectl searches the directory and its subdirectories for configuration
# files to process.
#
# Useful when:
#
#   Your Kubernetes manifests are organized into multiple directories.
#
# IMPORTANT:
#   Recursive processing does not turn partial manifests into complete
#   replacement configurations.
#
#   Every resource being replaced still needs an appropriate complete
#   definition.
#
#   Cannot be combined with -k/--kustomize.


#------------------------------------------------------------------------------
# --save-config
#------------------------------------------------------------------------------

# Description:
#   Saves the current configuration of the object in its
#   kubectl.kubernetes.io/last-applied-configuration annotation.
#
# Example:
#
#   kubectl replace -f deployment.yaml --save-config
#
# Why is this useful?
#
#   It can help prepare an object for future use with kubectl apply.
#
# The annotation stores a representation of the applied configuration.
#
# Inspect it:
#
#   kubectl get deployment nginx \
#     -o jsonpath='{.metadata.annotations.kubectl\.kubernetes\.io/last-applied-configuration}'
#
# IMPORTANT:
#
#   - This does not change the replacement into an apply operation.
#   - It does not mean kubectl replace uses the annotation to merge fields.
#   - The annotation may contain configuration details, so be careful
#     if sensitive values are included in manifests.


#------------------------------------------------------------------------------
# --show-managed-fields
#------------------------------------------------------------------------------

# Description:
#   Includes managedFields in JSON or YAML output.
#
# By default, managedFields may be omitted from normal output.
#
# Example:
#
#   kubectl replace -f deployment.yaml \
#     -o yaml \
#     --show-managed-fields
#
# managedFields can show:
#
#   - Which manager owns fields.
#   - Which operation managed the fields.
#   - When field ownership was recorded.
#
# Useful when troubleshooting field ownership or interactions between
# multiple Kubernetes management tools.
#
# Important:
#   This controls output visibility.
#   It does not grant or change permissions.


#------------------------------------------------------------------------------
# --subresource string
#------------------------------------------------------------------------------

# Description:
#   Specifies that replace should operate on a subresource of the
#   requested Kubernetes object.
#
# A subresource is a specific API endpoint associated with a resource.
#
# Examples of Kubernetes subresources:
#
#   status
#   scale
#
#
# Example 1: Replace a Deployment scale subresource
#
#   kubectl get deployment nginx -o json \
#     | jq '.spec.replicas = 3' \
#     | kubectl replace --subresource=scale -f -
#
# This example modifies the replicas value in the scale representation
# and sends it to the Deployment scale subresource.
#
#
# Example 2: Replace a status subresource
#
#   kubectl replace --subresource=status -f resource-status.yaml
#
# This operates on the status subresource if the resource and API server
# support that operation.
#
# IMPORTANT:
#
#   - Not every resource supports every subresource.
#   - The supplied object must match the expected subresource format.
#   - RBAC permissions may differ for the main resource and subresource.
#
#   For example, updating a resource's status may require the
#   resource/status permission rather than ordinary resource update access.


#------------------------------------------------------------------------------
# --template string
#------------------------------------------------------------------------------

# Description:
#   Specifies a Go template string or a path to a template file.
#
# Used with:
#
#   -o go-template
#   -o go-template-file
#
# Example 1: Display resource name
#
#   kubectl replace -f deployment.yaml \
#     -o go-template \
#     --template='{{.metadata.name}}'
#
#
# Example 2: Display namespace
#
#   kubectl replace -f deployment.yaml \
#     -o go-template \
#     --template='{{.metadata.namespace}}'
#
#
# Example 3: Use a template file
#
#   kubectl replace -f deployment.yaml \
#     -o go-template-file \
#     --template=template.txt
#
# Go templates allow you to select and format fields from the returned
# Kubernetes object.
#
# Important:
#   This is for output formatting, not for changing the resource manifest.


#------------------------------------------------------------------------------
# --timeout duration
#------------------------------------------------------------------------------

# Description:
#   Specifies how long kubectl waits before giving up on a deletion.
#
# Example values:
#
#   30s
#   1m
#   2m
#   5m
#
# Example:
#
#   kubectl replace --force \
#     --timeout=2m \
#     -f pod.yaml
#
# Useful when:
#
#   The old resource takes time to disappear because of finalizers or
#   deletion processing.
#
# Important:
#   This is particularly relevant to deletion involved in force replacement.
#   It is not the same as the Pod's termination grace period.
#
# Difference:
#
#   --timeout:
#       How long kubectl waits for deletion to complete.
#
#   --grace-period:
#       How long the resource is allowed to terminate gracefully.


#------------------------------------------------------------------------------
# --validate string[="strict"]
# Default: strict
#------------------------------------------------------------------------------

# Description:
#   Controls validation of the input resource configuration.
#
# Accepted values:
#
#   strict
#   true
#   warn
#   ignore
#   false
#
#
# 1. strict
#
#   Validates the configuration using a schema.
#   Invalid fields can cause the request to fail.
#
# Example:
#
#   kubectl replace -f deployment.yaml --validate=strict
#
#   This is the default behavior.
#
#
# 2. true
#
#   Equivalent to strict.
#
# Example:
#
#   kubectl replace -f deployment.yaml --validate=true
#
#
# 3. warn
#
#   Warns about unknown or duplicate fields when server-side
#   field validation is supported.
#
# Example:
#
#   kubectl replace -f deployment.yaml --validate=warn
#
#   The request is not blocked solely because of those warnings.
#
#
# 4. ignore
#
#   Disables schema validation for the input.
#   Unknown or duplicate fields may be silently dropped.
#
# Example:
#
#   kubectl replace -f deployment.yaml --validate=ignore
#
#
# 5. false
#
#   Equivalent to ignore.
#
# Example:
#
#   kubectl replace -f deployment.yaml --validate=false
#
#
# IMPORTANT:
#
#   strict is generally the safest choice.
#
#   Validation helps detect:
#
#       - Incorrect field names.
#       - Unknown fields.
#       - Duplicate fields.
#       - Invalid resource configuration.
#
#   Server-side validation depends on API server support.
#   If server-side field validation is unavailable, kubectl may fall back
#   to less reliable client-side validation.
#
#   Ignoring validation does not make an invalid Kubernetes configuration
#   valid.


#------------------------------------------------------------------------------
# --wait
#------------------------------------------------------------------------------

# Description:
#   If true, waits for resources to be completely gone before returning.
#
# This includes waiting for finalizers to finish their work.
#
# Example:
#
#   kubectl replace --force \
#     --wait=true \
#     -f pod.yaml
#
# When might you use it?
#
#   You want kubectl to wait for the old resource's deletion to finish
#   before the command returns.
#
# Finalizers:
#
#   Finalizers are metadata entries that allow controllers to perform
#   cleanup before Kubernetes completes deletion.
#
# Example:
#
#   A resource may have a finalizer that requires an external cleanup
#   operation before deletion can finish.
#
# IMPORTANT:
#
#   Waiting for deletion is different from waiting for an application
#   to become Ready.
#
#   --wait does not mean the newly created Pod or Deployment is healthy.
#
#   Use rollout status to check a Deployment rollout:
#
#       kubectl rollout status deployment/nginx


################################################################################
# 7. PRACTICAL SCENARIO: REPLACE A DEPLOYMENT
################################################################################

# Scenario:
#
#   You have an existing Deployment named nginx.
#   You want to change its replica count from 2 to 4 using replace.
#
# Step 1: Export the current Deployment.
#
#   kubectl get deployment nginx -o yaml > nginx.yaml
#
# Step 2: Open the file.
#
#   vi nginx.yaml
#
# Step 3: Change:
#
#   spec:
#     replicas: 2
#
# To:
#
#   spec:
#     replicas: 4
#
# Step 4: Review the complete manifest.
#
#   cat nginx.yaml
#
# Step 5: Replace the Deployment.
#
#   kubectl replace -f nginx.yaml
#
# Step 6: Verify the replica count.
#
#   kubectl get deployment nginx
#
# Step 7: Check the rollout.
#
#   kubectl rollout status deployment/nginx
#
# IMPORTANT:
#   Preserve the resourceVersion from the exported live object when
#   performing an ordinary replacement if you want Kubernetes to detect
#   concurrent modifications.
#
#   If another user changes the object after you export it, the
#   replacement may fail with a resource version conflict.
#
#   Retrieve the latest object and review the changes before retrying.


################################################################################
# 8. PRACTICAL SCENARIO: REPLACE USING STDIN
################################################################################

# Scenario:
#
#   You want to change a Deployment image using a command pipeline.
#
# Example:
#
#   kubectl get deployment nginx -o yaml \
#     | sed 's|image: nginx:1.25|image: nginx:1.26|' \
#     | kubectl replace -f -
#
# Explanation:
#
#   1. Get the complete Deployment YAML.
#   2. Change the image tag.
#   3. Send the modified YAML to kubectl replace.
#
# Verify:
#
#   kubectl get deployment nginx \
#     -o jsonpath='{.spec.template.spec.containers[*].image}'
#
#   kubectl rollout status deployment/nginx
#
# NOTE:
#   For a normal Deployment image update, this is simpler and usually
#   preferable:
#
#       kubectl set image deployment/nginx nginx=nginx:1.26
#
#   The Deployment controller then manages the rollout.


################################################################################
# 9. PRACTICAL SCENARIO: FORCE REPLACE A POD
################################################################################

# Scenario:
#
#   An existing Pod cannot be updated because you changed an immutable
#   field.
#
# You may intentionally delete and recreate the Pod:
#
#   kubectl get pod mypod -o yaml > mypod.yaml
#
#   vi mypod.yaml
#
#   kubectl replace --force -f mypod.yaml
#
# Verify:
#
#   kubectl get pod mypod
#
# IMPORTANT:
#
#   Force replacement deletes the existing Pod.
#   It can interrupt application traffic and cause downtime.
#
#   If the Pod is managed by a Deployment, normally update the
#   Deployment instead:
#
#       kubectl edit deployment myapp
#
#   Or:
#
#       kubectl set image deployment/myapp mycontainer=myimage:v2
#
#   Let the controller manage Pod replacement.


################################################################################
# 10. RESOURCE VERSION AND CONCURRENT UPDATES
################################################################################

# Kubernetes uses resourceVersion to help prevent one client from
# accidentally overwriting another client's changes.
#
# Example:
#
#   kubectl get deployment nginx -o yaml > nginx.yaml
#
#   vi nginx.yaml
#
#   kubectl replace -f nginx.yaml
#
# Imagine another administrator updates the Deployment after you
# export nginx.yaml but before you replace it.
#
# Your replacement may fail with a conflict because the resourceVersion
# in your file is no longer current.
#
# This protects the newer changes from being silently overwritten.
#
# Recommended approach:
#
#   1. Retrieve the latest resource.
#   2. Review the current configuration.
#   3. Reapply your intended modification.
#   4. Retry the replacement.
#
# Do not blindly remove resourceVersion to bypass a conflict.
# Understand the concurrency implications first.


################################################################################
# 11. COMMON ERRORS AND TROUBLESHOOTING
################################################################################

#------------------------------------------------------------------------------
# Error 1: NotFound
#------------------------------------------------------------------------------

# Possible message:
#
#   Error from server (NotFound): deployments.apps "nginx" not found
#
# Meaning:
#   The resource does not exist in the selected namespace.
#
# Check:
#
#   kubectl get deployments
#
# Check another namespace:
#
#   kubectl get deployments -n production
#
# Replace in the correct namespace:
#
#   kubectl replace -n production -f deployment.yaml


#------------------------------------------------------------------------------
# Error 2: Conflict
#------------------------------------------------------------------------------

# Possible message:
#
#   Operation cannot be fulfilled because the object has been modified
#
# Meaning:
#   The resource changed after you retrieved its configuration.
#
# Solution:
#
#   Retrieve the latest version:
#
#       kubectl get deployment nginx -o yaml > nginx.yaml
#
#   Reapply your intended change and retry:
#
#       kubectl replace -f nginx.yaml


#------------------------------------------------------------------------------
# Error 3: Invalid
#------------------------------------------------------------------------------

# Possible cause:
#   The YAML or JSON is malformed or contains invalid resource fields.
#
# Check YAML formatting:
#
#   kubectl replace --dry-run=client -f deployment.yaml
#
# Check server-side validation:
#
#   kubectl replace --dry-run=server -f deployment.yaml
#
# Use strict validation:
#
#   kubectl replace --validate=strict -f deployment.yaml


#------------------------------------------------------------------------------
# Error 4: Immutable field
#------------------------------------------------------------------------------

# Possible cause:
#   You tried to change a field that Kubernetes does not allow to be
#   modified after resource creation.
#
# Example:
#   Certain Pod specification fields are immutable.
#
# Possible solution:
#
#   For a standalone Pod, deletion and recreation may be necessary.
#
#   For a Deployment, update its Pod template and let the controller
#   create replacement Pods.
#
#   Do not use --force without understanding the impact.


#------------------------------------------------------------------------------
# Error 5: Forbidden
#------------------------------------------------------------------------------

# Possible cause:
#   Your Kubernetes identity does not have permission to replace
#   the resource.
#
# Check:
#
#   kubectl auth can-i update deployments
#
# Check a namespaced resource:
#
#   kubectl auth can-i update deployments -n production
#
# Check a specific resource:
#
#   kubectl auth can-i update deployment/nginx -n production
#
# Remember:
#   Replacing a resource generally requires appropriate update permission.
#   Force replacement may also require delete and create permissions.


################################################################################
# 12. RELATED COMMANDS
################################################################################

# Get a resource:
#
#   kubectl get deployment nginx
#
# Get full YAML:
#
#   kubectl get deployment nginx -o yaml
#
# Replace from file:
#
#   kubectl replace -f deployment.yaml
#
# Replace from stdin:
#
#   cat deployment.yaml | kubectl replace -f -
#
# Preview locally:
#
#   kubectl replace --dry-run=client -f deployment.yaml
#
# Preview through API server:
#
#   kubectl replace --dry-run=server -f deployment.yaml
#
# Apply declaratively:
#
#   kubectl apply -f deployment.yaml
#
# Patch selected fields:
#
#   kubectl patch deployment nginx \
#     -p '{"spec":{"replicas":3}}'
#
# Edit a live resource:
#
#   kubectl edit deployment nginx
#
# Change image:
#
#   kubectl set image deployment/nginx nginx=nginx:1.26
#
# Check rollout:
#
#   kubectl rollout status deployment/nginx
#
# Check events:
#
#   kubectl get events
#
# Check permissions:
#
#   kubectl auth can-i update deployments


################################################################################
# 13. IMPORTANT THINGS TO REMEMBER
################################################################################

# 1. kubectl replace replaces an existing resource using a complete
#    YAML or JSON configuration.
#
# 2. Use -f to specify a file, directory, or URL.
#
# 3. Use -f - to read configuration from stdin.
#
# 4. Use -k to process a Kustomize directory.
#
# 5. Use -R to process directories recursively with -f.
#
# 6. --dry-run=client performs local processing without sending the
#    replacement request.
#
# 7. --dry-run=server sends the request for server-side processing
#    without persisting the resource.
#
# 8. --force deletes and recreates the resource.
#
# 9. --grace-period controls the termination grace period.
#
# 10. --timeout controls how long kubectl waits for deletion.
#
# 11. --cascade controls what happens to dependent resources during
#     deletion.
#
# 12. --wait controls whether kubectl waits for deletion to finish.
#
# 13. --validate controls input schema validation.
#
# 14. resourceVersion helps protect against concurrent modifications.
#
# 15. For ordinary Deployment updates, kubectl apply or kubectl set
#     image is often more convenient than replacing the full object.
#
# 16. Be especially careful with --force because it can cause downtime
#     or data loss.


################################################################################
# END OF KUBECTL REPLACE GUIDE
################################################################################
#!/bin/bash

###############################################################################
# KUBECTL DIFF
#
# PURPOSE:
# Compare the current live Kubernetes resources with the configuration
# that would result if you applied your YAML or JSON manifests.
#
# IMPORTANT:
# - kubectl diff does NOT apply or change resources.
# - It only shows what would change.
# - Output is always YAML-based diff output.
# - Useful for reviewing changes before running kubectl apply.
###############################################################################


###############################################################################
# 1. BASIC SYNTAX
###############################################################################

# General syntax:
kubectl diff -f FILENAME

# -f specifies the manifest file, directory, or URL containing configuration.
#
# Example:
kubectl diff -f pod.yaml

# Kubernetes compares:
#   1. The current live Pod in the cluster.
#   2. The Pod configuration described in pod.yaml.
#
# It displays the differences without changing the live Pod.


###############################################################################
# 2. PRACTICAL EXAMPLES
###############################################################################

# Example 1: Compare a Pod manifest against the live cluster.
kubectl diff -f pod.json

# Scenario:
# You have a Pod manifest named pod.json.
# You changed its container image from nginx:1.25 to nginx:1.26.
# This command shows the difference before applying the change.


# Example 2: Read a manifest from standard input.
cat service.yaml | kubectl diff -f -

# The single dash (-) means:
# Read the configuration from standard input instead of a file.
#
# Scenario:
# Another command generates YAML and sends it directly to kubectl diff.
#
# Example:
echo "
apiVersion: v1
kind: Service
metadata:
  name: my-service
spec:
  selector:
    app: my-app
  ports:
    - port: 80
      targetPort: 8080
" | kubectl diff -f -


# Example 3: Compare all manifests in a directory.
kubectl diff -f ./manifests/

# Scenario:
# Your directory contains deployment.yaml, service.yaml and configmap.yaml.
# kubectl compares the resources described by those files.


# Example 4: Recursively process directories.
kubectl diff -f ./manifests/ -R

# -R processes directories recursively.
#
# Scenario:
# Your manifests are organized into subdirectories:
#
# manifests/
#   application/
#     deployment.yaml
#     service.yaml
#   database/
#     deployment.yaml
#     service.yaml
#
# Recursive processing helps include manifests in nested directories.


###############################################################################
# 3. UNDERSTANDING DIFF OUTPUT
###############################################################################

# Example:
#
# - image: nginx:1.25
# + image: nginx:1.26
#
# Meaning:
# - A minus (-) indicates the old/live value being removed or replaced.
# - A plus (+) indicates the proposed value.
#
# In this example:
# The live configuration uses nginx:1.25.
# The proposed configuration uses nginx:1.26.
#
# No change is made until you actually apply the configuration.


###############################################################################
# 4. EXIT STATUS
###############################################################################

# kubectl diff returns different exit codes depending on the result.
#
# Exit code 0:
# No differences were found.
#
# Exit code 1:
# Differences were found.
#
# Exit code greater than 1:
# kubectl or the diff command encountered an error.
#
# Example:
kubectl diff -f deployment.yaml

# Check the exit code immediately after running the command:
echo $?

# Example using shell conditions:
kubectl diff -f deployment.yaml

if [ $? -eq 0 ]; then
    echo "No differences found."
elif [ $? -eq 1 ]; then
    echo "Differences found. Review before applying."
else
    echo "An error occurred while running diff."
fi

# IMPORTANT:
# Exit code 1 does not necessarily mean the command failed.
# It normally means that differences were found.


###############################################################################
# 5. EXTERNAL DIFF COMMAND
###############################################################################

# Environment variable:
# KUBECTL_EXTERNAL_DIFF
#
# Allows you to choose a custom diff program instead of the default diff
# command available in your system PATH.
#
# By default, kubectl runs:
# diff -u -N
#
# -u:
# Displays differences in unified diff format.
#
# -N:
# Treats absent files as empty files.
#
# Example: Use colordiff instead of the default diff command.
export KUBECTL_EXTERNAL_DIFF="colordiff -N -u"

kubectl diff -f deployment.yaml

# colordiff can display differences using colors.
#
# You must have the selected external diff program installed and available
# in your PATH.
#
# You can also set the variable for only one command:
KUBECTL_EXTERNAL_DIFF="colordiff -N -u" kubectl diff -f service.yaml

# IMPORTANT:
# A custom diff command is expected to follow kubectl's exit-code convention:
#   0  = No differences
#   1  = Differences found
#   >1 = Error


###############################################################################
# 6. --concurrency
###############################################################################

# Option:
# --concurrency int
#
# Default: 1
#
# Controls how many Kubernetes objects kubectl processes in parallel
# while comparing them with live resources.
#
# Higher concurrency:
# - Can make large diffs faster.
# - Uses more CPU, memory and I/O over a shorter period.
#
# Example: Process up to 5 objects in parallel.
kubectl diff -f ./manifests/ --concurrency=5

# Example: Process one object at a time.
kubectl diff -f ./manifests/ --concurrency=1

# Practical scenario:
# You have hundreds of manifests.
# Increasing concurrency may reduce the time required to compare them.
#
# Use a reasonable value on clusters or machines with limited resources.


###############################################################################
# 7. --field-manager
###############################################################################

# Option:
# --field-manager string
#
# Default: kubectl-client-side-apply
#
# Specifies the name of the manager used to track ownership of fields
# in Kubernetes objects.
#
# Kubernetes uses field ownership to understand which manager manages
# particular fields, especially with server-side apply.
#
# Example:
kubectl diff -f deployment.yaml \
    --field-manager=my-deployment-manager

# Practical scenario:
# Your team uses a custom manager name when managing Kubernetes resources.
# You can use the same manager name when checking the proposed changes.
#
# The manager name can affect how field ownership and conflicts are evaluated.


###############################################################################
# 8. -f / --filename
###############################################################################

# Option:
# -f, --filename strings
#
# Specifies the configuration source to compare.
#
# Accepted sources include:
# - A YAML file.
# - A JSON file.
# - A directory containing manifests.
# - A URL pointing to configuration.
#
# Example: YAML file.
kubectl diff -f deployment.yaml

# Example: JSON file.
kubectl diff -f pod.json

# Example: Directory.
kubectl diff -f ./kubernetes/

# Example: Multiple files.
kubectl diff -f deployment.yaml -f service.yaml

# Example: URL.
kubectl diff -f https://example.com/kubernetes/deployment.yaml

# Example: Standard input.
cat deployment.yaml | kubectl diff -f -

# Practical scenario:
# You updated a Deployment manifest and want to check whether the live
# Deployment will change before applying it.


###############################################################################
# 9. --force-conflicts
###############################################################################

# Option:
# --force-conflicts
#
# If enabled, server-side apply forces proposed changes even when they
# conflict with fields owned by another manager.
#
# This option is relevant when using server-side apply.
#
# Example:
kubectl diff -f deployment.yaml \
    --server-side \
    --force-conflicts

# Practical scenario:
# Manager A owns a particular field in a Deployment.
# You want to check the result of applying a configuration that takes
# ownership of that field.
#
# --force-conflicts tells server-side apply to force the ownership change
# rather than stop because of the conflict.
#
# IMPORTANT:
# Use this carefully. Forcing conflicts can take field ownership away
# from another manager.
#
# kubectl diff still previews changes; it does not itself apply them.


###############################################################################
# 10. -h / --help
###############################################################################

# Option:
# -h, --help
#
# Displays help information for kubectl diff.
#
# Example:
kubectl diff --help

# Useful when you want to check available flags and syntax.


###############################################################################
# 11. -k / --kustomize
###############################################################################

# Option:
# -k, --kustomize string
#
# Processes a Kustomize directory.
#
# A Kustomize directory contains a kustomization.yaml file that describes
# how Kubernetes manifests should be combined or customized.
#
# Example directory:
#
# application/
#   kustomization.yaml
#   deployment.yaml
#   service.yaml
#
# Example:
kubectl diff -k ./application/

# Kubernetes builds the final configuration from the Kustomize directory
# and compares it against the live cluster resources.
#
# Practical scenario:
# You maintain different configuration overlays for development and
# production.
#
# Example:
kubectl diff -k ./overlays/development/
kubectl diff -k ./overlays/production/

# IMPORTANT:
# --kustomize cannot be used together with:
#   -f / --filename
#   -R / --recursive


###############################################################################
# 12. --prune
###############################################################################

# Option:
# --prune
#
# Includes resources that would be deleted by pruning in the diff.
#
# Without prune:
# kubectl diff primarily compares the resources described by your
# configuration with their live versions.
#
# With prune:
# It can also show resources that would be removed because they are not
# included in the selected configuration but are within the pruning scope.
#
# Example:
kubectl diff -f ./manifests/ --prune

# Practical scenario:
# Your application currently has:
#   deployment.yaml
#   service.yaml
#   configmap.yaml
#
# You remove configmap.yaml from the set of managed manifests.
# With pruning enabled, the diff can show that the ConfigMap would be deleted.
#
# IMPORTANT:
# kubectl diff only previews the proposed pruning changes.
# It does not delete the resources.


###############################################################################
# 13. -l / --selector
###############################################################################

# Option:
# -l, --selector string
#
# Filters resources using Kubernetes labels.
#
# Supported operators:
#   =       Equal to
#   ==      Equal to
#   !=      Not equal to
#   in      Value must be in a specified set
#   notin   Value must not be in a specified set
#
# Multiple label conditions are combined using AND.
# A resource must satisfy every specified condition.
#
# Example: Select resources with app=backend.
kubectl diff -f ./manifests/ -l app=backend

# Example: Select resources with app equal to backend.
kubectl diff -f ./manifests/ -l app==backend

# Example: Exclude resources with environment=development.
kubectl diff -f ./manifests/ -l environment!=development

# Example: Select resources whose environment is development or staging.
kubectl diff -f ./manifests/ -l 'environment in (development,staging)'

# Example: Exclude resources whose environment is development or staging.
kubectl diff -f ./manifests/ -l 'environment notin (development,staging)'

# Example: Combine multiple conditions.
kubectl diff -f ./manifests/ \
    -l 'app=backend,environment=production'

# Meaning:
# A resource must have:
#   app=backend
# AND
#   environment=production
#
# Practical scenario:
# Your manifests contain resources for several applications.
# You want to compare only resources labeled app=backend.


###############################################################################
# 14. --prune-allowlist
###############################################################################

# Option:
# --prune-allowlist strings
#
# Specifies the allowed resource types for pruning.
#
# Format:
# group/version/kind
#
# This option overwrites the default allowlist used with --prune.
#
# Example:
kubectl diff -f ./manifests/ \
    --prune \
    --prune-allowlist=apps/v1/Deployment

# This example sets Deployment as the allowed resource type for pruning.
#
# Example with multiple allowed resource types:
kubectl diff -f ./manifests/ \
    --prune \
    --prune-allowlist=apps/v1/Deployment \
    --prune-allowlist=/v1/Service

# Explanation:
# apps/v1/Deployment:
#   API group = apps
#   Version   = v1
#   Kind      = Deployment
#
# /v1/Service:
#   Core API group = empty
#   Version        = v1
#   Kind           = Service
#
# IMPORTANT:
# This replaces the default allowlist rather than simply adding one
# resource type to it.
#
# Check the pruning behavior carefully before using this option.


###############################################################################
# 15. -R / --recursive
###############################################################################

# Option:
# -R, --recursive
#
# Processes the directory specified with -f recursively.
#
# Useful when related manifests are stored in nested directories.
#
# Example:
kubectl diff -f ./manifests/ --recursive

# Example directory:
#
# manifests/
#   frontend/
#     deployment.yaml
#     service.yaml
#   backend/
#     deployment.yaml
#     service.yaml
#   database/
#     deployment.yaml
#
# Recursive processing includes manifests in nested directories.
#
# IMPORTANT:
# This option is used with -f / --filename.
# It cannot be combined with -k / --kustomize.


###############################################################################
# 16. --server-side
###############################################################################

# Option:
# --server-side
#
# If true, the apply operation used for calculating the diff runs on
# the Kubernetes API server instead of being performed client-side.
#
# Server-side apply uses the API server to process the configuration
# and track field ownership.
#
# Example:
kubectl diff -f deployment.yaml --server-side

# Example with a custom field manager:
kubectl diff -f deployment.yaml \
    --server-side \
    --field-manager=deployment-manager

# Practical scenario:
# Your team uses server-side apply to manage Deployments.
# You want the preview to use server-side apply behavior too.
#
# IMPORTANT:
# Server-side apply can report conflicts when another manager owns
# fields that your configuration wants to change.
#
# --force-conflicts can be used when you intentionally want to force
# those ownership changes.


###############################################################################
# 17. --show-managed-fields
###############################################################################

# Option:
# --show-managed-fields
#
# Includes managedFields information in the diff.
#
# managedFields is Kubernetes metadata that records field-management
# information, including which manager owns fields.
#
# Example:
kubectl diff -f deployment.yaml --show-managed-fields

# Practical scenario:
# You are investigating why a field is owned or managed by a particular
# controller or deployment tool.
#
# This option can help expose field ownership details.
#
# Without this option, managed fields are normally omitted from displayed
# object output.


###############################################################################
# 18. --show-secrets
###############################################################################

# Option:
# --show-secrets
#
# By default, Secret values are masked in diff output.
#
# When enabled, Secret values are not masked.
#
# Example:
kubectl diff -f secret.yaml --show-secrets

# Practical scenario:
# You changed a Kubernetes Secret and need to inspect the actual proposed
# value difference.
#
# SECURITY WARNING:
# Secret data may contain:
# - Passwords
# - API tokens
# - Database credentials
# - TLS private keys
#
# Showing Secret values can expose sensitive information in:
# - Terminal output
# - CI/CD logs
# - Shared screenshots
# - Shell recordings
#
# Avoid this option unless you genuinely need to inspect Secret contents.
# Never publish or share the resulting output carelessly.


###############################################################################
# 19. COMMON REAL-WORLD WORKFLOWS
###############################################################################

# WORKFLOW 1:
# Preview a Deployment image update before applying it.
#
# Step 1: Edit deployment.yaml.
# Step 2: Compare the proposed configuration.
kubectl diff -f deployment.yaml
#
# Step 3: If the changes look correct, apply them.
kubectl apply -f deployment.yaml


# WORKFLOW 2:
# Preview changes for an entire application.
kubectl diff -f ./application/ -R
#
# If the differences are correct:
kubectl apply -f ./application/ -R


# WORKFLOW 3:
# Preview a Kustomize environment.
kubectl diff -k ./overlays/production/
#
# If the differences are correct:
kubectl apply -k ./overlays/production/


# WORKFLOW 4:
# Preview server-side apply behavior.
kubectl diff -f deployment.yaml --server-side
#
# If the preview is correct:
kubectl apply -f deployment.yaml --server-side


# WORKFLOW 5:
# Preview resources that may be removed through pruning.
kubectl diff -f ./manifests/ --prune
#
# Review the output carefully before running a corresponding apply
# operation with pruning enabled.


###############################################################################
# 20. IMPORTANT DIFFERENCES: diff vs apply vs get
###############################################################################

# kubectl diff:
# Shows what would change.
# Does not apply the changes.
#
# kubectl apply:
# Creates or updates resources using the provided configuration.
#
# kubectl get:
# Displays the current state of resources in the cluster.
#
# Example:
kubectl get deployment my-app

# Preview changes:
kubectl diff -f deployment.yaml

# Actually apply changes:
kubectl apply -f deployment.yaml


###############################################################################
# 21. QUICK REFERENCE
###############################################################################

# Compare a manifest:
kubectl diff -f deployment.yaml

# Compare a directory:
kubectl diff -f ./manifests/

# Compare nested directories:
kubectl diff -f ./manifests/ -R

# Read from standard input:
cat deployment.yaml | kubectl diff -f -

# Compare a Kustomize directory:
kubectl diff -k ./application/

# Process objects in parallel:
kubectl diff -f ./manifests/ --concurrency=5

# Use server-side apply behavior:
kubectl diff -f deployment.yaml --server-side

# Set a field manager:
kubectl diff -f deployment.yaml --field-manager=my-manager

# Force server-side apply conflicts:
kubectl diff -f deployment.yaml --server-side --force-conflicts

# Include resources that would be pruned:
kubectl diff -f ./manifests/ --prune

# Filter using labels:
kubectl diff -f ./manifests/ -l app=backend

# Show managed fields:
kubectl diff -f deployment.yaml --show-managed-fields

# Show unmasked Secret values (sensitive):
kubectl diff -f secret.yaml --show-secrets

# Display help:
kubectl diff --help


###############################################################################
# FINAL REMINDER
###############################################################################

# kubectl diff is a preview tool.
#
# It helps answer:
# "What will change if I apply this Kubernetes configuration?"
#
# Recommended workflow:
#
#   1. Edit your YAML files.
#   2. Run kubectl diff.
#   3. Review additions, removals and modifications.
#   4. Fix anything unexpected.
#   5. Run kubectl apply when you are ready.
#
# Remember:
# Exit code 0 = No differences.
# Exit code 1 = Differences found.
# Exit code >1 = Error.
#
# Always review diffs carefully, especially when they involve:
# - Secrets
# - PersistentVolumes
# - PersistentVolumeClaims
# - Services
# - NetworkPolicies
# - RBAC permissions
# - Production Deployments
###############################################################################
#!/bin/bash

###############################################################################
# KUBECTL SCALE
#
# PURPOSE:
# Change the desired number of Pods managed by a workload.
#
# Supported resources:
#   - Deployment
#   - ReplicaSet
#   - ReplicationController
#   - StatefulSet
#
# IMPORTANT:
# kubectl scale changes the desired replica count.
# Kubernetes controllers then create or remove Pods to reach that count.
#
# Scaling is not the same as restarting Pods.
###############################################################################


###############################################################################
# 1. BASIC SYNTAX
###############################################################################

# General syntax:
#
# kubectl scale [OPTIONS] --replicas=COUNT TYPE/NAME
#
# Or use a YAML manifest:
#
# kubectl scale [OPTIONS] --replicas=COUNT -f FILENAME
#
# TYPE examples:
#   deployment
#   rs             = ReplicaSet
#   rc             = ReplicationController
#   statefulset
#
# NAME is the name of the resource.


###############################################################################
# 2. BASIC SCALING EXAMPLES
###############################################################################

# Scale Deployment named nginx to 3 replicas.
kubectl scale --replicas=3 deployment/nginx

# Scale ReplicaSet named foo to 3 replicas.
kubectl scale --replicas=3 rs/foo

# Scale ReplicationController named frontend to 5 replicas.
kubectl scale --replicas=5 rc/frontend

# Scale StatefulSet named web to 3 replicas.
kubectl scale --replicas=3 statefulset/web

# Scale using a YAML manifest.
kubectl scale --replicas=3 -f foo.yaml

# Scale multiple resources in one command.
kubectl scale --replicas=5 rc/example1 rc/example2 rc/example3


###############################################################################
# 3. UNDERSTANDING HOW SCALING WORKS
###############################################################################

# Example:
#
# A Deployment currently has 2 replicas.
# You run:
#
#   kubectl scale --replicas=5 deployment/nginx
#
# Kubernetes updates the desired replica count to 5.
# The Deployment controller works toward running 5 Pods.
#
# If you scale down:
#
#   kubectl scale --replicas=1 deployment/nginx
#
# Kubernetes reduces the workload to 1 Pod.
#
# NOTE:
# Scaling does not guarantee that all Pods become Ready immediately.
# Check the rollout and Pod status after scaling.


###############################################################################
# 4. CHECK CURRENT REPLICA COUNT
###############################################################################

# Display Deployments and their replica counts.
kubectl get deployments

# Display ReplicaSets.
kubectl get replicasets

# Display StatefulSets.
kubectl get statefulsets

# Display Pods.
kubectl get pods

# Get detailed information about a Deployment.
kubectl describe deployment nginx


###############################################################################
# 5. --replicas
###############################################################################

# Sets the new desired number of replicas.
#
# This option is REQUIRED.
#
# Example: Set nginx Deployment to 4 replicas.
kubectl scale --replicas=4 deployment/nginx

# Scale down to 1 replica.
kubectl scale --replicas=1 deployment/nginx

# Scale to 0 replicas.
# This removes all Pods managed by the workload.
# The workload resource itself remains in the cluster.
kubectl scale --replicas=0 deployment/nginx

# Scale back up.
kubectl scale --replicas=3 deployment/nginx

# IMPORTANT:
# COUNT is the desired number of replicas, not the number to add.
#
# If current replicas = 2 and you specify --replicas=5,
# Kubernetes aims for 5 total replicas, not 7.


###############################################################################
# 6. --current-replicas
###############################################################################

# Sets a precondition for scaling.
#
# Kubernetes checks that the current replica count matches the value
# before attempting the scale operation.
#
# Default: -1
# -1 means no current-replica precondition.
#
# Example:
# Scale nginx from 2 replicas to 3, but only if it currently has 2.
kubectl scale \
  --current-replicas=2 \
  --replicas=3 \
  deployment/nginx

# If the current count is not 2, the precondition fails.
# This helps prevent accidentally scaling based on outdated information.
#
# Practical scenario:
# You checked a workload earlier and saw 2 replicas.
# Another administrator might have changed it since then.
# This precondition helps ensure your scale operation is based on
# the expected current count.


###############################################################################
# 7. --resource-version
###############################################################################

# Sets a precondition based on the Kubernetes resource version.
#
# Kubernetes changes resourceVersion when an object is updated.
# This option requires the resource's current version to match the
# supplied version before scaling.
#
# Example: First inspect the resource.
kubectl get deployment nginx -o yaml

# Find the metadata.resourceVersion field in the output.
#
# Example only: suppose the resourceVersion is "12345".
kubectl scale \
  --resource-version=12345 \
  --replicas=4 \
  deployment/nginx

# If the resource has changed and its resourceVersion no longer matches,
# the precondition prevents the scale operation.
#
# Use this when you need protection against updating a resource that
# has changed since you last inspected it.
#
# NOTE:
# resourceVersion is assigned by Kubernetes.
# Do not treat it as a replica count or a version number you choose yourself.


###############################################################################
# 8. --dry-run
###############################################################################

# Default: none
#
# Controls whether the scale operation is actually sent to the server.
#
# Available values:
#   none    = Perform the real operation.
#   client  = Print the object that would be sent, without sending it.
#   server  = Submit the request for server-side processing without
#             persisting the resource.


# A. Client-side dry run.
# Shows the object that would be sent without changing the cluster.
kubectl scale deployment/nginx \
  --replicas=5 \
  --dry-run=client \
  -o yaml

# B. Server-side dry run.
# The API server processes the request but does not persist the change.
kubectl scale deployment/nginx \
  --replicas=5 \
  --dry-run=server \
  -o yaml

# C. Real scaling operation.
kubectl scale deployment/nginx --replicas=5

# IMPORTANT:
# Dry-run does not permanently change the replica count.
# Use dry-run to preview or validate an operation before performing it.


###############################################################################
# 9. -f, --filename
###############################################################################

# Specifies a file, directory, or URL identifying the resource.
#
# Example YAML file: deployment.yaml
#
# Scale the resource identified by deployment.yaml to 4 replicas.
kubectl scale --replicas=4 -f deployment.yaml

# You can also provide a directory containing resource manifests.
kubectl scale --replicas=4 -f ./manifests/

# A URL can also identify a manifest.
# Replace this example URL with a real manifest URL.
kubectl scale --replicas=4 -f https://example.com/deployment.yaml

# IMPORTANT:
# The manifest identifies the resource.
# --replicas specifies the new desired count.


###############################################################################
# 10. -k, --kustomize
###############################################################################

# Processes a Kustomize directory.
#
# Useful when Kubernetes resources are organized using Kustomize.
#
# Example directory:
#
#   app/
#     kustomization.yaml
#     deployment.yaml
#     service.yaml
#
# Scale resources identified through the Kustomize directory.
kubectl scale --replicas=4 -k ./app/

# IMPORTANT:
# --kustomize cannot be used together with:
#   -f / --filename
#   -R / --recursive


###############################################################################
# 11. -R, --recursive
###############################################################################

# Processes directories specified with -f recursively.
#
# Useful when manifests are stored in nested directories.
#
# Example directory:
#
#   manifests/
#     frontend/
#       deployment.yaml
#     backend/
#       deployment.yaml
#
# Recursively process manifests under the directory.
kubectl scale --replicas=3 -f ./manifests/ -R

# IMPORTANT:
# This option is for use with --filename.
# It cannot be combined with --kustomize.


###############################################################################
# 12. --all
###############################################################################

# Selects all resources in the namespace of the specified resource types.
#
# Example:
# Scale all Deployments in the current namespace to 3 replicas.
kubectl scale deployment --all --replicas=3

# Scale all ReplicaSets in the current namespace to 2 replicas.
kubectl scale rs --all --replicas=2

# CAUTION:
# --all can affect many workloads.
# Check the resources first before using it.
kubectl get deployments

# IMPORTANT:
# --all selects resources of the specified type.
# It does not mean all resource types in the cluster.


###############################################################################
# 13. -l, --selector
###############################################################################

# Selects resources using labels.
#
# Supported operators:
#   =       Equal to
#   ==      Equal to
#   !=      Not equal to
#   in      Value is in a set
#   notin   Value is not in a set
#
# Multiple label conditions are combined with AND logic.


# Example: Scale Deployments labeled app=nginx.
kubectl scale deployment \
  --selector=app=nginx \
  --replicas=4

# Example: Scale Deployments with app=frontend and env=production.
kubectl scale deployment \
  --selector=app=frontend,env=production \
  --replicas=5

# Example: Select resources where environment is production or staging.
kubectl scale deployment \
  --selector='env in (production,staging)' \
  --replicas=3

# Example: Select resources where environment is not development.
kubectl scale deployment \
  --selector='env!=development' \
  --replicas=2

# Check labels before scaling.
kubectl get deployments --show-labels

# CAUTION:
# A selector can match multiple resources.
# Check which resources match before changing their replica counts.


###############################################################################
# 14. -o, --output
###############################################################################

# Controls the output format.
#
# Supported formats:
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


# JSON output.
kubectl scale deployment/nginx --replicas=4 -o json

# YAML output.
kubectl scale deployment/nginx --replicas=4 -o yaml

# Resource name output.
kubectl scale deployment/nginx --replicas=4 -o name

# JSONPath output.
kubectl scale deployment/nginx --replicas=4 \
  -o jsonpath='{.spec.replicas}'

# IMPORTANT:
# Output formats control how the resulting object is displayed.
# They do not change the scaling target or replica count.


###############################################################################
# 15. --allow-missing-template-keys
###############################################################################

# Default: true
#
# Controls how template output handles missing fields or map keys.
#
# If true:
#   Missing fields or keys in a template are ignored.
#
# If false:
#   Missing fields or keys can produce template errors.
#
# This option applies only to Go-template and JSONPath output formats.


# Example: Go template output.
kubectl scale deployment/nginx \
  --replicas=4 \
  -o go-template \
  --template='{{.metadata.name}}'

# Example: Do not ignore missing template keys.
kubectl scale deployment/nginx \
  --replicas=4 \
  -o go-template \
  --template='{{.metadata.name}}' \
  --allow-missing-template-keys=false


###############################################################################
# 16. --template
###############################################################################

# Specifies a template string or a path to a template file.
#
# Used with Go-template output formats.
#
# Example: Display the resource name.
kubectl scale deployment/nginx \
  --replicas=4 \
  -o go-template \
  --template='{{.metadata.name}}'

# Example: Display the desired replica count.
kubectl scale deployment/nginx \
  --replicas=4 \
  -o go-template \
  --template='{{.spec.replicas}}'

# Example: Display the name and desired replicas.
kubectl scale deployment/nginx \
  --replicas=4 \
  -o go-template \
  --template='Name: {{.metadata.name}}, Replicas: {{.spec.replicas}}{{"\n"}}'

# A template file can also be supplied with supported template-file output.
#
# Example:
# kubectl scale deployment/nginx --replicas=4 \
#   -o go-template-file \
#   --template=template.txt


###############################################################################
# 17. --show-managed-fields
###############################################################################

# Includes managedFields in JSON or YAML output.
#
# managedFields records field-management information, including which
# manager owns or manages particular fields.
#
# Example:
kubectl scale deployment/nginx \
  --replicas=4 \
  -o yaml \
  --show-managed-fields

# Useful when investigating which tool or manager is managing fields.
# Usually not needed for everyday scaling.


###############################################################################
# 18. --timeout
###############################################################################

# Specifies how long to wait before giving up on the scale operation.
#
# Default behavior is controlled by the command.
#
# Duration examples:
#   1s   = 1 second
#   30s  = 30 seconds
#   2m   = 2 minutes
#   3h   = 3 hours
#
# Zero means do not wait.
#
# Example: Allow up to 60 seconds for the scale operation.
kubectl scale deployment/nginx \
  --replicas=5 \
  --timeout=60s

# Example: Use a 2-minute timeout.
kubectl scale deployment/nginx \
  --replicas=5 \
  --timeout=2m

# IMPORTANT:
# A successful scale request does not necessarily mean all Pods are Ready.
# The timeout controls waiting for the scale operation; it is not a
# guarantee that the application has become healthy.


###############################################################################
# 19. -h, --help
###############################################################################

# Displays help for kubectl scale.
kubectl scale --help

# Shows command syntax, options, and examples.


###############################################################################
# 20. PRACTICAL KUBERNETES SCENARIOS
###############################################################################

# SCENARIO 1:
# Your application normally runs 2 replicas.
# Traffic increases, so you scale to 5.
kubectl scale deployment/frontend --replicas=5

# Check the result.
kubectl get deployment frontend
kubectl get pods


# SCENARIO 2:
# Traffic decreases.
# Reduce the application from 5 replicas to 2.
kubectl scale deployment/frontend --replicas=2

# Check the result.
kubectl get deployment frontend


# SCENARIO 3:
# Scale only production Deployments labeled app=backend.
kubectl scale deployment \
  --selector='app=backend,env=production' \
  --replicas=4

# Check labels and replica counts.
kubectl get deployments --show-labels


# SCENARIO 4:
# You expect a Deployment to have 3 replicas.
# Scale to 6 only if the current replica count is still 3.
kubectl scale deployment/backend \
  --current-replicas=3 \
  --replicas=6


# SCENARIO 5:
# Preview a scale operation before changing the cluster.
kubectl scale deployment/payment-api \
  --replicas=5 \
  --dry-run=client \
  -o yaml

# If the preview looks correct, perform the real operation.
kubectl scale deployment/payment-api --replicas=5


###############################################################################
# 21. VERIFY THE SCALE OPERATION
###############################################################################

# Check the Deployment's desired, current, and ready replicas.
kubectl get deployment nginx

# Example columns:
#   READY   UP-TO-DATE   AVAILABLE
#
# These help show whether the workload is reaching the desired state.

# See the Pods belonging to the application.
kubectl get pods -l app=nginx

# Get detailed Deployment information.
kubectl describe deployment nginx

# Watch Pods as Kubernetes creates or removes them.
kubectl get pods -w

# Check rollout status.
kubectl rollout status deployment/nginx


###############################################################################
# 22. IMPORTANT DIFFERENCE: SCALE VS AUTOSCALE
###############################################################################

# kubectl scale:
# You manually set the desired replica count.
#
# Example:
kubectl scale deployment/nginx --replicas=5

# kubectl autoscale:
# Creates a HorizontalPodAutoscaler (HPA) that adjusts replica count
# automatically based on configured metrics and limits.
#
# Example:
kubectl autoscale deployment/nginx \
  --min=2 \
  --max=10 \
  --cpu-percent=70

# IMPORTANT:
# If an HPA manages a workload, manually scaling it can conflict with
# the HPA's automatic decisions.
# The HPA may later change the replica count again.


###############################################################################
# 23. IMPORTANT THINGS TO REMEMBER
###############################################################################

# 1. --replicas is required.
#
# 2. --replicas=5 means 5 total desired replicas, not 5 additional Pods.
#
# 3. kubectl scale changes the desired replica count.
#    Controllers create or remove Pods to reach that count.
#
# 4. --current-replicas and --resource-version are preconditions.
#    They help prevent scaling based on outdated resource information.
#
# 5. --dry-run=client previews without sending the request.
#
# 6. --dry-run=server asks the API server to process the request
#    without saving the change.
#
# 7. --all and --selector can affect multiple resources.
#    Inspect matching resources before scaling.
#
# 8. Scaling to zero removes the workload's Pods but does not delete
#    the Deployment, ReplicaSet, or StatefulSet itself.
#
# 9. Scaling does not guarantee application readiness.
#    Check Deployment status, Pods, events, and rollout status.
#
# 10. If an HPA manages the workload, it may change the replica count
#     after a manual scale operation.


###############################################################################
# END OF KUBECTL SCALE GUIDE
###############################################################################
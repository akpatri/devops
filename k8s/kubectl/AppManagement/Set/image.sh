#!/bin/bash

# ============================================================
# KUBECTL SET IMAGE
# ============================================================
#
# PURPOSE:
#   kubectl set image updates the container image in a Kubernetes
#   Pod or Pod template.
#
#   It is commonly used to:
#     - Deploy a newer version of an application.
#     - Roll back to an earlier image version.
#     - Update images in Deployments, StatefulSets, DaemonSets, etc.
#     - Update multiple containers in one command.
#
# SUPPORTED RESOURCES:
#   pod (po)
#   replicationcontroller (rc)
#   deployment (deploy)
#   daemonset (ds)
#   statefulset (sts)
#   cronjob (cj)
#   replicaset (rs)
#
# IMPORTANT:
#   Updating a controller's Pod template usually triggers a rollout.
#   Kubernetes creates or replaces Pods using the new image.
#
#   Updating an individual Pod does not update a Deployment or other
#   controller that originally created it.
#
# ============================================================
# 1. BASIC SYNTAX
# ============================================================
#
# kubectl set image (-f FILENAME | TYPE NAME) \
#   CONTAINER_NAME_1=CONTAINER_IMAGE_1 \
#   CONTAINER_NAME_2=CONTAINER_IMAGE_2
#
# TYPE:
#   Kubernetes resource type, such as deployment, daemonset or pod.
#
# NAME:
#   Name of the resource to update.
#
# CONTAINER_NAME:
#   The name of the container inside the Pod template.
#   This is NOT necessarily the Pod name or Deployment name.
#
# CONTAINER_IMAGE:
#   The new container image, including its tag or digest.
#
# Example:
#   kubectl set image deployment/nginx nginx=nginx:1.27
#
#   deployment/nginx:
#     Selects the Deployment named nginx.
#
#   nginx=nginx:1.27:
#     Updates the container named nginx to use image nginx:1.27.
#
# ============================================================
# 2. UNDERSTAND CONTAINER NAME VS IMAGE NAME
# ============================================================
#
# A Deployment might contain this Pod template:
#
# spec:
#   template:
#     spec:
#       containers:
#       - name: web
#         image: nginx:1.25
#       - name: sidecar
#         image: busybox:1.36
#
# Here:
#
#   Container name: web
#   Current image:   nginx:1.25
#
#   Container name: sidecar
#   Current image:   busybox:1.36
#
# To update the web container:
#
#   kubectl set image deployment/myapp web=nginx:1.27
#
# To update the sidecar:
#
#   kubectl set image deployment/myapp sidecar=busybox:1.37
#
# Remember:
#   web=nginx:1.27
#   |   |
#   |   +-- New image
#   +------ Existing container name
#
# ============================================================
# 3. UPDATE ONE CONTAINER IMAGE
# ============================================================
#
# Update the nginx container in a Deployment:
#
#   kubectl set image deployment/nginx nginx=nginx:1.27
#
# Update a Deployment named frontend:
#
#   kubectl set image deployment/frontend web=mycompany/frontend:v2
#
# Update a DaemonSet:
#
#   kubectl set image daemonset/log-agent fluentd=fluentd:v1.16
#
# Update a StatefulSet:
#
#   kubectl set image statefulset/database mysql=mysql:8.4
#
# Update a CronJob:
#
#   kubectl set image cronjob/backup backup=backup-tool:v3
#
# Practical scenario:
#   Your application is running nginx:1.25.
#   You have tested nginx:1.27 and want to deploy it.
#
#   kubectl set image deployment/frontend nginx=nginx:1.27
#
#   Kubernetes updates the Deployment's Pod template.
#   A Deployment rollout normally begins automatically.
#
# ============================================================
# 4. UPDATE MULTIPLE CONTAINERS IN ONE COMMAND
# ============================================================
#
# Syntax:
#
#   kubectl set image deployment/NAME \
#     CONTAINER_1=IMAGE_1 \
#     CONTAINER_2=IMAGE_2
#
# Example:
#
#   kubectl set image deployment/nginx \
#     nginx=nginx:1.27 \
#     busybox=busybox:1.37
#
# Explanation:
#   nginx=nginx:1.27:
#     Updates the container named nginx.
#
#   busybox=busybox:1.37:
#     Updates the container named busybox.
#
# Practical scenario:
#   An application Pod has:
#     - An nginx web container.
#     - A busybox helper container.
#
#   Both images need to be upgraded.
#   You can update both using one kubectl command.
#
# ============================================================
# 5. UPDATE ALL CONTAINERS IN A RESOURCE USING *
# ============================================================
#
# Example:
#
#   kubectl set image daemonset/abc *=nginx:1.27
#
# Explanation:
#   daemonset/abc:
#     Selects the DaemonSet named abc.
#
#   *=nginx:1.27:
#     Updates the image of every container in the selected
#     Pod template to nginx:1.27.
#
# IMPORTANT:
#   This gives every targeted container the same image.
#   It does not preserve different images for different containers.
#
# Practical scenario:
#   A DaemonSet has multiple containers and you intentionally want
#   all of them to use the same image.
#
#   Be careful: this may be inappropriate when containers perform
#   different jobs.
#
# ============================================================
# 6. UPDATE IMAGES IN MULTIPLE RESOURCE TYPES
# ============================================================
#
# Example:
#
#   kubectl set image deployments,rc nginx=nginx:1.27 --all
#
# Explanation:
#
#   deployments,rc:
#     Selects Deployment and ReplicationController resource types.
#
#   nginx=nginx:1.27:
#     Updates the container named nginx.
#
#   --all:
#     Selects all matching resources of the specified types
#     in the current namespace.
#
# Practical scenario:
#   Several Deployments and ReplicationControllers in the current
#   namespace use a container named nginx.
#   You want to update all of them to nginx:1.27.
#
# IMPORTANT:
#   --all can affect many workloads.
#   Check the selected resources before using it in production.
#
# ============================================================
# 7. UPDATE IMAGE USING A YAML FILE
# ============================================================
#
# Example:
#
#   kubectl set image -f deployment.yaml nginx=nginx:1.27
#
# Explanation:
#
#   -f deployment.yaml:
#     Identifies the Kubernetes resource using a manifest file.
#
#   nginx=nginx:1.27:
#     Updates the specified container image.
#
# You can also provide a directory or URL where supported:
#
#   kubectl set image -f ./manifests/ nginx=nginx:1.27
#
# With recursive processing:
#
#   kubectl set image -f ./manifests/ \
#     --recursive nginx=nginx:1.27
#
# IMPORTANT:
#   The file identifies the resource to retrieve from the server.
#   The command updates the selected resource; it is not simply
#   a general-purpose replacement of every image in every YAML file.
#
# ============================================================
# 8. LOCAL MODE: DO NOT CONTACT THE API SERVER
# ============================================================
#
# Example:
#
#   kubectl set image -f deployment.yaml \
#     nginx=nginx:1.27 --local -o yaml
#
# Explanation:
#
#   --local:
#     Processes the resource locally.
#     It does NOT contact the Kubernetes API server.
#
#   -o yaml:
#     Prints the resulting object in YAML format.
#
# Practical scenario:
#   You have a Deployment YAML file on your laptop.
#   You want to see how its image field would look after an update,
#   without changing anything in the cluster.
#
# IMPORTANT:
#   Local mode works with the local resource representation.
#   It does not fetch the latest live resource from Kubernetes.
#
# ============================================================
# 9. DRY RUN
# ============================================================
#
# --dry-run controls whether the change is actually persisted.
#
# Available values:
#
#   none
#   client
#   server
#
# Default:
#   none
#
# A) NORMAL UPDATE
#
#   kubectl set image deployment/nginx nginx=nginx:1.27
#
#   Default behavior:
#     Sends the update to the API server and persists it.
#
# B) CLIENT DRY RUN
#
#   kubectl set image deployment/nginx nginx=nginx:1.27 \
#     --dry-run=client -o yaml
#
#   Meaning:
#     Processes the change locally and prints the resulting object.
#     Does not persist the update to the cluster.
#
# C) SERVER DRY RUN
#
#   kubectl set image deployment/nginx nginx=nginx:1.27 \
#     --dry-run=server -o yaml
#
#   Meaning:
#     Sends a dry-run request to the API server.
#     The server can validate and process the request, but does not
#     persist the resource change.
#
# Practical scenario:
#   Before changing a production Deployment, preview the result:
#
#   kubectl set image deployment/frontend \
#     web=mycompany/frontend:v2 \
#     --dry-run=client -o yaml
#
# IMPORTANT:
#   A dry run does not deploy the new image.
#
# ============================================================
# 10. CHECK THE RESULT AFTER UPDATING
# ============================================================
#
# Check the Deployment's configured image:
#
#   kubectl get deployment nginx \
#     -o jsonpath='{.spec.template.spec.containers[*].image}'
#
# Check the rollout:
#
#   kubectl rollout status deployment/nginx
#
# View rollout history:
#
#   kubectl rollout history deployment/nginx
#
# View Pods:
#
#   kubectl get pods
#
# View detailed Deployment information:
#
#   kubectl describe deployment nginx
#
# Practical workflow:
#
#   kubectl set image deployment/frontend \
#     web=mycompany/frontend:v2
#
#   kubectl rollout status deployment/frontend
#
#   kubectl get pods
#
#   kubectl describe deployment frontend
#
# ============================================================
# 11. IMAGE TAGS AND DIGESTS
# ============================================================
#
# An image can be specified using a tag:
#
#   kubectl set image deployment/frontend \
#     web=mycompany/frontend:v2
#
# Or an immutable image digest:
#
#   kubectl set image deployment/frontend \
#     web=mycompany/frontend@sha256:0123456789abcdef...
#
# Tag:
#   A readable label such as v2 or latest.
#   A tag can be moved to point to a different image.
#
# Digest:
#   Identifies a specific image content.
#   Useful when you want a precise, reproducible deployment.
#
# IMPORTANT:
#   Kubernetes may need to pull the image from a registry.
#   The image must be accessible to the cluster's nodes.
#
# ============================================================
# 12. OPTIONS AND FLAGS
# ============================================================
#
# ------------------------------------------------------------
# --all
# ------------------------------------------------------------
#
# Description:
#   Selects all resources of the specified resource types
#   in the current namespace.
#
# Example:
#
#   kubectl set image deployments nginx=nginx:1.27 --all
#
#   Updates the nginx container image in all Deployments
#   in the current namespace.
#
# Multiple resource types:
#
#   kubectl set image deployments,rc \
#     nginx=nginx:1.27 --all
#
# Use carefully because multiple workloads may be changed.
#
# ------------------------------------------------------------
# --allow-missing-template-keys
# ------------------------------------------------------------
#
# Default: true
#
# Description:
#   Controls whether missing fields or map keys in a template
#   should cause an error.
#
# This applies only to Go template and JSONPath output formats.
#
# Example:
#
#   kubectl set image deployment/nginx nginx=nginx:1.27 \
#     -o go-template \
#     --allow-missing-template-keys=true
#
# true:
#   Ignore missing template keys.
#
# false:
#   Report an error when a referenced key is missing.
#
# This does not control whether a container name exists.
#
# ------------------------------------------------------------
# --dry-run
# ------------------------------------------------------------
#
# Default: none
#
# Accepted values:
#   none
#   client
#   server
#
# Description:
#   Controls whether the requested change is persisted.
#
# none:
#   Normal operation; persist the update.
#
# client:
#   Process locally and print the resulting object.
#
# server:
#   Ask the API server to process the request without persisting it.
#
# Example:
#
#   kubectl set image deployment/nginx nginx=nginx:1.27 \
#     --dry-run=client -o yaml
#
# ------------------------------------------------------------
# --field-manager
# ------------------------------------------------------------
#
# Default: kubectl-set
#
# Description:
#   Sets the name of the manager recorded by Kubernetes
#   for tracking ownership of fields.
#
# Example:
#
#   kubectl set image deployment/nginx nginx=nginx:1.27 \
#     --field-manager=image-updater
#
# Why it matters:
#   Kubernetes uses managed field ownership information to track
#   which managers manage which fields.
#
# Useful when multiple tools or automation systems modify resources.
#
# ------------------------------------------------------------
# -f, --filename
# ------------------------------------------------------------
#
# Description:
#   Identifies the resource using a YAML or JSON file,
#   directory, or URL.
#
# Example:
#
#   kubectl set image -f deployment.yaml nginx=nginx:1.27
#
# Directory example:
#
#   kubectl set image -f ./manifests/ nginx=nginx:1.27
#
# The file identifies the resource to update.
#
# ------------------------------------------------------------
# -h, --help
# ------------------------------------------------------------
#
# Description:
#   Displays help information for the set image command.
#
# Example:
#
#   kubectl set image --help
#
# Useful when you need to check command syntax and supported flags.
#
# ------------------------------------------------------------
# -k, --kustomize
# ------------------------------------------------------------
#
# Description:
#   Processes a directory containing a Kustomization file.
#
# Example:
#
#   kubectl set image -k ./overlays/production \
#     nginx=nginx:1.27
#
# IMPORTANT:
#   This flag cannot be used together with -f or -R.
#
# Use it when your Kubernetes manifests are organized using Kustomize.
#
# ------------------------------------------------------------
# --local
# ------------------------------------------------------------
#
# Description:
#   Runs the operation locally without contacting the API server.
#
# Example:
#
#   kubectl set image -f deployment.yaml \
#     nginx=nginx:1.27 --local -o yaml
#
# Useful for modifying or previewing a local resource definition.
#
# Difference:
#
#   --local:
#     Does not contact the API server.
#
#   --dry-run=server:
#     Contacts the API server but does not persist the change.
#
# ------------------------------------------------------------
# -o, --output
# ------------------------------------------------------------
#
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
# Examples:
#
# YAML output:
#
#   kubectl set image deployment/nginx nginx=nginx:1.27 \
#     --dry-run=client -o yaml
#
# JSON output:
#
#   kubectl set image deployment/nginx nginx=nginx:1.27 \
#     --dry-run=client -o json
#
# Name output:
#
#   kubectl set image deployment/nginx nginx=nginx:1.27 \
#     --dry-run=client -o name
#
# Go template:
#
#   kubectl set image deployment/nginx nginx=nginx:1.27 \
#     --dry-run=client \
#     -o go-template='{{.metadata.name}}'
#
# JSONPath:
#
#   kubectl set image deployment/nginx nginx=nginx:1.27 \
#     --dry-run=client \
#     -o jsonpath='{.spec.template.spec.containers[*].image}'
#
# ------------------------------------------------------------
# -R, --recursive
# ------------------------------------------------------------
#
# Description:
#   Processes files in the directory specified by -f recursively.
#
# Example:
#
#   kubectl set image -f ./kubernetes-manifests/ \
#     --recursive nginx=nginx:1.27
#
# Directory example:
#
#   kubernetes-manifests/
#     frontend/
#       deployment.yaml
#     backend/
#       deployment.yaml
#
# Recursive processing helps when manifests are organized
# in nested directories.
#
# This flag is used with -f.
#
# ------------------------------------------------------------
# -l, --selector
# ------------------------------------------------------------
#
# Description:
#   Selects resources based on their labels.
#
# Supported operators:
#
#   =
#   ==
#   !=
#   in
#   notin
#
# Example:
#
#   kubectl set image deployment \
#     -l app=frontend nginx=nginx:1.27
#
# Updates matching Deployments with the label app=frontend.
#
# Multiple label conditions:
#
#   kubectl set image deployment \
#     -l app=frontend,environment=production \
#     nginx=nginx:1.27
#
# All conditions must match.
#
# Set membership:
#
#   kubectl set image deployment \
#     -l 'environment in (staging,production)' \
#     nginx=nginx:1.27
#
# Not equal:
#
#   kubectl set image deployment \
#     -l 'environment!=development' \
#     nginx=nginx:1.27
#
# IMPORTANT:
#   A label selector chooses Kubernetes resources.
#   It does not choose containers inside a Pod.
#
# ------------------------------------------------------------
# --show-managed-fields
# ------------------------------------------------------------
#
# Description:
#   Includes managedFields information when printing objects
#   in JSON or YAML format.
#
# Example:
#
#   kubectl set image deployment/nginx nginx=nginx:1.27 \
#     --dry-run=client -o yaml --show-managed-fields
#
# managedFields:
#   Kubernetes metadata describing which field managers own
#   or manage particular fields.
#
# Usually not needed for everyday image updates.
#
# ------------------------------------------------------------
# --template
# ------------------------------------------------------------
#
# Description:
#   Specifies a Go template string or a template file.
#
# Used with:
#   -o go-template
#   -o go-template-file
#
# Example:
#
#   kubectl set image deployment/nginx nginx=nginx:1.27 \
#     --dry-run=client \
#     -o go-template \
#     --template='{{.metadata.name}}'
#
# This prints the resource name using a Go template.
#
# You can also use a template file:
#
#   kubectl set image deployment/nginx nginx=nginx:1.27 \
#     --dry-run=client \
#     -o go-template-file \
#     --template=template.txt
#
# ============================================================
# 13. LABEL SELECTOR EXAMPLES
# ============================================================
#
# Update Deployments labeled app=frontend:
#
#   kubectl set image deployment \
#     -l app=frontend nginx=nginx:1.27
#
# Update Deployments in production:
#
#   kubectl set image deployment \
#     -l environment=production nginx=nginx:1.27
#
# Update Deployments with two matching labels:
#
#   kubectl set image deployment \
#     -l 'app=frontend,environment=production' \
#     nginx=nginx:1.27
#
# ============================================================
# 14. PRACTICAL SCENARIO: APPLICATION VERSION UPGRADE
# ============================================================
#
# Situation:
#   Your frontend Deployment currently uses:
#
#     nginx:1.25
#
#   You want to upgrade it to:
#
#     nginx:1.27
#
# Step 1: Check the Deployment:
#
#   kubectl get deployment frontend
#
# Step 2: Check the current image:
#
#   kubectl get deployment frontend \
#     -o jsonpath='{.spec.template.spec.containers[*].image}'
#
# Step 3: Update the image:
#
#   kubectl set image deployment/frontend \
#     nginx=nginx:1.27
#
# Step 4: Wait for rollout:
#
#   kubectl rollout status deployment/frontend
#
# Step 5: Check the new Pods:
#
#   kubectl get pods
#
# Step 6: Verify the image:
#
#   kubectl describe deployment frontend
#
# ============================================================
# 15. PRACTICAL SCENARIO: ROLLBACK AFTER A BAD IMAGE UPDATE
# ============================================================
#
# Situation:
#   You updated an application to a new image.
#   The new version has a bug.
#
# First, inspect rollout history:
#
#   kubectl rollout history deployment/frontend
#
# Roll back to the previous revision:
#
#   kubectl rollout undo deployment/frontend
#
# Check the rollback:
#
#   kubectl rollout status deployment/frontend
#
# IMPORTANT:
#   kubectl set image changes the Pod template.
#   Deployment rollout history can help you undo a bad update.
#
# ============================================================
# 16. IMPORTANT DIFFERENCE: SET IMAGE VS SET ENV
# ============================================================
#
# kubectl set image:
#   Changes the container image.
#
# Example:
#
#   kubectl set image deployment/frontend \
#     nginx=nginx:1.27
#
# kubectl set env:
#   Changes environment variables in the Pod template.
#
# Example:
#
#   kubectl set env deployment/frontend \
#     APP_MODE=production
#
# Both commands can update a controller's Pod template
# and trigger a rollout.
#
# ============================================================
# 17. IMPORTANT DIFFERENCE: SET IMAGE VS APPLY
# ============================================================
#
# kubectl set image:
#   Convenient for changing a container image directly.
#
# Example:
#
#   kubectl set image deployment/frontend \
#     nginx=nginx:1.27
#
# kubectl apply:
#   Applies the configuration described in a manifest file.
#
# Example:
#
#   kubectl apply -f deployment.yaml
#
# Use set image:
#   When you need a quick image update.
#
# Use apply:
#   When you manage the complete application configuration
#   declaratively through YAML manifests.
#
# IMPORTANT:
#   If you use manifests as your source of truth, update the image
#   in the manifest too. Otherwise, a later kubectl apply may
#   restore the image declared in the file.
#
# ============================================================
# 18. COMMON ERRORS AND TROUBLESHOOTING
# ============================================================
#
# ERROR: container not found
#
# Possible reason:
#   You supplied the wrong container name.
#
# Check container names:
#
#   kubectl get deployment frontend \
#     -o jsonpath='{.spec.template.spec.containers[*].name}'
#
# Then use the correct name:
#
#   kubectl set image deployment/frontend \
#     web=nginx:1.27
#
# ------------------------------------------------------------
# ERROR: ImagePullBackOff
# ------------------------------------------------------------
#
# Possible reason:
#   Kubernetes cannot pull the new image.
#
# Common causes:
#   - Incorrect image name.
#   - Image tag does not exist.
#   - Private registry credentials are missing or invalid.
#   - Registry is unavailable.
#
# Troubleshoot:
#
#   kubectl get pods
#
#   kubectl describe pod POD_NAME
#
# ------------------------------------------------------------
# ERROR: Deployment rollout does not complete
# ------------------------------------------------------------
#
# Possible reason:
#   New Pods are failing to start or become ready.
#
# Check:
#
#   kubectl rollout status deployment/frontend
#
#   kubectl get pods
#
#   kubectl describe deployment frontend
#
#   kubectl get events --sort-by=.metadata.creationTimestamp
#
# ------------------------------------------------------------
# IMPORTANT: ImagePullPolicy
# ------------------------------------------------------------
#
# Kubernetes uses imagePullPolicy to decide when to pull an image.
#
# Common values:
#
#   Always
#     Pull the image whenever a container starts.
#
#   IfNotPresent
#     Pull only when the image is not already present locally.
#
#   Never
#     Do not pull; use an image already available on the node.
#
# Changing an image tag does not automatically mean
# imagePullPolicy will change.
#
# For production deployments, immutable image tags or digests
# help make releases predictable.
#
# ============================================================
# 19. QUICK COMMAND CHEAT SHEET
# ============================================================
#
# Update one Deployment:
#
#   kubectl set image deployment/nginx nginx=nginx:1.27
#
# Update multiple containers:
#
#   kubectl set image deployment/nginx \
#     nginx=nginx:1.27 busybox=busybox:1.37
#
# Update a DaemonSet:
#
#   kubectl set image daemonset/log-agent \
#     fluentd=fluentd:v1.16
#
# Update a StatefulSet:
#
#   kubectl set image statefulset/database \
#     mysql=mysql:8.4
#
# Update all matching Deployments:
#
#   kubectl set image deployments \
#     nginx=nginx:1.27 --all
#
# Update all containers in one resource:
#
#   kubectl set image daemonset/abc *=nginx:1.27
#
# Update resources selected by label:
#
#   kubectl set image deployment \
#     -l app=frontend nginx=nginx:1.27
#
# Update using a manifest:
#
#   kubectl set image -f deployment.yaml nginx=nginx:1.27
#
# Preview locally:
#
#   kubectl set image -f deployment.yaml \
#     nginx=nginx:1.27 --local -o yaml
#
# Client-side dry run:
#
#   kubectl set image deployment/nginx nginx=nginx:1.27 \
#     --dry-run=client -o yaml
#
# Server-side dry run:
#
#   kubectl set image deployment/nginx nginx=nginx:1.27 \
#     --dry-run=server -o yaml
#
# Check rollout:
#
#   kubectl rollout status deployment/nginx
#
# View rollout history:
#
#   kubectl rollout history deployment/nginx
#
# Undo the last Deployment rollout:
#
#   kubectl rollout undo deployment/nginx
#
# ============================================================
# END OF KUBECTL SET IMAGE GUIDE
# ============================================================
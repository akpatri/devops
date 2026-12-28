#!/bin/bash

# ============================================================
# KUBECTL LABEL
# ============================================================
#
# PURPOSE:
#   kubectl label adds, updates, displays, or removes labels
#   on Kubernetes resources.
#
#   Labels are key-value pairs attached to Kubernetes objects.
#
#   They help you:
#     - Organize resources.
#     - Identify applications and environments.
#     - Group related Pods.
#     - Select resources using label selectors.
#     - Connect Services to matching Pods.
#     - Manage workloads using labels.
#
# EXAMPLE LABEL:
#
#   app=nginx
#   environment=production
#   team=backend
#   version=v1
#
# A Kubernetes object can have multiple labels.
#
# ============================================================
# 1. BASIC SYNTAX
# ============================================================
#
# kubectl label [--overwrite] \
#   (-f FILENAME | TYPE NAME) \
#   KEY_1=VAL_1 ... KEY_N=VAL_N \
#   [--resource-version=version]
#
# TYPE:
#   Resource type, such as pod, deployment, service, or node.
#
# NAME:
#   Name of the resource.
#
# FILENAME:
#   YAML or JSON file identifying the resource.
#
# KEY=VALUE:
#   Label key and its value.
#
# --overwrite:
#   Allows an existing label value to be changed.
#
# --resource-version:
#   Updates only if the resource still has the specified version.
#
# ============================================================
# 2. UNDERSTAND KUBERNETES LABELS
# ============================================================
#
# Labels are key-value pairs attached to Kubernetes objects.
#
# Example:
#
#   apiVersion: v1
#   kind: Pod
#   metadata:
#     name: nginx
#     labels:
#       app: nginx
#       environment: production
#       team: backend
#   spec:
#     containers:
#     - name: nginx
#       image: nginx
#
# Labels in this example:
#
#   app=nginx
#   environment=production
#   team=backend
#
# Labels are stored under:
#
#   metadata.labels
#
# IMPORTANT:
#   Labels are used for identification and selection.
#   They are not the same as annotations.
#
# ============================================================
# 3. ADD A LABEL TO A POD
# ============================================================
#
# Example:
#
#   kubectl label pods foo unhealthy=true
#
# Explanation:
#
#   pods:
#     Resource type.
#
#   foo:
#     Pod name.
#
#   unhealthy=true:
#     Label key is unhealthy.
#     Label value is true.
#
# Result:
#
#   metadata:
#     labels:
#       unhealthy: "true"
#
# IMPORTANT:
#   Label values are strings.
#   Even values such as true, false, and 123 are stored
#   as strings when used as label values.
#
# ============================================================
# 4. ADD MULTIPLE LABELS
# ============================================================
#
# You can add multiple labels in one command.
#
# Example:
#
#   kubectl label pod nginx \
#     app=nginx \
#     environment=production \
#     team=backend
#
# Result:
#
#   labels:
#     app: nginx
#     environment: production
#     team: backend
#
# Practical scenario:
#
#   You have an application Pod and want to identify:
#
#     Application: nginx
#     Environment: production
#     Team: backend
#
# Command:
#
#   kubectl label pod nginx \
#     app=nginx \
#     environment=production \
#     team=backend
#
# ============================================================
# 5. OVERWRITE AN EXISTING LABEL
# ============================================================
#
# By default, kubectl label does not allow an existing
# label key to be overwritten.
#
# Example:
#
#   kubectl label pod foo status=unhealthy
#
# Suppose the Pod already has:
#
#   status=healthy
#
# The command fails because the label already exists.
#
# To change its value, use --overwrite.
#
# Example:
#
#   kubectl label --overwrite pod foo status=unhealthy
#
# Result:
#
#   Before:
#     status=healthy
#
#   After:
#     status=unhealthy
#
# IMPORTANT:
#   --overwrite allows an existing label key to receive
#   a new value.
#
#   It is not necessary when adding a completely new label.
#
# ============================================================
# 6. REMOVE A LABEL
# ============================================================
#
# To remove a label, append a hyphen (-) to its key.
#
# Syntax:
#
#   kubectl label TYPE NAME LABEL_KEY-
#
# Example:
#
#   kubectl label pods foo bar-
#
# Explanation:
#
#   bar-:
#     Removes the label named bar.
#
# Before:
#
#   labels:
#     app: nginx
#     bar: test
#
# After:
#
#   labels:
#     app: nginx
#
# IMPORTANT:
#   Removing a label does not require --overwrite.
#
# Remove multiple labels:
#
#   kubectl label pod nginx app- environment- team-
#
# Remove a label if it exists:
#
#   kubectl label pod nginx environment-
#
# ============================================================
# 7. LABEL DIFFERENT RESOURCE TYPES
# ============================================================
#
# Pod:
#
#   kubectl label pod nginx app=frontend
#
# Deployment:
#
#   kubectl label deployment nginx-deployment \
#     environment=production
#
# Service:
#
#   kubectl label service nginx-service \
#     app=nginx
#
# Node:
#
#   kubectl label node worker-1 \
#     node-type=compute
#
# Namespace:
#
#   kubectl label namespace development \
#     environment=development
#
# Job:
#
#   kubectl label job backup-job \
#     task=backup
#
# DaemonSet:
#
#   kubectl label daemonset log-agent \
#     component=logging
#
# StatefulSet:
#
#   kubectl label statefulset database \
#     app=database
#
# IMPORTANT:
#   kubectl label changes labels on the specified object.
#   It does not automatically update labels on related objects.
#
#   For example, labeling a Deployment object does not
#   automatically add that label to its Pods.
#
# ============================================================
# 8. LABEL ALL RESOURCES OF A TYPE
# ============================================================
#
# The --all flag selects all resources of the specified type
# in the current namespace.
#
# Example:
#
#   kubectl label pods --all status=unhealthy
#
# Meaning:
#
#   Selects every Pod in the current namespace and adds:
#
#     status=unhealthy
#
# Label all Deployments:
#
#   kubectl label deployments --all \
#     environment=production
#
# Label all Services:
#
#   kubectl label services --all \
#     team=backend
#
# IMPORTANT:
#   --all selects all objects of the specified resource type.
#   It does not mean every resource type in the cluster.
#
#   Review the target resources before using this option.
#
# ============================================================
# 9. LABEL RESOURCES IN ALL NAMESPACES
# ============================================================
#
# The -A / --all-namespaces option searches across namespaces.
#
# Example:
#
#   kubectl label pods --all-namespaces \
#     environment=production
#
# This is intended to target Pods across namespaces.
#
# IMPORTANT:
#   --all-namespaces is not the same as --all.
#
#   --all:
#     Selects all objects of the specified type in a namespace.
#
#   --all-namespaces:
#     Searches across namespaces.
#
#   For an explicit cluster-wide label update, review the
#   exact resource selection and command behavior first.
#
#   The documented command options include both flags,
#   but their combination and support can depend on
#   the resource and kubectl version.
#
# ============================================================
# 10. LABEL USING A YAML OR JSON FILE
# ============================================================
#
# Example:
#
#   kubectl label -f pod.json status=unhealthy
#
# Explanation:
#
#   -f pod.json:
#     Identifies the resource using the file.
#
#   status=unhealthy:
#     Adds the label.
#
# Example with YAML:
#
#   kubectl label -f pod.yaml environment=production
#
# You can also provide a directory:
#
#   kubectl label -f ./manifests/ environment=production
#
# Recursive directory processing:
#
#   kubectl label -f ./manifests/ \
#     --recursive \
#     environment=production
#
# IMPORTANT:
#   Without --local, kubectl uses the file to identify
#   the resource to update through the API server.
#
# ============================================================
# 11. DISPLAY LABELS
# ============================================================
#
# Use --list to display labels on a resource.
#
# Example:
#
#   kubectl label pod nginx --list
#
# Output example:
#
#   app=nginx
#   environment=production
#   team=backend
#
# Display labels for all Pods:
#
#   kubectl get pods --show-labels
#
# Display labels for Deployments:
#
#   kubectl get deployments --show-labels
#
# Display labels for Nodes:
#
#   kubectl get nodes --show-labels
#
# Display labels for a specific Pod:
#
#   kubectl get pod nginx --show-labels
#
# IMPORTANT:
#   --list belongs to kubectl label.
#   --show-labels is commonly used with kubectl get.
#
# ============================================================
# 12. USE LABEL SELECTORS
# ============================================================
#
# Labels become especially useful when selecting resources.
#
# Example:
#
#   kubectl get pods -l app=nginx
#
# Explanation:
#
#   -l:
#     Label selector.
#
#   app=nginx:
#     Selects Pods having the label app=nginx.
#
# Select by environment:
#
#   kubectl get pods -l environment=production
#
# Select by team:
#
#   kubectl get pods -l team=backend
#
# Select using multiple labels:
#
#   kubectl get pods \
#     -l app=nginx,environment=production
#
# Multiple selector requirements use AND logic.
#
# This means the Pod must match both:
#
#   app=nginx
#   environment=production
#
# ============================================================
# 13. LABEL SELECTOR OPERATORS
# ============================================================
#
# The --selector option supports:
#
#   =
#   ==
#   !=
#   in
#   notin
#
# A) EQUALS (=)
#
#   kubectl get pods -l app=nginx
#
#   Selects Pods where app equals nginx.
#
# B) DOUBLE EQUALS (==)
#
#   kubectl get pods -l app==nginx
#
#   Equivalent equality selector.
#
# C) NOT EQUALS (!=)
#
#   kubectl get pods -l environment!=production
#
#   Selects Pods whose environment label is not production.
#   Objects without that label also satisfy this negative
#   equality requirement.
#
# D) IN
#
#   kubectl get pods \
#     -l 'environment in (development,testing)'
#
#   Selects Pods whose environment value is either:
#
#     development
#     testing
#
# E) NOTIN
#
#   kubectl get pods \
#     -l 'environment notin (production,staging)'
#
#   Selects Pods whose environment value is neither
#   production nor staging.
#
# ============================================================
# 14. PRACTICAL SCENARIO: ORGANIZE APPLICATION PODS
# ============================================================
#
# Situation:
#
#   You have several application Pods.
#   You want to identify frontend and backend workloads.
#
# Add frontend labels:
#
#   kubectl label pod frontend-1 \
#     app=frontend \
#     environment=production
#
#   kubectl label pod frontend-2 \
#     app=frontend \
#     environment=production
#
# Add backend labels:
#
#   kubectl label pod backend-1 \
#     app=backend \
#     environment=production
#
#   kubectl label pod backend-2 \
#     app=backend \
#     environment=production
#
# Get frontend Pods:
#
#   kubectl get pods -l app=frontend
#
# Get backend Pods:
#
#   kubectl get pods -l app=backend
#
# Get all production Pods:
#
#   kubectl get pods -l environment=production
#
# ============================================================
# 15. PRACTICAL SCENARIO: SERVICE SELECTS PODS USING LABELS
# ============================================================
#
# This is one of the most important uses of labels.
#
# A Service uses a selector to find matching Pods.
#
# Example Pod:
#
#   apiVersion: v1
#   kind: Pod
#   metadata:
#     name: nginx
#     labels:
#       app: nginx
#   spec:
#     containers:
#     - name: nginx
#       image: nginx
#
# Example Service:
#
#   apiVersion: v1
#   kind: Service
#   metadata:
#     name: nginx-service
#   spec:
#     selector:
#       app: nginx
#     ports:
#     - port: 80
#       targetPort: 80
#
# The Service selector is:
#
#   app=nginx
#
# The Pod label is:
#
#   app=nginx
#
# Because they match, the Service can select the Pod.
#
# Now imagine the Pod has no app label.
#
# Add it:
#
#   kubectl label pod nginx app=nginx
#
# Check the Service:
#
#   kubectl describe service nginx-service
#
# Check endpoints:
#
#   kubectl get endpoints nginx-service
#
# IMPORTANT:
#   If the Service selector does not match the Pod labels,
#   the Service will not select those Pods.
#
#   A Service can exist without matching endpoints.
#
# ============================================================
# 16. IMPORTANT: DEPLOYMENT LABELS VS POD TEMPLATE LABELS
# ============================================================
#
# A Deployment contains labels in two important places.
#
# A) DEPLOYMENT OBJECT LABELS
#
#   metadata:
#     labels:
#       app: nginx
#
# These labels identify the Deployment object itself.
#
# B) POD TEMPLATE LABELS
#
#   spec:
#     template:
#       metadata:
#         labels:
#           app: nginx
#
# These labels are applied to Pods created by the Deployment.
#
# IMPORTANT:
#   Running:
#
#     kubectl label deployment nginx-deployment \
#       environment=production
#
#   changes the Deployment object's metadata labels.
#
#   It does not automatically add the label to its Pod template.
#
# To label the Pod template, update the Deployment's
# Pod template using an appropriate command, for example:
#
#   kubectl patch deployment nginx-deployment \
#     --type=merge \
#     -p '{"spec":{"template":{"metadata":{"labels":{"environment":"production"}}}}}'
#
# This changes the Pod template and normally triggers a rollout.
#
# ============================================================
# 17. LABEL NODES
# ============================================================
#
# Labels are commonly used to identify Node roles or capabilities.
#
# Example:
#
#   kubectl label node worker-1 node-type=compute
#
# Add a storage label:
#
#   kubectl label node worker-2 storage=ssd
#
# Add an environment label:
#
#   kubectl label node worker-1 environment=production
#
# View Node labels:
#
#   kubectl get nodes --show-labels
#
# Select Nodes:
#
#   kubectl get nodes -l node-type=compute
#
# Practical scenario:
#
#   You want certain Pods to run only on compute Nodes.
#
#   First label the Node:
#
#     kubectl label node worker-1 node-type=compute
#
#   Then use nodeSelector in a Pod specification:
#
#     spec:
#       nodeSelector:
#         node-type: compute
#
# Kubernetes schedules the Pod only onto a Node matching
# that nodeSelector.
#
# IMPORTANT:
#   Labels alone do not force scheduling.
#   The Pod must have an appropriate nodeSelector,
#   node affinity, or other scheduling rule.
#
# ============================================================
# 18. LABEL NAMESPACES
# ============================================================
#
# Example:
#
#   kubectl label namespace development \
#     environment=development
#
# Label production namespace:
#
#   kubectl label namespace production \
#     environment=production
#
# View namespace labels:
#
#   kubectl get namespaces --show-labels
#
# Select namespaces:
#
#   kubectl get namespaces -l environment=production
#
# Practical scenario:
#
#   You want to identify namespaces by environment.
#
#   development -> environment=development
#   staging     -> environment=staging
#   production  -> environment=production
#
# ============================================================
# 19. LOCAL MODE
# ============================================================
#
# --local:
#   Processes the resource locally without contacting
#   the Kubernetes API server.
#
# Example:
#
#   kubectl label -f pod.yaml \
#     environment=production \
#     --local \
#     -o yaml
#
# Explanation:
#
#   -f pod.yaml:
#     Reads the local resource definition.
#
#   environment=production:
#     Adds the label.
#
#   --local:
#     Performs the change locally.
#
#   -o yaml:
#     Prints the modified YAML.
#
# Practical scenario:
#
#   You are preparing a manifest for deployment.
#   You want to add labels and inspect the result
#   without changing the live cluster.
#
# IMPORTANT:
#   Local mode changes only the local representation.
#   It does not update the live Kubernetes resource.
#
# ============================================================
# 20. DRY RUN
# ============================================================
#
# --dry-run controls whether the update is persisted.
#
# Default:
#
#   none
#
# Accepted values:
#
#   none
#   client
#   server
#
# A) NORMAL UPDATE
#
#   kubectl label pod nginx environment=production
#
#   none:
#     Normal operation.
#     The update is sent to the API server and persisted.
#
# B) CLIENT DRY RUN
#
#   kubectl label pod nginx environment=production \
#     --dry-run=client -o yaml
#
#   client:
#     Processes the change locally and prints the result.
#
# C) SERVER DRY RUN
#
#   kubectl label pod nginx environment=production \
#     --dry-run=server -o yaml
#
#   server:
#     Sends a dry-run request to the API server.
#     The server processes the request without persisting it.
#
# IMPORTANT:
#   Dry-run does not permanently change the resource.
#
# ============================================================
# 21. RESOURCE VERSION
# ============================================================
#
# --resource-version:
#   Updates the resource only if its current resource version
#   matches the version specified in the command.
#
# This helps prevent accidental updates based on stale data.
#
# Example from the documentation:
#
#   kubectl label pods foo status=unhealthy \
#     --resource-version=1
#
# Meaning:
#
#   Update Pod foo only if its current resource version
#   is 1.
#
# If the resource version has changed, the update fails.
#
# Get the current resource version:
#
#   kubectl get pod foo \
#     -o jsonpath='{.metadata.resourceVersion}'
#
# Store it in a shell variable:
#
#   VERSION=$(kubectl get pod foo \
#     -o jsonpath='{.metadata.resourceVersion}')
#
# Use it:
#
#   kubectl label pod foo status=unhealthy \
#     --resource-version="$VERSION"
#
# IMPORTANT:
#   Resource versions are Kubernetes concurrency tokens.
#   Do not assume the version will remain unchanged.
#
#   --resource-version is only valid when specifying
#   a single resource.
#
# ============================================================
# 22. LABEL KEY AND VALUE RULES
# ============================================================
#
# According to the command documentation:
#
#   A label key and value:
#
#     - Must begin with a letter or number.
#     - May contain letters.
#     - May contain numbers.
#     - May contain hyphens.
#     - May contain dots.
#     - May contain underscores.
#     - Can be up to 63 characters each.
#
# A key can optionally have a DNS subdomain prefix
# followed by a slash.
#
# Example:
#
#   example.com/my-app=frontend
#
# Explanation:
#
#   example.com:
#     DNS subdomain prefix.
#
#   my-app:
#     Label name.
#
#   frontend:
#     Label value.
#
# Other valid-looking examples:
#
#   app=nginx
#   environment=production
#   team=backend
#   version=v1
#   app.kubernetes.io/name=nginx
#   app.kubernetes.io/component=frontend
#
# IMPORTANT:
#   Kubernetes label keys have additional syntax rules:
#
#   - The optional DNS prefix has its own DNS subdomain rules.
#   - The name portion has a maximum length of 63 characters.
#   - The value may be empty.
#   - Non-empty values must begin and end with an alphanumeric
#     character and may contain '-', '_', and '.' internally.
#
#   Follow Kubernetes label syntax when designing labels.
#
# ============================================================
# 23. OPTIONS AND FLAGS
# ============================================================
#
# ------------------------------------------------------------
# --all
# ------------------------------------------------------------
#
# Description:
#   Selects all resources of the specified type
#   in the current namespace.
#
# Example:
#
#   kubectl label pods --all environment=production
#
# ------------------------------------------------------------
# -A, --all-namespaces
# ------------------------------------------------------------
#
# Description:
#   Checks or selects the specified action across namespaces
#   where supported by the command and resource type.
#
# Example:
#
#   kubectl label pods -A --all environment=production
#
# IMPORTANT:
#   Be careful when combining this with --all.
#   It can affect a large number of resources.
#
# ------------------------------------------------------------
# --allow-missing-template-keys
# ------------------------------------------------------------
#
# Default: true
#
# Description:
#   Controls whether missing keys in templates are ignored.
#
# Applies only to Go template and JSONPath output formats.
#
# true:
#   Ignore missing template keys.
#
# false:
#   Report an error when a referenced key is missing.
#
# ------------------------------------------------------------
# --dry-run
# ------------------------------------------------------------
#
# Default: none
#
# Accepted values:
#
#   none
#   client
#   server
#
# none:
#   Normal update; persist the change.
#
# client:
#   Process locally without persisting the resource.
#
# server:
#   Submit a dry-run request to the API server.
#
# ------------------------------------------------------------
# --field-manager
# ------------------------------------------------------------
#
# Default: kubectl-label
#
# Description:
#   Specifies the manager name used to track field ownership.
#
# Example:
#
#   kubectl label pod nginx app=nginx \
#     --field-manager=label-manager
#
# ------------------------------------------------------------
# --field-selector
# ------------------------------------------------------------
#
# Description:
#   Filters resources using fields rather than labels.
#
# Supported operators:
#
#   =
#   ==
#   !=
#
# Example:
#
#   kubectl label pods \
#     --field-selector=status.phase=Running \
#     environment=production
#
# Meaning:
#
#   Selects Pods whose phase is Running,
#   then applies the requested label.
#
# IMPORTANT:
#   Field selectors and label selectors are different.
#
#   Field selector:
#     Filters using resource fields.
#
#   Label selector:
#     Filters using metadata labels.
#
#   The API server supports only a limited set of field
#   selectors for each resource type.
#
# ------------------------------------------------------------
# -f, --filename
# ------------------------------------------------------------
#
# Description:
#   Identifies resources using a filename, directory, or URL.
#
# Example:
#
#   kubectl label -f pod.yaml environment=production
#
# ------------------------------------------------------------
# -h, --help
# ------------------------------------------------------------
#
# Description:
#   Displays help information for kubectl label.
#
# Example:
#
#   kubectl label --help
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
#   kubectl label -k ./overlays/production \
#     environment=production
#
# IMPORTANT:
#   Cannot be used together with -f or -R.
#
# ------------------------------------------------------------
# --list
# ------------------------------------------------------------
#
# Description:
#   Displays labels for the specified resource.
#
# Example:
#
#   kubectl label pod nginx --list
#
# ------------------------------------------------------------
# --local
# ------------------------------------------------------------
#
# Description:
#   Processes the resource locally without contacting
#   the API server.
#
# Example:
#
#   kubectl label -f pod.yaml environment=production \
#     --local -o yaml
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
# YAML example:
#
#   kubectl label pod nginx app=nginx \
#     --dry-run=client -o yaml
#
# ------------------------------------------------------------
# --overwrite
# ------------------------------------------------------------
#
# Description:
#   Allows an existing label key to be assigned a new value.
#
# Example:
#
#   kubectl label --overwrite pod nginx \
#     environment=production
#
# Without this flag, an attempt to overwrite an existing
# label value is rejected.
#
# ------------------------------------------------------------
# -R, --recursive
# ------------------------------------------------------------
#
# Description:
#   Recursively processes files inside the directory
#   specified using -f.
#
# Example:
#
#   kubectl label -f ./manifests/ \
#     --recursive \
#     environment=production
#
# ------------------------------------------------------------
# --resource-version
# ------------------------------------------------------------
#
# Description:
#   Performs the update only if the resource version matches.
#
# Example:
#
#   kubectl label pod nginx app=nginx \
#     --resource-version=12345
#
# Only valid when specifying one resource.
#
# ------------------------------------------------------------
# -l, --selector
# ------------------------------------------------------------
#
# Description:
#   Selects resources using existing labels.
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
#   kubectl label pods \
#     -l environment=development \
#     team=backend
#
# Meaning:
#   Finds Pods labeled environment=development
#   and adds team=backend.
#
# Multiple requirements use AND logic.
#
# ------------------------------------------------------------
# --show-managed-fields
# ------------------------------------------------------------
#
# Description:
#   Includes managedFields information when printing
#   resources in JSON or YAML format.
#
# Example:
#
#   kubectl label pod nginx app=nginx \
#     --dry-run=client \
#     -o yaml \
#     --show-managed-fields
#
# ------------------------------------------------------------
# --template
# ------------------------------------------------------------
#
# Description:
#   Specifies a Go template string or template file.
#
# Used with:
#
#   -o go-template
#   -o go-template-file
#
# Example:
#
#   kubectl label pod nginx app=nginx \
#     --dry-run=client \
#     -o go-template \
#     --template='{{.metadata.name}}'
#
# ------------------------------------------------------------
# GENERAL KUBECTL FLAGS
# ------------------------------------------------------------
#
# These are common kubectl-wide options.
#
# -n, --namespace:
#   Selects the namespace.
#
# Example:
#
#   kubectl label pod nginx environment=production \
#     -n development
#
# --context:
#   Selects a kubeconfig context.
#
# Example:
#
#   kubectl --context=production \
#     label pod nginx environment=production
#
# ============================================================
# 24. LABELS VS ANNOTATIONS
# ============================================================
#
# LABELS:
#
#   - Used to identify and select Kubernetes objects.
#   - Can be used with label selectors.
#   - Commonly used by Services and workload controllers.
#
# Example:
#
#   app=nginx
#   environment=production
#
# ANNOTATIONS:
#
#   - Store additional metadata.
#   - Are not used by Kubernetes label selectors.
#   - Can hold larger or more descriptive information.
#
# Example:
#
#   description="Production Nginx application"
#   owner="platform-team"
#
# Commands:
#
#   kubectl label pod nginx app=nginx
#
#   kubectl annotate pod nginx \
#     description="Production Nginx application"
#
# IMPORTANT:
#   Use labels for identification and selection.
#   Use annotations for additional metadata.
#
# ============================================================
# 25. LABELS VS SELECTORS
# ============================================================
#
# LABEL:
#
#   Adds metadata to an object.
#
# Example:
#
#   kubectl label pod nginx app=nginx
#
# SELECTOR:
#
#   Finds objects using existing labels.
#
# Example:
#
#   kubectl get pods -l app=nginx
#
# Remember:
#
#   kubectl label:
#     Creates or changes labels.
#
#   kubectl get -l:
#     Finds resources matching labels.
#
# ============================================================
# 26. COMMON ERRORS AND TROUBLESHOOTING
# ============================================================
#
# ERROR 1: LABEL ALREADY EXISTS
#
# Example:
#
#   kubectl label pod nginx app=frontend
#
# Possible reason:
#   The Pod already has the app label.
#
# Solution:
#
#   kubectl label --overwrite pod nginx app=frontend
#
# ------------------------------------------------------------
# ERROR 2: INVALID LABEL
#
# Possible reason:
#   The key or value does not follow Kubernetes label syntax.
#
# Incorrect examples:
#
#   app name=nginx
#   environment=production environment
#
# Better examples:
#
#   app=nginx
#   environment=production
#   team=backend
#
# ------------------------------------------------------------
# ERROR 3: RESOURCE NOT FOUND
#
# Possible reason:
#   The resource name or namespace is incorrect.
#
# Check:
#
#   kubectl get pods
#
#   kubectl get pods -A
#
# Retry with the correct namespace:
#
#   kubectl label pod nginx app=nginx -n development
#
# ------------------------------------------------------------
# ERROR 4: SERVICE HAS NO ENDPOINTS
#
# Possible reason:
#   The Service selector does not match Pod labels.
#
# Check Pod labels:
#
#   kubectl get pods --show-labels
#
# Check Service selector:
#
#   kubectl describe service nginx-service
#
# Check endpoints:
#
#   kubectl get endpoints nginx-service
#
# Check EndpointSlices:
#
#   kubectl get endpointslices
#
# Add the required Pod label if appropriate:
#
#   kubectl label pod nginx app=nginx
#
# ------------------------------------------------------------
# ERROR 5: DEPLOYMENT PODS DID NOT GET THE NEW LABEL
#
# Possible reason:
#   You labeled the Deployment object instead of its
#   Pod template.
#
# Check Deployment labels:
#
#   kubectl get deployment nginx-deployment \
#     --show-labels
#
# Check Pod labels:
#
#   kubectl get pods --show-labels
#
# Remember:
#
#   Deployment metadata labels and Pod template labels
#   are separate.
#
# ============================================================
# 27. IMPORTANT: LABELING A RUNNING POD VS A POD TEMPLATE
# ============================================================
#
# Example:
#
#   kubectl label pod nginx environment=production
#
# This changes the existing Pod's metadata.
#
# It does not necessarily change the Deployment template
# that created the Pod.
#
# If the Pod is deleted and recreated by its controller,
# the new Pod will receive labels from the controller's
# Pod template.
#
# To make a label persistent for future Pods,
# update the Pod template.
#
# Example:
#
#   kubectl patch deployment nginx-deployment \
#     --type=merge \
#     -p '{"spec":{"template":{"metadata":{"labels":{"environment":"production"}}}}}'
#
# This updates the Deployment's Pod template.
#
# IMPORTANT:
#   Changing a Pod template normally triggers a Deployment
#   rollout, because the Pod template has changed.
#
# ============================================================
# 28. QUICK COMMAND CHEAT SHEET
# ============================================================
#
# Add a label:
#
#   kubectl label pod nginx app=nginx
#
# Add multiple labels:
#
#   kubectl label pod nginx \
#     app=nginx environment=production team=backend
#
# Overwrite a label:
#
#   kubectl label --overwrite pod nginx app=frontend
#
# Remove a label:
#
#   kubectl label pod nginx app-
#
# Remove multiple labels:
#
#   kubectl label pod nginx app- environment-
#
# Label all Pods:
#
#   kubectl label pods --all environment=production
#
# Label using a file:
#
#   kubectl label -f pod.yaml app=nginx
#
# Label using a directory:
#
#   kubectl label -f ./manifests/ environment=production
#
# Display labels:
#
#   kubectl label pod nginx --list
#
# Show labels using get:
#
#   kubectl get pods --show-labels
#
# Select Pods:
#
#   kubectl get pods -l app=nginx
#
# Select multiple labels:
#
#   kubectl get pods -l app=nginx,environment=production
#
# Label a Node:
#
#   kubectl label node worker-1 node-type=compute
#
# Label a Namespace:
#
#   kubectl label namespace development environment=development
#
# Local mode:
#
#   kubectl label -f pod.yaml app=nginx --local -o yaml
#
# Client dry run:
#
#   kubectl label pod nginx app=nginx \
#     --dry-run=client -o yaml
#
# Server dry run:
#
#   kubectl label pod nginx app=nginx \
#     --dry-run=server -o yaml
#
# Use resource version:
#
#   kubectl label pod nginx app=nginx \
#     --resource-version=12345
#
# ============================================================
# 29. IMPORTANT TAKEAWAYS
# ============================================================
#
# 1. Labels are key-value pairs attached to Kubernetes objects.
#
# 2. kubectl label adds, updates, displays, or removes labels.
#
# 3. Use KEY=VALUE to add a label.
#
# 4. Use --overwrite to change an existing label value.
#
# 5. Use KEY- to remove a label.
#
# 6. Use --all to select all objects of a specified type
#    in the namespace.
#
# 7. Use -l / --selector to filter resources by labels.
#
# 8. Use --list or kubectl get --show-labels to inspect labels.
#
# 9. Services use selectors to find matching Pods.
#
# 10. Deployment object labels and Pod template labels
#     are different.
#
# 11. Labels are for identification and selection.
#     Annotations store additional metadata.
#
# 12. Labels on a Pod do not automatically update
#     the controller's Pod template.
#
# ============================================================
# END OF KUBECTL LABEL GUIDE
# ============================================================
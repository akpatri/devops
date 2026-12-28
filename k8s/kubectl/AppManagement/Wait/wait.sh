#!/bin/bash

################################################################################
# KUBECTL WAIT - COMPLETE BEGINNER-FRIENDLY GUIDE
#
# Purpose:
#   Wait until a Kubernetes resource reaches a specified condition,
#   is created, is deleted, or has a particular field value.
#
# Common use cases:
#   - Wait until a Pod becomes Ready.
#   - Wait until a Deployment becomes Available.
#   - Wait until a Service receives a LoadBalancer IP.
#   - Wait until a resource is created.
#   - Wait until a resource is deleted.
#   - Wait until a specific JSONPath field has a desired value.
#
# IMPORTANT:
#   kubectl wait does not create, update, or delete resources.
#   It only waits and checks whether the requested condition is satisfied.
################################################################################


################################################################################
# 1. BASIC SYNTAX
################################################################################

# Syntax:
#
#   kubectl wait RESOURCE [options]
#
# Common forms:
#
#   kubectl wait --for=condition=Ready pod/mypod
#
#   kubectl wait --for=create pod/mypod
#
#   kubectl wait --for=delete pod/mypod
#
#   kubectl wait --for=jsonpath='{.status.phase}'=Running pod/mypod
#
# You can identify resources using:
#
#   TYPE/NAME
#   RESOURCE.GROUP/NAME
#   RESOURCE.GROUP
#   -f FILENAME
#   -l LABEL_SELECTOR
#   --all
#
# The command waits until the specified condition is satisfied for
# every selected resource.
#
# If multiple conditions are supplied, they are AND'ed together:
# every requested condition must be satisfied.


################################################################################
# 2. UNDERSTANDING RESOURCE CONDITIONS
################################################################################

# Kubernetes resources can have status conditions.
#
# A condition generally describes the state of a resource.
#
# Examples:
#
#   Ready
#   Available
#   Progressing
#   Complete
#   ContainersReady
#
# A condition commonly has fields such as:
#
#   type
#   status
#   reason
#   message
#   lastTransitionTime
#
# Example Pod status conditions:
#
#   status:
#     conditions:
#     - type: Initialized
#       status: "True"
#     - type: Ready
#       status: "True"
#     - type: ContainersReady
#       status: "True"
#
# When you run:
#
#   kubectl wait --for=condition=Ready pod/mypod
#
# kubectl waits until the Pod has a Ready condition whose status is True.
#
# IMPORTANT:
#   A resource must expose the requested condition.
#   Not every Kubernetes resource supports every condition name.
#
#   Check available conditions:
#
#       kubectl get pod mypod -o yaml
#
#   Or:
#
#       kubectl describe pod mypod


################################################################################
# 3. WAIT FOR A POD TO BECOME READY
################################################################################

# This is one of the most common uses of kubectl wait.
#
# Example:
#
#   kubectl wait --for=condition=Ready pod/busybox1
#
# Meaning:
#
#   Wait until Pod busybox1 has condition Ready=True.
#
# If the Pod is not ready yet, kubectl continues waiting.
#
# When the condition is satisfied, kubectl prints a success message.
#
# Practical example:
#
#   kubectl run nginx --image=nginx
#
#   kubectl wait --for=condition=Ready pod/nginx --timeout=120s
#
#   kubectl get pod nginx
#
# This is useful in scripts where you need to ensure a Pod is ready
# before running the next operation.


################################################################################
# 4. WAIT FOR A CONDITION TO BE FALSE
################################################################################

# By default, condition values are treated as true.
#
# Example:
#
#   kubectl wait --for=condition=Ready pod/busybox1
#
# Equivalent to:
#
#   kubectl wait --for=condition=Ready=true pod/busybox1
#
# You can explicitly wait for a condition to become false.
#
# Example:
#
#   kubectl wait --for=condition=Ready=false pod/busybox1
#
# Meaning:
#
#   Wait until the Pod's Ready condition has status False.
#
# Another example:
#
#   kubectl wait --for=condition=ContainersReady=false pod/busybox1
#
# IMPORTANT:
#
#   This does not wait for the condition to disappear.
#   It waits for the condition to exist with the requested status value.
#
#   Condition values are compared using Unicode simple case folding,
#   so comparisons are generally case-insensitive.
#
#   For example, true and True are treated equivalently.


################################################################################
# 5. WAIT FOR A DEPLOYMENT TO BECOME AVAILABLE
################################################################################

# A Deployment exposes conditions such as:
#
#   Available
#   Progressing
#
# Example:
#
#   kubectl wait --for=condition=Available deployment/nginx
#
# Meaning:
#
#   Wait until the Deployment reports Available=True.
#
# Practical example:
#
#   kubectl create deployment nginx --image=nginx
#
#   kubectl wait --for=condition=Available \
#     deployment/nginx \
#     --timeout=120s
#
# Verify:
#
#   kubectl get deployment nginx
#
# IMPORTANT:
#
#   Available=True means the Deployment has the required availability
#   according to its Deployment status.
#
#   It does not necessarily mean every desired replica is available.
#
#   To check rollout completion, use:
#
#       kubectl rollout status deployment/nginx
#
# Difference:
#
#   condition=Available:
#       Waits for the Deployment's Available condition.
#
#   rollout status:
#       Waits for the Deployment rollout to complete.


################################################################################
# 6. WAIT FOR A POD TO REACH A PARTICULAR PHASE USING JSONPATH
################################################################################

# kubectl wait can also monitor a particular field using JSONPath.
#
# Syntax:
#
#   kubectl wait \
#     --for=jsonpath='{JSONPATH_EXPRESSION}'=EXPECTED_VALUE \
#     RESOURCE
#
# Example:
#
#   kubectl wait \
#     --for=jsonpath='{.status.phase}'=Running \
#     pod/busybox1
#
# Meaning:
#
#   Wait until:
#
#       .status.phase
#
#   has the value:
#
#       Running
#
# Common Pod phases:
#
#   Pending
#   Running
#   Succeeded
#   Failed
#   Unknown
#
# IMPORTANT:
#   Pod phase and Pod Ready condition are different concepts.
#
#   Running:
#       The Pod has been bound to a node and its containers have been
#       created. At least one container is running, starting, or restarting.
#
#   Ready=True:
#       The Pod is considered ready to receive traffic according to
#       its readiness conditions.
#
# A Pod can be Running but not Ready.


################################################################################
# 7. WAIT FOR A SPECIFIC CONDITION USING JSONPATH
################################################################################

# Example:
#
#   kubectl wait \
#     --for='jsonpath={.status.conditions[?(@.type=="Ready")].status}=True' \
#     pod/busybox1
#
# This uses JSONPath to find the Ready condition and checks its status.
#
# Explanation:
#
#   .status.conditions
#       Reads the list of Pod conditions.
#
#   [?(@.type=="Ready")]
#       Selects the condition whose type is Ready.
#
#   .status
#       Reads the status of that condition.
#
#   =True
#       Waits until the selected value becomes True.
#
# Useful when:
#
#   You want to wait for a particular condition field rather than
#   using the simpler condition= syntax.
#
# For ordinary Pod readiness checks, prefer:
#
#   kubectl wait --for=condition=Ready pod/busybox1


################################################################################
# 8. WAIT FOR A SERVICE TO RECEIVE A LOAD BALANCER ADDRESS
################################################################################

# A Service of type LoadBalancer may receive an external address
# asynchronously.
#
# Example:
#
#   kubectl expose deployment nginx \
#     --port=80 \
#     --type=LoadBalancer
#
# Wait until the Service has an ingress entry:
#
#   kubectl wait \
#     --for=jsonpath='{.status.loadBalancer.ingress}' \
#     service/nginx \
#     --timeout=300s
#
# Explanation:
#
#   .status.loadBalancer.ingress
#       Contains the assigned load balancer ingress information.
#
#   kubectl wait
#       Waits until the JSONPath expression has a non-empty value.
#
# IMPORTANT:
#
#   - This requires an environment where LoadBalancer Services can
#     receive an ingress address.
#   - A local cluster may not provide a load balancer automatically.
#   - The value may contain a hostname or an IP address.
#
# Inspect the Service:
#
#   kubectl get service nginx
#
#   kubectl describe service nginx


################################################################################
# 9. WAIT FOR A RESOURCE TO BE CREATED
################################################################################

# Use:
#
#   --for=create
#
# This waits until the requested resource exists.
#
# Example:
#
#   kubectl wait --for=create secret/busybox1 --timeout=30s
#
# Meaning:
#
#   Wait until Secret busybox1 is created.
#
# Practical example:
#
#   kubectl create secret generic busybox1 \
#     --from-literal=username=admin \
#     --dry-run=client \
#     -o yaml > secret.yaml
#
#   kubectl apply -f secret.yaml
#
#   kubectl wait --for=create secret/busybox1 --timeout=30s
#
# IMPORTANT:
#
#   --for=create checks resource existence.
#   It does not check whether the resource is fully configured or ready.
#
#   For example, a Pod can exist while still being Pending.
#
#   To wait for both creation and readiness:
#
#       kubectl wait --for=create --for=condition=Ready \
#         pod/busybox1 --timeout=120s


################################################################################
# 10. WAIT FOR A RESOURCE TO BE DELETED
################################################################################

# Use:
#
#   --for=delete
#
# This waits until the resource no longer exists.
#
# Example:
#
#   kubectl delete pod busybox1
#
#   kubectl wait --for=delete pod/busybox1 --timeout=60s
#
# Meaning:
#
#   Wait until Pod busybox1 is deleted.
#
# Useful when:
#
#   - You are deleting a Pod before recreating it.
#   - A script must wait for cleanup.
#   - A resource has finalizers and deletion takes time.
#
# IMPORTANT:
#
#   Deleting a resource and waiting for deletion are separate operations.
#
#   kubectl wait --for=delete does not delete the resource.
#
#   You must issue kubectl delete separately.


################################################################################
# 11. WAIT FOR MULTIPLE CONDITIONS
################################################################################

# You can supply --for multiple times.
#
# Multiple conditions are AND'ed together.
#
# This means every specified condition must be satisfied.
#
# Example:
#
#   kubectl wait \
#     --for=create \
#     --for=condition=Ready \
#     pod/busybox1 \
#     --timeout=120s
#
# Meaning:
#
#   1. Wait for the Pod to be created.
#   2. Then wait for its Ready condition to become True.
#
# IMPORTANT:
#
#   If --for=create is supplied, creation is always waited for first.
#
#   Other conditions are then evaluated in sequence.
#
# Another example:
#
#   kubectl wait \
#     --for=condition=Ready \
#     --for=jsonpath='{.status.phase}'=Running \
#     pod/busybox1 \
#     --timeout=120s
#
# Both conditions must be satisfied.
#
# This means:
#
#   Ready=True
#   AND
#   status.phase=Running


################################################################################
# 12. WAIT FOR MULTIPLE RESOURCES
################################################################################

# kubectl wait can wait for multiple resources.
#
# Example:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pod/nginx \
#     pod/redis \
#     pod/busybox
#
# The command waits until every specified Pod satisfies the condition.
#
# Another example:
#
#   kubectl wait \
#     --for=condition=Available \
#     deployment/frontend \
#     deployment/backend \
#     --timeout=180s
#
# Both Deployments must report Available=True.
#
# IMPORTANT:
#
#   The command succeeds only when the requested condition has been
#   observed for every selected resource.


################################################################################
# 13. WAIT FOR ALL RESOURCES OF A TYPE
################################################################################

#------------------------------------------------------------------------------
# --all
#------------------------------------------------------------------------------

# Description:
#   Selects all resources of the specified type in the namespace.
#
# Example:
#
#   kubectl wait --for=condition=Ready pods --all
#
# Meaning:
#
#   Wait until all selected Pods in the current namespace are Ready.
#
# Another example:
#
#   kubectl wait --for=condition=Available deployments --all
#
# Meaning:
#
#   Wait until all Deployments in the current namespace are Available.
#
# Example with a namespace:
#
#   kubectl wait --for=condition=Ready pods \
#     --all \
#     -n production
#
# IMPORTANT:
#
#   --all selects resources of the specified type.
#   It does not automatically select every resource type in the cluster.
#
#   If a namespace has no matching resources, do not assume that this
#   proves your application has become healthy.


################################################################################
# 14. WAIT FOR RESOURCES MATCHING A LABEL SELECTOR
################################################################################

#------------------------------------------------------------------------------
# -l, --selector string
#------------------------------------------------------------------------------

# Description:
#   Selects resources using labels.
#
# Supported operators:
#
#   =
#   ==
#   !=
#
# Example:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pods \
#     -l app=nginx
#
# Meaning:
#
#   Wait for all Pods matching app=nginx to become Ready.
#
# Another example:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pods \
#     -l app=frontend,environment=production
#
# Both label requirements must match.
#
# Example:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pods \
#     -l environment!=development
#
# Selects Pods whose environment label is not development.
#
# IMPORTANT:
#
#   The selector chooses which resources are checked.
#   It does not create labels or change resource configuration.
#
#   Check labels:
#
#       kubectl get pods --show-labels
#
#   Check matching Pods:
#
#       kubectl get pods -l app=nginx


################################################################################
# 15. WAIT ACROSS ALL NAMESPACES
################################################################################

#------------------------------------------------------------------------------
# -A, --all-namespaces
#------------------------------------------------------------------------------

# Description:
#   Selects resources across all namespaces.
#
# Example:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pods \
#     --all-namespaces
#
# Meaning:
#
#   Wait for the selected Pods across namespaces.
#
# Example with a label selector:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pods \
#     -A \
#     -l app=nginx
#
# IMPORTANT:
#
#   -A ignores the namespace in the current context.
#   It also overrides an explicitly supplied --namespace value.
#
#   Waiting across all namespaces can take longer because more
#   resources are selected.
#
#   Your Kubernetes identity must have permission to access the
#   selected resources across those namespaces.


################################################################################
# 16. WAIT USING A FIELD SELECTOR
################################################################################

#------------------------------------------------------------------------------
# --field-selector string
#------------------------------------------------------------------------------

# Description:
#   Filters resources using Kubernetes fields rather than labels.
#
# Supported operators:
#
#   =
#   ==
#   !=
#
# Example:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pods \
#     --field-selector=status.phase=Running
#
# This selects Pods whose phase is Running and waits for their
# Ready condition.
#
# Another example:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pods \
#     --field-selector=spec.nodeName=worker-1
#
# This selects Pods scheduled to worker-1.
#
# Multiple field selectors:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pods \
#     --field-selector=status.phase=Running,spec.nodeName=worker-1
#
# Both field requirements must match.
#
# IMPORTANT:
#
#   Kubernetes supports only a limited set of field selectors for
#   each resource type.
#
#   A field selector filters resources.
#   It does not wait for the selected field to change.
#
#   For waiting for a field value, use --for=jsonpath instead.


################################################################################
# 17. WAIT USING A MANIFEST FILE
################################################################################

#------------------------------------------------------------------------------
# -f, --filename strings
#------------------------------------------------------------------------------

# Description:
#   Identifies the resource or resources using manifest files.
#
# Example:
#
#   kubectl wait \
#     --for=condition=Ready \
#     -f pod.yaml
#
# The resource is identified from the manifest.
#
# Multiple files:
#
#   kubectl wait \
#     --for=condition=Ready \
#     -f pod.yaml \
#     -f another-pod.yaml
#
# Directory:
#
#   kubectl wait \
#     --for=condition=Ready \
#     -f ./manifests/
#
# Useful when:
#
#   You have already defined the resources in YAML files and want
#   to wait for those resources after applying them.
#
# Example workflow:
#
#   kubectl apply -f ./manifests/
#
#   kubectl wait \
#     --for=condition=Ready \
#     -f ./manifests/ \
#     --timeout=180s
#
# IMPORTANT:
#
#   -f identifies the resources to wait for.
#   It does not apply or create those resources.


################################################################################
# 18. RECURSIVE DIRECTORY PROCESSING
################################################################################

#------------------------------------------------------------------------------
# -R, --recursive
# Default: true
#------------------------------------------------------------------------------

# Description:
#   Processes the directory used with -f recursively.
#
# Default:
#
#   true
#
# Example directory:
#
#   manifests/
#   |
#   |-- frontend/
#   |   |-- pod.yaml
#   |
#   |-- backend/
#       |-- pod.yaml
#
# Example:
#
#   kubectl wait \
#     --for=condition=Ready \
#     -f ./manifests/ \
#     -R
#
# Kustomize-like directory structures are not automatically built
# by this option.
#
# It recursively processes resource files.
#
# IMPORTANT:
#   This is different from:
#
#       kubectl wait -k ./manifests/
#
#   The documented kubectl wait options do not include a -k flag.
#   Use -f for manifest identification.


################################################################################
# 19. LOCAL MODE
################################################################################

#------------------------------------------------------------------------------
# --local
#------------------------------------------------------------------------------

# Description:
#   Runs locally without contacting the API server.
#
# Example:
#
#   kubectl wait --local -f pod.yaml
#
# IMPORTANT:
#
#   Waiting for a live resource condition requires information from
#   the Kubernetes API server.
#
#   Local mode does not provide live cluster status.
#
#   The documented description for this flag refers to local annotation
#   processing. It should not be treated as a way to wait for a Pod
#   or Deployment to become Ready.
#
#   For normal kubectl wait operations, do not use --local.


################################################################################
# 20. TIMEOUT
################################################################################

#------------------------------------------------------------------------------
# --timeout duration
# Default: 30s
#------------------------------------------------------------------------------

# Description:
#   Specifies how long kubectl waits before giving up.
#
# Default:
#
#   30 seconds
#
# Accepted duration examples:
#
#   10s
#   30s
#   1m
#   2m
#   5m
#
#
# Example 1: Wait for 30 seconds
#
#   kubectl wait \
#     --for=condition=Ready \
#     pod/nginx \
#     --timeout=30s
#
#
# Example 2: Wait for 2 minutes
#
#   kubectl wait \
#     --for=condition=Ready \
#     pod/nginx \
#     --timeout=2m
#
#
# Example 3: Wait for 5 minutes
#
#   kubectl wait \
#     --for=condition=Available \
#     deployment/nginx \
#     --timeout=5m
#
#
# Example 4: Check once without waiting
#
#   kubectl wait \
#     --for=condition=Ready \
#     pod/nginx \
#     --timeout=0s
#
# A zero timeout means:
#
#   Check the condition once and do not wait.
#
#
# Example 5: Negative timeout
#
#   kubectl wait \
#     --for=condition=Ready \
#     pod/nginx \
#     --timeout=-1s
#
# A negative timeout means wait for a week.
#
# IMPORTANT:
#
#   A timeout does not cause Kubernetes to fix the resource.
#   It only stops kubectl from waiting after the specified duration.
#
#   If the timeout expires, investigate the resource:
#
#       kubectl describe pod nginx
#       kubectl get events
#       kubectl get pod nginx -o yaml


################################################################################
# 21. OUTPUT OPTIONS
################################################################################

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
# Example:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pod/nginx \
#     -o yaml
#
# Another example:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pod/nginx \
#     -o json
#
# IMPORTANT:
#   By default, kubectl wait prints a success message when the condition
#   is met.
#
#   Use -o when you want to change the output format.
#
#   Output formatting does not change which condition is being checked.


################################################################################
# 22. ALLOW MISSING TEMPLATE KEYS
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
# Applies only to Go-template and JSONPath output formats.
#
# If true:
#   Missing template keys are ignored.
#
# If false:
#   Missing template keys can cause template processing to fail.
#
# Example:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pod/nginx \
#     -o go-template \
#     --template='{{.status.phase}}' \
#     --allow-missing-template-keys=false
#
# IMPORTANT:
#   This controls template output behavior.
#   It does not change the condition being waited for.


################################################################################
# 23. SHOW MANAGED FIELDS
################################################################################

#------------------------------------------------------------------------------
# --show-managed-fields
#------------------------------------------------------------------------------

# Description:
#   Includes managedFields when printing objects in JSON or YAML format.
#
# Example:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pod/nginx \
#     -o yaml \
#     --show-managed-fields
#
# managedFields can show which manager owns particular fields.
#
# Useful when troubleshooting field ownership.
#
# IMPORTANT:
#   This is an output option.
#   It does not change the resource or its conditions.


################################################################################
# 24. TEMPLATE OPTION
################################################################################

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
# Example:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pod/nginx \
#     -o go-template \
#     --template='{{.metadata.name}}'
#
# Another example:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pod/nginx \
#     -o go-template \
#     --template='{{.status.phase}}'
#
# Template file example:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pod/nginx \
#     -o go-template-file \
#     --template=pod-template.txt
#
# Go templates allow you to extract and format fields from the object.
#
# IMPORTANT:
#   --template controls output formatting.
#   It does not define the condition to wait for.


################################################################################
# 25. HELP OPTION
################################################################################

#------------------------------------------------------------------------------
# -h, --help
#------------------------------------------------------------------------------

# Description:
#   Displays help information for kubectl wait.
#
# Example:
#
#   kubectl wait --help


################################################################################
# 26. PRACTICAL SCENARIO: DEPLOY AN APPLICATION AND WAIT FOR READINESS
################################################################################

# Scenario:
#
#   You want to deploy nginx and wait until it is ready before
#   continuing with the next script step.
#
# Step 1: Create the Deployment.
#
#   kubectl create deployment nginx --image=nginx
#
# Step 2: Wait until the Deployment is Available.
#
#   kubectl wait \
#     --for=condition=Available \
#     deployment/nginx \
#     --timeout=120s
#
# Step 3: Check the Deployment.
#
#   kubectl get deployment nginx
#
# Step 4: Check its Pods.
#
#   kubectl get pods -l app=nginx
#
# Step 5: Check rollout completion if needed.
#
#   kubectl rollout status deployment/nginx
#
# This is useful in deployment automation and CI/CD pipelines.


################################################################################
# 27. PRACTICAL SCENARIO: WAIT FOR MULTIPLE APPLICATIONS
################################################################################

# Scenario:
#
#   Your application has:
#
#       frontend Deployment
#       backend Deployment
#       redis Deployment
#
# You want all three Deployments to become Available.
#
# Example:
#
#   kubectl wait \
#     --for=condition=Available \
#     deployment/frontend \
#     deployment/backend \
#     deployment/redis \
#     --timeout=180s
#
# The command waits until all three Deployments report Available=True.
#
# If one Deployment does not become Available before the timeout,
# the wait operation fails.
#
# Investigate:
#
#   kubectl get deployments
#   kubectl get pods
#   kubectl get events


################################################################################
# 28. PRACTICAL SCENARIO: WAIT FOR A POD TO BE DELETED
################################################################################

# Scenario:
#
#   You need to delete an old Pod and wait until it is completely gone.
#
# Step 1: Delete the Pod.
#
#   kubectl delete pod old-pod
#
# Step 2: Wait for deletion.
#
#   kubectl wait \
#     --for=delete \
#     pod/old-pod \
#     --timeout=60s
#
# Step 3: Verify.
#
#   kubectl get pod old-pod
#
# Expected:
#
#   Error from server (NotFound)
#
# IMPORTANT:
#   If a Deployment, ReplicaSet, or StatefulSet manages the Pod,
#   its controller may create another Pod to replace the deleted one.
#
#   Waiting for the old Pod to disappear does not mean the workload
#   has stopped permanently.


################################################################################
# 29. PRACTICAL SCENARIO: WAIT FOR A SERVICE LOAD BALANCER
################################################################################

# Scenario:
#
#   You created a LoadBalancer Service and need to wait for an
#   external address.
#
# Step 1: Create the Service.
#
#   kubectl expose deployment nginx \
#     --port=80 \
#     --type=LoadBalancer
#
# Step 2: Wait for ingress information.
#
#   kubectl wait \
#     --for=jsonpath='{.status.loadBalancer.ingress}' \
#     service/nginx \
#     --timeout=5m
#
# Step 3: Display the assigned address.
#
#   kubectl get service nginx
#
# IMPORTANT:
#   This requires a cluster environment that provisions external
#   load balancers.
#
#   In a local cluster, the Service may never receive an ingress
#   address unless a suitable load balancer implementation is installed.


################################################################################
# 30. PRACTICAL SCENARIO: USE WAIT IN A SHELL SCRIPT
################################################################################

# Scenario:
#
#   A deployment script should continue only after nginx becomes Ready.
#
# Example script:
#
#   #!/bin/bash
#
#   set -e
#
#   echo "Creating nginx Deployment..."
#
#   kubectl create deployment nginx --image=nginx
#
#   echo "Waiting for Deployment availability..."
#
#   kubectl wait \
#     --for=condition=Available \
#     deployment/nginx \
#     --timeout=120s
#
#   echo "Deployment is available!"
#
#   echo "Continuing with the next deployment step..."
#
# Explanation:
#
#   set -e:
#       Stops the script when a command fails.
#
#   kubectl create deployment:
#       Creates the Deployment.
#
#   kubectl wait:
#       Waits until the Deployment is Available.
#
#   echo:
#       Prints a message after successful completion.
#
# IMPORTANT:
#   If kubectl wait times out or fails, set -e stops the script.
#   This prevents later steps from running as if the Deployment
#   were successfully available.


################################################################################
# 31. PRACTICAL SCENARIO: WAIT FOR READY OR HANDLE FAILURE
################################################################################

# The documentation includes an example that repeatedly checks
# whether a Pod becomes Ready or whether ContainersReady becomes False.
#
# Example:
#
#   until kubectl wait pod/busybox1 \
#       --for=condition=Ready \
#       --timeout=1s 2>/dev/null \
#     || kubectl wait pod/busybox1 \
#       --for=condition=ContainersReady=False \
#       --timeout=1s 2>/dev/null
#   do
#       echo "Checking conditions..."
#       sleep 1
#   done
#
# Explanation:
#
#   until:
#       Repeats the loop until its condition succeeds.
#
#   First kubectl wait:
#       Checks whether Ready=True.
#
#   Second kubectl wait:
#       Checks whether ContainersReady=False.
#
#   ||:
#       The second check runs if the first check fails.
#
#   2>/dev/null:
#       Hides error output.
#
#   sleep 1:
#       Waits one second before trying again.
#
# IMPORTANT:
#
#   This is an illustrative polling pattern, not a complete production
#   health-check strategy.
#
#   A Pod can be NotReady for reasons other than ContainersReady=False.
#   For example, a readiness probe may fail.
#
#   Also, this loop has no overall time limit.
#   Add an outer timeout or a maximum retry count in production scripts.
#
#   A failed wait can mean either the condition was not met yet or
#   another error occurred. Do not blindly treat every failure as
#   a normal "still waiting" result.


################################################################################
# 32. IMPORTANT DIFFERENCE: CONDITION VS JSONPATH VS CREATE/DELETE
################################################################################

# kubectl wait supports three main types of waiting.
#
#
# A. CONDITION
#
#   Waits for a named status condition to have a particular value.
#
# Example:
#
#   kubectl wait --for=condition=Ready pod/nginx
#
# Use when:
#
#   You want to wait for Pod readiness or Deployment availability.
#
#
# B. JSONPATH
#
#   Waits until a JSONPath expression has a specified value or
#   produces a non-empty result when no expected value is supplied.
#
# Example:
#
#   kubectl wait \
#     --for=jsonpath='{.status.phase}'=Running \
#     pod/nginx
#
# Use when:
#
#   You want to monitor a particular field in the resource.
#
#
# C. CREATE OR DELETE
#
#   Waits for a resource to exist or disappear.
#
# Examples:
#
#   kubectl wait --for=create pod/nginx
#
#   kubectl wait --for=delete pod/nginx
#
# Use when:
#
#   You need to coordinate resource creation or deletion in scripts.


################################################################################
# 33. COMMON ERRORS AND TROUBLESHOOTING
################################################################################

#------------------------------------------------------------------------------
# Error 1: Timeout exceeded
#------------------------------------------------------------------------------

# Possible meaning:
#
#   The requested condition was not satisfied within the timeout.
#
# Example:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pod/nginx \
#     --timeout=30s
#
# If the Pod is still Pending or NotReady after 30 seconds,
# the command may time out.
#
# Investigate:
#
#   kubectl get pod nginx -o wide
#
#   kubectl describe pod nginx
#
#   kubectl logs nginx
#
#   kubectl get events --sort-by=.metadata.creationTimestamp
#
# Common causes:
#
#   - ImagePullBackOff.
#   - ErrImagePull.
#   - CrashLoopBackOff.
#   - FailedScheduling.
#   - Readiness probe failure.
#   - Insufficient CPU or memory.
#   - Missing configuration or Secret.


#------------------------------------------------------------------------------
# Error 2: Condition not found
#------------------------------------------------------------------------------

# Possible cause:
#
#   The requested condition is not available on that resource.
#
# Example:
#
#   kubectl wait --for=condition=Ready service/nginx
#
# A normal Service does not expose the same Ready condition as a Pod.
#
# Check the resource status:
#
#   kubectl get service nginx -o yaml
#
# Use a condition supported by that resource, or use JSONPath:
#
#   kubectl wait \
#     --for=jsonpath='{.status.loadBalancer.ingress}' \
#     service/nginx


#------------------------------------------------------------------------------
# Error 3: Resource not found
#------------------------------------------------------------------------------

# Possible cause:
#
#   The resource name or namespace is incorrect.
#
# Check:
#
#   kubectl get pods
#
# Check all namespaces:
#
#   kubectl get pods -A
#
# Specify the correct namespace:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pod/nginx \
#     -n production


#------------------------------------------------------------------------------
# Error 4: JSONPath expression does not match
#------------------------------------------------------------------------------

# Possible cause:
#
#   The JSONPath expression is incorrect or the field is absent.
#
# Inspect the resource:
#
#   kubectl get pod nginx -o json
#
# Check the exact field path before using it with kubectl wait.
#
# Example:
#
#   kubectl wait \
#     --for=jsonpath='{.status.phase}'=Running \
#     pod/nginx
#
# JSONPath field names and nesting must match the actual resource structure.


#------------------------------------------------------------------------------
# Error 5: Waiting for every resource takes too long
#------------------------------------------------------------------------------

# Possible cause:
#
#   You selected many resources using --all, -A, or a broad label selector.
#
# Check which resources are selected:
#
#   kubectl get pods -A -l app=nginx
#
# Narrow the selector:
#
#   kubectl wait \
#     --for=condition=Ready \
#     pods \
#     -n production \
#     -l app=nginx \
#     --timeout=120s


################################################################################
# 34. RELATED KUBECTL COMMANDS
################################################################################

# Get Pods:
#
#   kubectl get pods
#
# Describe a Pod:
#
#   kubectl describe pod nginx
#
# View Pod YAML:
#
#   kubectl get pod nginx -o yaml
#
# View Pod events:
#
#   kubectl get events
#
# View Pod logs:
#
#   kubectl logs nginx
#
# Create a Deployment:
#
#   kubectl create deployment nginx --image=nginx
#
# Wait for Pod readiness:
#
#   kubectl wait --for=condition=Ready pod/nginx
#
# Wait for Deployment availability:
#
#   kubectl wait --for=condition=Available deployment/nginx
#
# Wait for Deployment rollout:
#
#   kubectl rollout status deployment/nginx
#
# Delete a Pod:
#
#   kubectl delete pod nginx
#
# Wait for Pod deletion:
#
#   kubectl wait --for=delete pod/nginx
#
# Check whether a resource exists:
#
#   kubectl get pod nginx
#
# Check permissions:
#
#   kubectl auth can-i get pods


################################################################################
# 35. IMPORTANT THINGS TO REMEMBER
################################################################################

# 1. kubectl wait waits for a condition or resource state.
#
# 2. It does not create, update, or delete resources.
#
# 3. --for=condition=Ready waits for Ready=True by default.
#
# 4. Use condition=Ready=false to wait for Ready=False.
#
# 5. Use --for=jsonpath to wait for a specific resource field value.
#
# 6. Use --for=create to wait until a resource exists.
#
# 7. Use --for=delete to wait until a resource disappears.
#
# 8. Multiple --for conditions are AND'ed together.
#
# 9. If --for=create is specified, creation is always waited for first.
#
# 10. Use --all to select all resources of a particular type in a namespace.
#
# 11. Use -A to select resources across all namespaces.
#
# 12. Use -l to filter resources by labels.
#
# 13. Use --field-selector to filter resources by supported fields.
#
# 14. Use -f to identify resources from manifest files.
#
# 15. The default timeout is 30 seconds.
#
# 16. --timeout=0s checks once without waiting.
#
# 17. A negative timeout waits for a week.
#
# 18. Running does not necessarily mean Ready.
#
# 19. Deployment Available=True is not exactly the same as rollout completion.
#
# 20. Use kubectl rollout status when you specifically need to wait for
#     a Deployment rollout to finish.
#
# 21. If a wait times out, inspect the resource, events, logs, and conditions.
#
# 22. In automation, handle timeout and command failures explicitly.


################################################################################
# END OF KUBECTL WAIT GUIDE
################################################################################
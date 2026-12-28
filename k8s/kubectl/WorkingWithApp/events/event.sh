#!/bin/bash

# =============================================================================
# KUBECTL EVENTS
# =============================================================================
#
# PURPOSE:
#   Display Kubernetes events from the cluster.
#
#   Events are records of important activities that happen to Kubernetes
#   resources, such as Pods, Nodes, Deployments, and other objects.
#
#   They help you understand what happened to a resource and why.
#
#   Common examples:
#
#     Scheduled
#         A Pod was assigned to a Node.
#
#     Pulling
#         Kubernetes started downloading a container image.
#
#     Pulled
#         The container image was downloaded successfully.
#
#     Created
#         A container was created.
#
#     Started
#         A container was started.
#
#     BackOff
#         Kubernetes is delaying another attempt after a failure.
#
#     FailedScheduling
#         The scheduler could not find a suitable Node for a Pod.
#
#     Unhealthy
#         A health check failed.
#
#     Killing
#         Kubernetes is stopping a container.
#
# IMPORTANT:
#   Events are useful for troubleshooting, but they are not application logs.
#   They describe Kubernetes activities and resource conditions.
#
# =============================================================================
# 1. BASIC SYNTAX
# =============================================================================
#
# Syntax:
#
#   kubectl events
#     [(-o|--output=)FORMAT]
#     [--for TYPE/NAME]
#     [--watch]
#     [--types=Normal,Warning]
#
# Explanation:
#
#   kubectl
#       Kubernetes command-line tool.
#
#   events
#       Displays Kubernetes events.
#
#   -o / --output
#       Specifies the output format.
#
#   --for
#       Filters events associated with a specific resource.
#
#   --watch
#       Continues watching for new events after displaying existing events.
#
#   --types
#       Filters events by event type, such as Normal or Warning.
#
# Example:
#
#   kubectl events
#
#       Displays recent events in the current namespace.
#
# =============================================================================
# 2. UNDERSTANDING KUBERNETES EVENTS
# =============================================================================
#
# Example output:
#
#   LAST SEEN   TYPE      REASON              OBJECT             MESSAGE
#   10s         Normal    Scheduled           pod/web-app        Successfully assigned...
#   8s          Normal    Pulling             pod/web-app        Pulling image...
#   5s          Normal    Pulled              pod/web-app        Successfully pulled image...
#   4s          Normal    Created             pod/web-app        Created container...
#   3s          Normal    Started             pod/web-app        Started container...
#
# Column explanations:
#
#   LAST SEEN
#       How recently the event was observed or recorded.
#
#       This is useful for identifying recent activity.
#
#   TYPE
#       Event classification.
#
#       Common values:
#
#         Normal
#             An ordinary Kubernetes activity or successful operation.
#
#         Warning
#             An unusual condition or problem that may require investigation.
#
#   REASON
#       Short explanation of why the event was generated.
#
#       Examples:
#
#         Scheduled
#         FailedScheduling
#         Pulling
#         Pulled
#         BackOff
#         Unhealthy
#
#   OBJECT
#       The Kubernetes resource associated with the event.
#
#       Examples:
#
#         pod/web-app
#         node/worker-01
#         deployment/backend
#
#   MESSAGE
#       Human-readable description of what happened.
#
# IMPORTANT:
#   Event reasons and messages depend on the Kubernetes component that
#   generated the event.
#
# =============================================================================
# 3. DISPLAY EVENTS IN THE CURRENT NAMESPACE
# =============================================================================
#
# Command:
#
#   kubectl events
#
# Explanation:
#
#   Displays events in the namespace selected by the current kubectl context.
#
#   If the current namespace is default, it displays events from default.
#
# Check your current namespace:
#
#   kubectl config view --minify --output 'jsonpath={..namespace}'
#
# If no namespace is explicitly configured, kubectl generally uses default.
#
# Practical scenario:
#
#   You create a Pod but it remains in Pending state.
#
#   Run:
#
#     kubectl events
#
#   Look for events such as:
#
#     FailedScheduling
#
#   The message may explain that the cluster does not have enough CPU,
#   memory, or suitable Nodes to schedule the Pod.
#
# =============================================================================
# 4. DISPLAY EVENTS ACROSS ALL NAMESPACES
# =============================================================================
#
# OPTION:
#
#   -A, --all-namespaces
#
# Explanation:
#
#   Displays events from every namespace in the cluster.
#
# Example:
#
#   kubectl events -A
#
# Long form:
#
#   kubectl events --all-namespaces
#
# Example output:
#
#   NAMESPACE     LAST SEEN   TYPE      REASON             OBJECT
#   default       10s         Normal    Scheduled          pod/nginx
#   production    20s         Warning   BackOff            pod/backend
#   monitoring    30s         Normal    Started            pod/prometheus
#
# Practical scenario:
#
#   Your cluster has several namespaces:
#
#     default
#     production
#     development
#     monitoring
#
#   You want to investigate events across the entire cluster.
#
#   Run:
#
#     kubectl events -A
#
# IMPORTANT:
#
#   -A ignores the namespace in your current context.
#   It also takes precedence over a namespace specified using -n.
#
# =============================================================================
# 5. FILTER EVENTS FOR A SPECIFIC RESOURCE
# =============================================================================
#
# OPTION:
#
#   --for string
#
# Explanation:
#
#   Displays only events associated with the specified Kubernetes resource.
#
#   Syntax:
#
#     --for TYPE/NAME
#
#   TYPE is the resource type.
#   NAME is the resource name.
#
# Example 1: Events for a Pod
#
#   kubectl events --for pod/web-app
#
# Explanation:
#
#   Displays events associated with the Pod named web-app.
#
# Example 2: Events for a Deployment
#
#   kubectl events --for deployment/backend
#
# Explanation:
#
#   Displays events associated with the backend Deployment.
#
# Example 3: Events for a Node
#
#   kubectl events --for node/worker-01
#
# Explanation:
#
#   Displays events associated with worker-01.
#
# Example 4: Events for a Service
#
#   kubectl events --for service/my-service
#
# Explanation:
#
#   Displays events associated with my-service.
#
# Practical scenario:
#
#   Your Pod named payment-api is failing.
#
#   Instead of reading every event in the namespace, filter the events:
#
#     kubectl events --for pod/payment-api
#
# IMPORTANT:
#
#   Use the correct resource type and resource name.
#   The resource must be identifiable in the namespace being queried.
#
# =============================================================================
# 6. WATCH EVENTS CONTINUOUSLY
# =============================================================================
#
# OPTION:
#
#   -w, --watch
#
# Explanation:
#
#   Displays the requested events and then continues watching for new events.
#
# Example:
#
#   kubectl events --watch
#
# Explanation:
#
#   1. Displays the events currently available.
#   2. Waits for new events.
#   3. Displays new events as they arrive.
#
# Watch events across all namespaces:
#
#   kubectl events -A --watch
#
# Watch events for a specific Pod:
#
#   kubectl events --for pod/web-app --watch
#
# Practical scenario:
#
#   You are troubleshooting a Pod that repeatedly fails to start.
#   You want to observe new Kubernetes events as they happen.
#
#   Run:
#
#     kubectl events --for pod/web-app --watch
#
#   You can observe activities such as:
#
#     Pulling
#     Pulled
#     Created
#     Started
#     BackOff
#
# Stop watching:
#
#   Press Ctrl+C.
#
# IMPORTANT:
#
#   Ctrl+C stops the kubectl watch command.
#   It does not stop or delete the Kubernetes resource.
#
# =============================================================================
# 7. FILTER EVENTS BY TYPE
# =============================================================================
#
# OPTION:
#
#   --types strings
#
# Explanation:
#
#   Displays only events belonging to the specified event types.
#
# Common event types:
#
#   Normal
#       Represents ordinary or successful Kubernetes activities.
#
#   Warning
#       Represents unusual conditions or problems that may need attention.
#
# Example 1: Display only Warning events
#
#   kubectl events --types=Warning
#
# Explanation:
#
#   Displays only Warning events in the current namespace.
#
# Practical scenario:
#
#   You want to focus on problems rather than normal Kubernetes activity.
#
#   Run:
#
#     kubectl events --types=Warning
#
# Example 2: Display only Normal events
#
#   kubectl events --types=Normal
#
# Explanation:
#
#   Displays only Normal events.
#
# Example 3: Display both Warning and Normal events
#
#   kubectl events --types=Warning,Normal
#
# Explanation:
#
#   Displays events of both specified types.
#
# Across all namespaces:
#
#   kubectl events -A --types=Warning
#
# Watch only Warning events:
#
#   kubectl events --types=Warning --watch
#
# IMPORTANT:
#
#   Event type is different from event reason.
#
#   TYPE:
#       Warning
#
#   REASON:
#       FailedScheduling
#
#   A Warning event can have a reason such as FailedScheduling.
#
# =============================================================================
# 8. CHANGE THE OUTPUT FORMAT
# =============================================================================
#
# OPTION:
#
#   -o, --output string
#
# Explanation:
#
#   Specifies how Kubernetes events should be displayed.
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
# Example 1: JSON output
#
#   kubectl events -o json
#
# Explanation:
#
#   Displays event information in JSON format.
#
# Example 2: YAML output
#
#   kubectl events -o yaml
#
# Explanation:
#
#   Displays event information in YAML format.
#
# Example 3: Short form
#
#   kubectl events -oyaml
#
# Explanation:
#
#   Equivalent to:
#
#     kubectl events -o yaml
#
# Example 4: Name output
#
#   kubectl events -o name
#
# Explanation:
#
#   Prints resource names in the name output format.
#
# Example 5: Go template output
#
#   kubectl events -o go-template \
#     --template='{{range .items}}{{.reason}}{{"\n"}}{{end}}'
#
# Explanation:
#
#   Uses a Go template to print event reasons.
#
# IMPORTANT:
#
#   The exact object structure available to a template depends on the
#   output data returned by the command.
#
#   JSON and YAML are useful when you need the complete structured
#   event information.
#
# =============================================================================
# 9. HIDE OUTPUT HEADERS
# =============================================================================
#
# OPTION:
#
#   --no-headers
#
# Explanation:
#
#   Removes column headings when using the default output format.
#
# Without this option:
#
#   kubectl events
#
# Example output:
#
#   LAST SEEN   TYPE      REASON       OBJECT
#   10s         Normal    Scheduled    pod/web-app
#
# With this option:
#
#   kubectl events --no-headers
#
# Example output:
#
#   10s         Normal    Scheduled    pod/web-app
#
# Practical use:
#
#   Useful when processing the default table output with shell scripts
#   or other command-line tools.
#
# IMPORTANT:
#
#   The documentation specifies this option for the default output format.
#
# =============================================================================
# 10. CONTROL CHUNK SIZE
# =============================================================================
#
# OPTION:
#
#   --chunk-size int
#
# Default:
#
#   500
#
# Explanation:
#
#   Controls how many objects are returned in each API list chunk.
#
#   It is useful when retrieving large numbers of events.
#
# Default behavior:
#
#   kubectl events
#
#   Uses a chunk size of 500.
#
# Example 1: Use a smaller chunk size
#
#   kubectl events --chunk-size=100
#
# Explanation:
#
#   Requests event lists in chunks of up to 100 objects.
#
# Example 2: Use a larger chunk size
#
#   kubectl events --chunk-size=1000
#
# Explanation:
#
#   Requests event lists in chunks of up to 1000 objects.
#
# Example 3: Disable chunking
#
#   kubectl events --chunk-size=0
#
# Explanation:
#
#   Disables chunking and requests the list without splitting it into
#   multiple chunks.
#
# Practical scenario:
#
#   Your cluster generates a large number of events.
#   You want to control how event lists are retrieved.
#
#   Run:
#
#     kubectl events -A --chunk-size=100
#
# IMPORTANT:
#
#   Chunk size affects how list results are retrieved.
#   It does not control how many events Kubernetes retains.
#
# =============================================================================
# 11. ALLOW MISSING TEMPLATE KEYS
# =============================================================================
#
# OPTION:
#
#   --allow-missing-template-keys
#
# Default:
#
#   true
#
# Explanation:
#
#   Controls whether missing fields or map keys in templates are ignored.
#
#   This option applies only to Go template and JSONPath output formats.
#
# Example:
#
#   kubectl events -o go-template \
#     --allow-missing-template-keys=true \
#     --template='{{.items}}'
#
# Set to false:
#
#   kubectl events -o go-template \
#     --allow-missing-template-keys=false \
#     --template='{{.items}}'
#
# IMPORTANT:
#
#   This option does not control whether Kubernetes events are missing.
#   It controls how missing fields are handled while rendering templates.
#
# =============================================================================
# 12. DISPLAY MANAGED FIELDS
# =============================================================================
#
# OPTION:
#
#   --show-managed-fields
#
# Explanation:
#
#   Includes managedFields metadata when printing objects in JSON or
#   YAML format.
#
# Example:
#
#   kubectl events -o yaml --show-managed-fields
#
# Explanation:
#
#   Displays event objects with managedFields metadata when available.
#
# What are managedFields?
#
#   Kubernetes records field-management information to track which
#   manager owns or manages particular fields.
#
# IMPORTANT:
#
#   managedFields is metadata about resource field ownership.
#   It is not the actual event message or reason.
#
# =============================================================================
# 13. TEMPLATE OPTION
# =============================================================================
#
# OPTION:
#
#   --template string
#
# Explanation:
#
#   Specifies a template string or path to a template file.
#
#   It is used with:
#
#     -o=go-template
#     -o=go-template-file
#
# Example:
#
#   kubectl events \
#     -o=go-template \
#     --template='{{range .items}}{{.reason}}{{"\n"}}{{end}}'
#
# Explanation:
#
#   Prints the reason field for each event.
#
# Practical scenario:
#
#   You want to extract only specific information from event output
#   rather than displaying the complete object.
#
# IMPORTANT:
#
#   Templates use Go text/template syntax.
#
# =============================================================================
# 14. HELP OPTION
# =============================================================================
#
# OPTION:
#
#   -h, --help
#
# Explanation:
#
#   Displays help information for kubectl events.
#
# Example:
#
#   kubectl events --help
#
# =============================================================================
# 15. PRACTICAL SCENARIO: TROUBLESHOOT A POD IN PENDING STATE
# =============================================================================
#
# Scenario:
#
#   You create a Pod, but it remains in Pending state.
#
# Step 1: Check the Pod.
#
#   kubectl get pod web-app
#
# Step 2: Display events for that Pod.
#
#   kubectl events --for pod/web-app
#
# Step 3: Look for Warning events.
#
#   kubectl events --for pod/web-app --types=Warning
#
# Possible event:
#
#   TYPE       REASON              MESSAGE
#   Warning    FailedScheduling    0/3 nodes are available...
#
# Possible explanations:
#
#   - Insufficient CPU.
#   - Insufficient memory.
#   - Node selector does not match available Nodes.
#   - Pod affinity or anti-affinity requirements cannot be satisfied.
#   - Nodes have taints that the Pod does not tolerate.
#
# Step 4: Describe the Pod for more information.
#
#   kubectl describe pod web-app
#
# Step 5: Inspect Nodes if scheduling is the problem.
#
#   kubectl get nodes
#
#   kubectl describe nodes
#
# =============================================================================
# 16. PRACTICAL SCENARIO: TROUBLESHOOT IMAGEPULLBACKOFF
# =============================================================================
#
# Scenario:
#
#   A Pod is not starting because Kubernetes cannot download its image.
#
# Step 1: Check Pod status.
#
#   kubectl get pods
#
# Step 2: Display events for the Pod.
#
#   kubectl events --for pod/web-app
#
# Step 3: Filter Warning events.
#
#   kubectl events --for pod/web-app --types=Warning
#
# Possible reasons:
#
#   Failed
#       An operation failed.
#
#   ErrImagePull
#       Kubernetes could not pull the container image.
#
#   ImagePullBackOff
#       Kubernetes is delaying another image-pull attempt.
#
# Possible causes:
#
#   - Incorrect image name.
#   - Incorrect image tag.
#   - Private registry authentication failure.
#   - Registry connectivity problems.
#
# Step 4: Inspect the Pod.
#
#   kubectl describe pod web-app
#
# IMPORTANT:
#
#   Event reasons and messages can vary depending on the failure.
#
# =============================================================================
# 17. PRACTICAL SCENARIO: WATCH NEW EVENTS DURING DEPLOYMENT
# =============================================================================
#
# Scenario:
#
#   You are deploying a new application version and want to observe
#   Kubernetes activities.
#
# Step 1: Start watching events.
#
#   kubectl events --watch
#
# Step 2: In another terminal, update the Deployment.
#
#   kubectl set image deployment/backend \
#     app=backend:v2
#
# Step 3: Observe new events.
#
#   You may see activities related to:
#
#     - Pod creation.
#     - Scheduling.
#     - Image pulling.
#     - Container creation.
#     - Container startup.
#     - Health checks.
#
# Step 4: Check rollout status.
#
#   kubectl rollout status deployment/backend
#
# IMPORTANT:
#
#   Events help explain Kubernetes activities.
#   Use rollout status to determine whether the Deployment rollout
#   has completed successfully.
#
# =============================================================================
# 18. PRACTICAL SCENARIO: FIND WARNING EVENTS ACROSS THE CLUSTER
# =============================================================================
#
# Scenario:
#
#   You want to investigate problems across every namespace.
#
# Command:
#
#   kubectl events -A --types=Warning
#
# Explanation:
#
#   -A
#       Displays events across all namespaces.
#
#   --types=Warning
#       Displays only Warning events.
#
# Watch new Warning events:
#
#   kubectl events -A --types=Warning --watch
#
# Practical use:
#
#   This can help identify problems such as:
#
#     - FailedScheduling.
#     - FailedMount.
#     - ImagePullBackOff.
#     - BackOff.
#     - Unhealthy.
#
# =============================================================================
# 19. IMPORTANT DIFFERENCE: EVENTS VS LOGS
# =============================================================================
#
# EVENTS:
#
#   kubectl events
#
#   Displays Kubernetes activities and resource-related conditions.
#
#   Example:
#
#     Warning  FailedScheduling
#
#   This tells you that the scheduler could not schedule a Pod.
#
# LOGS:
#
#   kubectl logs POD_NAME
#
#   Displays output produced by an application container.
#
#   Example:
#
#     database connection failed
#
#   This tells you what the application reported.
#
# DESCRIBE:
#
#   kubectl describe pod POD_NAME
#
#   Displays detailed resource information, including conditions,
#   container information, and related events.
#
# Remember:
#
#   kubectl events   = What Kubernetes reported happening.
#
#   kubectl logs     = What the application/container printed.
#
#   kubectl describe = Detailed information about a Kubernetes resource.
#
# =============================================================================
# 20. IMPORTANT: EVENTS ARE NOT PERMANENT LOG STORAGE
# =============================================================================
#
# Kubernetes events are generally retained for a limited period.
#
# They are not intended to replace a permanent logging or monitoring system.
#
# Important points:
#
#   1. Older events may disappear after the cluster's event retention period.
#
#   2. Repeated events may be aggregated or updated rather than appearing
#      as completely separate records every time.
#
#   3. Events may be generated by different Kubernetes components.
#
#   4. Event messages are useful clues, but they do not always explain
#      the complete root cause.
#
#   5. Use centralized logging and monitoring when long-term history
#      is required.
#
# =============================================================================
# 21. QUICK COMMAND REFERENCE
# =============================================================================
#
# Display events in the current namespace:
#
#   kubectl events
#
# Display events across all namespaces:
#
#   kubectl events -A
#
# Display events for a specific Pod:
#
#   kubectl events --for pod/web-app
#
# Display events for a Deployment:
#
#   kubectl events --for deployment/backend
#
# Display only Warning events:
#
#   kubectl events --types=Warning
#
# Display only Normal events:
#
#   kubectl events --types=Normal
#
# Display Warning and Normal events:
#
#   kubectl events --types=Warning,Normal
#
# Watch events continuously:
#
#   kubectl events --watch
#
# Watch events for a specific Pod:
#
#   kubectl events --for pod/web-app --watch
#
# Watch Warning events across all namespaces:
#
#   kubectl events -A --types=Warning --watch
#
# Display events in YAML:
#
#   kubectl events -o yaml
#
# Display events in JSON:
#
#   kubectl events -o json
#
# Hide table headers:
#
#   kubectl events --no-headers
#
# Change list chunk size:
#
#   kubectl events --chunk-size=100
#
# Disable chunking:
#
#   kubectl events --chunk-size=0
#
# Include managed fields:
#
#   kubectl events -o yaml --show-managed-fields
#
# Display help:
#
#   kubectl events --help
#
# =============================================================================
# END OF KUBECTL EVENTS GUIDE
# =============================================================================
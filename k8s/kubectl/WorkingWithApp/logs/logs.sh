#!/bin/bash

###############################################################################
# KUBECTL LOGS
#
# PURPOSE:
# Display logs produced by containers running inside Kubernetes Pods.
#
# Logs help you investigate:
#   - Application errors
#   - Container crashes
#   - Failed application startup
#   - Database connection problems
#   - API request failures
#   - Application performance issues
#
# IMPORTANT:
# kubectl logs reads container logs.
# It does not display Kubernetes Events or application configuration.
###############################################################################


###############################################################################
# 1. BASIC SYNTAX
###############################################################################

# General syntax:
#
# kubectl logs [OPTIONS] POD
#
# Or:
#
# kubectl logs [OPTIONS] TYPE/NAME
#
# Specify a container:
#
# kubectl logs POD -c CONTAINER
#
# Examples of resource types:
#   pod
#   deployment
#   job
#
# If a Pod has only one container, the container name is optional.


###############################################################################
# 2. BASIC LOG COMMANDS
###############################################################################

# Display logs from a Pod named nginx.
kubectl logs nginx

# Display logs from a specific container in a Pod.
kubectl logs nginx -c nginx-container

# Display logs from a Deployment.
# Kubernetes selects a Pod belonging to the Deployment.
kubectl logs deployment/nginx

# Display logs from a Job.
kubectl logs job/hello

# Display logs from a specific container in a Deployment's Pod.
kubectl logs deployment/nginx -c nginx-container

# IMPORTANT:
# When you specify a Deployment, Job, or another supported resource,
# kubectl resolves the resource to a Pod to retrieve its logs.
#
# For workloads with multiple Pods, use --all-pods or a label selector
# when you need logs from multiple Pods.


###############################################################################
# 3. UNDERSTANDING PODS AND CONTAINERS
###############################################################################

# A Pod can contain one or multiple containers.
#
# Example:
#
# Pod: web-app
#
#   Container 1: frontend
#   Container 2: log-agent
#
# Display logs from the frontend container.
kubectl logs web-app -c frontend

# Display logs from the log-agent container.
kubectl logs web-app -c log-agent

# Display logs from every container in the Pod.
kubectl logs web-app --all-containers=true

# Find container names in a Pod.
kubectl get pod web-app -o jsonpath='{.spec.containers[*].name}'

# Display detailed information about the Pod.
kubectl describe pod web-app

# IMPORTANT:
# If a Pod has multiple containers, specify -c/--container
# unless you are requesting all containers.


###############################################################################
# 4. -c, --container
###############################################################################

# Specifies which container's logs should be displayed.
#
# Useful when a Pod contains multiple containers.
#
# Example:
# Pod: payment-app
# Containers:
#   payment-api
#   log-agent
#   metrics-agent

# Display logs from payment-api.
kubectl logs payment-app -c payment-api

# Display logs from log-agent.
kubectl logs payment-app -c log-agent

# Display logs from metrics-agent.
kubectl logs payment-app -c metrics-agent

# IMPORTANT:
# The container name must match a container inside the selected Pod.


###############################################################################
# 5. --all-containers
###############################################################################

# Displays logs from all containers in the selected Pod or Pods.
#
# Example: Display logs from all containers in one Pod.
kubectl logs nginx --all-containers=true

# Example: Display logs from all containers in Pods matching a selector.
kubectl logs -l app=nginx --all-containers=true

# Example: Follow logs from all containers in matching Pods.
kubectl logs -f -l app=nginx --all-containers=true

# Useful for applications that use sidecar containers.
#
# Example sidecar architecture:
#
#   Pod: web-app
#     - application container
#     - logging sidecar
#     - proxy sidecar
#
# This option helps you inspect logs from all three containers.


###############################################################################
# 6. -f, --follow
###############################################################################

# Streams logs continuously as new log lines are produced.
#
# Without -f:
#   Displays the available log output and exits.
#
# With -f:
#   Continues displaying new log lines.
#
# Example: Follow logs from nginx.
kubectl logs -f nginx

# Follow logs from a specific container.
kubectl logs -f nginx -c nginx-container

# Follow logs from a Deployment.
kubectl logs -f deployment/nginx

# Follow logs from all containers in a Pod.
kubectl logs -f nginx --all-containers=true

# Stop streaming:
# Press CTRL + C.

# Practical scenario:
# Your application is running, and you want to watch what happens
# when users send requests.
kubectl logs -f deployment/frontend

# IMPORTANT:
# Following logs does not restart the container.
# It only displays new log output as it becomes available.


###############################################################################
# 7. -p, --previous
###############################################################################

# Displays logs from the previous terminated instance of a container,
# if that previous instance still exists.
#
# Very useful when a container crashes and Kubernetes restarts it.
#
# Example:
kubectl logs -p nginx

# Specify a container.
kubectl logs -p -c ruby web-1

# Practical scenario:
#
# Your Pod shows:
#
#   NAME       READY   STATUS
#   backend    1/1     Running
#
# But the container restarted several times.
# The current container may be running normally, while the previous
# instance contains the error that caused the restart.
#
# Retrieve the previous instance's logs.
kubectl logs -p backend

# Check restart count.
kubectl get pod backend

# Get detailed restart information.
kubectl describe pod backend

# IMPORTANT:
# --previous does not mean logs from yesterday or the previous day.
# It means the previous terminated instance of that container.
#
# Previous logs may not be available if Kubernetes no longer has
# the previous container instance's logs.


###############################################################################
# 8. --all-pods
###############################################################################

# Retrieves logs from all Pods belonging to the specified resource.
#
# This is useful when a Deployment has multiple replicas.
#
# Example:
# Deployment nginx has 3 Pods:
#
#   nginx-abc
#   nginx-def
#   nginx-xyz
#
# Get logs from all Pods belonging to the Deployment.
kubectl logs deployment/nginx --all-pods=true

# Follow logs from all Pods.
kubectl logs deployment/nginx --all-pods=true -f

# The --all-pods option automatically enables log prefixes.
#
# Prefixes help identify which Pod and container produced each line.


###############################################################################
# 9. --prefix
###############################################################################

# Adds the source Pod name and container name to each log line.
#
# Useful when retrieving logs from multiple Pods or containers.
#
# Example:
kubectl logs nginx --prefix

# Example with all containers.
kubectl logs nginx --all-containers=true --prefix

# Example with a label selector.
kubectl logs -l app=nginx --all-containers=true --prefix

# Example output (illustrative):
#
# [nginx-pod-1/nginx] Server started
# [nginx-pod-2/nginx] Request received
# [nginx-pod-3/nginx] Connection established
#
# Without prefixes, it can be difficult to identify which Pod
# generated a particular log line.


###############################################################################
# 10. -l, --selector
###############################################################################

# Selects Pods using labels.
#
# Supported operators:
#   =       Equal to
#   ==      Equal to
#   !=      Not equal to
#   in      Value is in a set
#   notin   Value is not in a set
#
# Multiple label conditions use AND logic.


# Example: Get logs from Pods labeled app=nginx.
kubectl logs -l app=nginx

# Example: Get logs from all containers in matching Pods.
kubectl logs -l app=nginx --all-containers=true

# Example: Follow logs from matching Pods.
kubectl logs -f -l app=nginx --all-containers=true

# Example: Get logs from production Pods.
kubectl logs -l 'env=production'

# Example: Get logs from frontend Pods in production.
kubectl logs -l 'app=frontend,env=production'

# Example: Select Pods where environment is production or staging.
kubectl logs -l 'env in (production,staging)'

# Check Pod labels before using a selector.
kubectl get pods --show-labels

# IMPORTANT:
# A selector can match multiple Pods.
# When using -f with a selector, --max-log-requests controls
# the maximum number of concurrent log requests.


###############################################################################
# 11. --max-log-requests
###############################################################################

# Default: 5
#
# Specifies the maximum number of concurrent log requests when
# following logs using a label selector.
#
# Example:
# Follow logs from Pods labeled app=nginx.
kubectl logs -f -l app=nginx --max-log-requests=10

# Example: Allow up to 20 concurrent log requests.
kubectl logs -f -l app=backend --max-log-requests=20

# Practical scenario:
#
# Your application has 15 matching Pods.
# You want to follow logs from all of them.
#
# Increase the concurrent request limit if necessary.
kubectl logs -f -l app=frontend --max-log-requests=15

# IMPORTANT:
# This option is especially relevant when following logs from
# multiple Pods selected using labels.
#
# It controls concurrent log requests, not the number of log lines.


###############################################################################
# 12. --tail
###############################################################################

# Default: -1
#
# Controls how many recent log lines are displayed.
#
# Values:
#   -1 = Display all available log lines.
#    0 = Display no log lines.
#   20 = Display the last 20 lines.
#
# Example: Display the last 20 lines.
kubectl logs nginx --tail=20

# Display the last 50 lines.
kubectl logs nginx --tail=50

# Display the last 100 lines.
kubectl logs nginx --tail=100

# Display all available log lines.
kubectl logs nginx --tail=-1

# Follow logs while initially showing the last 20 lines.
kubectl logs -f nginx --tail=20

# IMPORTANT:
# When no selector is used, the default -1 displays all available lines.
# When a selector is used, the documented default is 10 lines.
#
# Use --tail when a container has generated a large amount of logs.


###############################################################################
# 13. --since
###############################################################################

# Displays only logs newer than a relative duration.
#
# Examples of duration:
#   5s  = Last 5 seconds
#   2m  = Last 2 minutes
#   1h  = Last 1 hour
#   3h  = Last 3 hours
#
# Default: All available logs.
#
# Example: Logs from the last hour.
kubectl logs nginx --since=1h

# Logs from the last 10 minutes.
kubectl logs nginx --since=10m

# Logs from the last 30 seconds.
kubectl logs nginx --since=30s

# Follow logs from the last 15 minutes onward.
kubectl logs -f nginx --since=15m

# Practical scenario:
# An application started failing recently.
# Retrieve logs from the last 30 minutes.
kubectl logs deployment/payment-api --since=30m


###############################################################################
# 14. --since-time
###############################################################################

# Displays logs after a specific date and time.
#
# The value must use RFC3339 date-time format.
#
# Example format:
# YYYY-MM-DDTHH:MM:SSZ
#
# Example: Logs after August 30, 2024, at 06:00:00 UTC.
kubectl logs nginx \
  --since-time=2024-08-30T06:00:00Z

# Example: Logs after a specific UTC time.
kubectl logs backend \
  --since-time=2026-12-28T08:00:00Z

# Include timestamps in the output too.
kubectl logs nginx \
  --since-time=2026-12-28T08:00:00Z \
  --timestamps=true

# IMPORTANT:
# --since and --since-time cannot be used together.
#
# Difference:
#
# --since=1h
#   Relative time: logs from the last hour.
#
# --since-time=2026-12-28T08:00:00Z
#   Absolute time: logs after the specified date and time.


###############################################################################
# 15. --timestamps
###############################################################################

# Includes timestamps on each log line.
#
# Useful for investigating:
#   - When an error occurred
#   - Application startup time
#   - Request timing
#   - Sequence of events
#
# Example:
kubectl logs nginx --timestamps=true

# Follow logs with timestamps.
kubectl logs -f nginx --timestamps=true

# Display timestamps from the last hour.
kubectl logs nginx --since=1h --timestamps=true

# Example output (illustrative):
#
# 2026-12-28T08:00:01.123456789Z Server started
# 2026-12-28T08:00:05.123456789Z Request received
# 2026-12-28T08:00:08.123456789Z Connection closed


###############################################################################
# 16. --limit-bytes
###############################################################################

# Limits the maximum number of log bytes returned.
#
# Default: No limit.
#
# Example: Return no more than 500 bytes.
kubectl logs nginx --limit-bytes=500

# Return no more than 1000 bytes.
kubectl logs nginx --limit-bytes=1000

# Combine with timestamps.
kubectl logs nginx --limit-bytes=1000 --timestamps=true

# IMPORTANT:
# This option limits bytes, not lines.
# A byte limit can cut off output partway through a log line.


###############################################################################
# 17. --pod-running-timeout
###############################################################################

# Default: 20s
#
# Specifies how long kubectl waits for at least one Pod to be running
# before retrieving logs.
#
# The duration must be greater than zero.
#
# Examples:
#   5s
#   20s
#   2m
#   3h
#
# Example: Wait up to 20 seconds for a Pod to start.
kubectl logs nginx --pod-running-timeout=20s

# Example: Wait up to 2 minutes.
kubectl logs deployment/nginx --pod-running-timeout=2m

# Practical scenario:
#
# You just created a Deployment and its Pod is still being scheduled.
# Allow kubectl some time to wait for a running Pod before requesting logs.
kubectl logs deployment/frontend --pod-running-timeout=60s

# IMPORTANT:
# Waiting for a Pod to be Running does not mean the application is Ready.
# A Running Pod can still have an application that is failing or not ready.


###############################################################################
# 18. --ignore-errors
###############################################################################

# Allows errors encountered while following logs to be non-fatal.
#
# Useful when streaming logs from multiple Pods or containers.
#
# Example:
kubectl logs nginx -f --ignore-errors=true

# Example with a selector.
kubectl logs -f -l app=nginx \
  --all-containers=true \
  --ignore-errors=true

# Practical scenario:
# You are following logs from multiple application Pods.
# One Pod may disappear or become unavailable while the log stream
# is running.
#
# This option allows the follow operation to continue despite errors.
#
# IMPORTANT:
# It does not fix the underlying Pod or container problem.
# It only changes how errors are handled while following logs.


###############################################################################
# 19. --insecure-skip-tls-verify-backend
###############################################################################

# Skips verification of the identity of the kubelet serving the logs.
#
# Normally, kubectl verifies the identity of the kubelet that provides
# the requested logs.
#
# This option can be useful if the kubelet serving certificate has expired.
#
# Example:
kubectl logs nginx --insecure-skip-tls-verify-backend

# SECURITY WARNING:
# Skipping certificate verification reduces security.
#
# In theory, an attacker could provide invalid or misleading log content.
#
# Do not use this option as a normal troubleshooting shortcut.
# Prefer fixing the kubelet serving certificate.
#
# Use only when you understand the security implications.


###############################################################################
# 20. -h, --help
###############################################################################

# Displays help for the logs command.
kubectl logs --help

# Shows command syntax, options, and examples.


###############################################################################
# 21. PRACTICAL TROUBLESHOOTING SCENARIOS
###############################################################################

# SCENARIO 1:
# A Pod is running, but the application is not responding.
#
# First, identify the Pod.
kubectl get pods

# Display its logs.
kubectl logs nginx

# Follow new log messages.
kubectl logs -f nginx


# SCENARIO 2:
# A container is repeatedly restarting.
#
# Check restart count and Pod status.
kubectl get pods

# Inspect Pod events and container details.
kubectl describe pod backend

# Get logs from the previous terminated container instance.
kubectl logs -p backend

# If the Pod has multiple containers, specify the container.
kubectl logs -p backend -c backend-container


# SCENARIO 3:
# A Pod has multiple containers and you do not know which one is failing.
#
# Display all container logs.
kubectl logs web-app --all-containers=true

# Add prefixes to identify the source of each line.
kubectl logs web-app --all-containers=true --prefix

# Inspect container names.
kubectl describe pod web-app


# SCENARIO 4:
# Your Deployment has multiple replicas and you want logs from all Pods.
#
# Display all Pod logs belonging to the Deployment.
kubectl logs deployment/frontend --all-pods=true

# Follow all Pod logs.
kubectl logs deployment/frontend --all-pods=true -f


# SCENARIO 5:
# You want to investigate errors from the last 10 minutes.
#
# Retrieve recent logs.
kubectl logs deployment/payment-api --since=10m

# Include timestamps.
kubectl logs deployment/payment-api \
  --since=10m \
  --timestamps=true


# SCENARIO 6:
# You want logs from every Pod with app=backend.
#
# Retrieve logs from matching Pods.
kubectl logs -l app=backend --all-containers=true

# Follow logs and identify their sources.
kubectl logs -f \
  -l app=backend \
  --all-containers=true \
  --prefix \
  --max-log-requests=10


# SCENARIO 7:
# A Job has failed and you want to inspect its container logs.
#
# Get Job details.
kubectl describe job hello

# Retrieve logs from the Job's Pod.
kubectl logs job/hello

# Find the Pods created by the Job.
kubectl get pods -l job-name=hello

# If necessary, retrieve logs from a specific Pod.
kubectl logs hello-xxxxx


###############################################################################
# 22. USEFUL COMMANDS TO USE WITH KUBECTL LOGS
###############################################################################

# List Pods.
kubectl get pods

# List Pods with their labels.
kubectl get pods --show-labels

# Get Pods in all namespaces.
kubectl get pods -A

# Describe a Pod.
kubectl describe pod nginx

# List containers in a Pod.
kubectl get pod nginx \
  -o jsonpath='{.spec.containers[*].name}'

# List init containers in a Pod.
kubectl get pod nginx \
  -o jsonpath='{.spec.initContainers[*].name}'

# Get logs from an init container.
kubectl logs nginx -c init-container-name

# Display restart counts.
kubectl get pods

# Watch Pod status.
kubectl get pods -w

# Display recent Kubernetes Events.
kubectl get events --sort-by=.metadata.creationTimestamp

# IMPORTANT:
# kubectl logs displays container log output.
# kubectl describe and kubectl get events help investigate
# Kubernetes scheduling, image-pull, and container lifecycle problems.


###############################################################################
# 23. IMPORTANT DIFFERENCES TO REMEMBER
###############################################################################

# kubectl logs nginx
#   Displays available logs and exits.
#
# kubectl logs -f nginx
#   Streams new log output continuously.
#
# kubectl logs -p nginx
#   Displays logs from the previous terminated container instance.
#
# kubectl logs nginx -c app
#   Displays logs from a specific container.
#
# kubectl logs nginx --all-containers=true
#   Displays logs from all containers in the selected Pod.
#
# kubectl logs deployment/nginx --all-pods=true
#   Displays logs from all Pods belonging to the Deployment.
#
# kubectl logs nginx --tail=20
#   Displays the last 20 log lines.
#
# kubectl logs nginx --since=1h
#   Displays logs from the last hour.
#
# kubectl logs nginx --timestamps=true
#   Includes timestamps in log output.
#
# kubectl logs nginx --prefix
#   Identifies the Pod and container for each log line.


###############################################################################
# 24. IMPORTANT LIMITATIONS AND NOTES
###############################################################################

# 1. kubectl logs retrieves logs made available by the container runtime
#    through the Kubernetes node.
#
# 2. Logs are not guaranteed to be retained forever.
#    Container rotation, Pod deletion, and node cleanup can affect availability.
#
# 3. --previous retrieves the previous terminated instance's logs only
#    when those logs are still available.
#
# 4. A Pod can be Running even if the application inside it is unhealthy.
#
# 5. For multiple containers, use -c or --all-containers.
#
# 6. For multiple Pods, use --all-pods or a label selector.
#
# 7. Use --prefix when collecting logs from multiple sources.
#
# 8. Use --since or --since-time to reduce unnecessary output.
#
# 9. Use --tail to limit the number of lines.
#
# 10. For long-term centralized logging, Kubernetes clusters commonly use
#     logging systems that collect and store logs outside individual Pods.
#
# 11. Be careful when sharing logs. They may contain passwords, tokens,
#     personal information, or other sensitive application data.


###############################################################################
# END OF KUBECTL LOGS GUIDE
###############################################################################
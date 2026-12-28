#!/bin/bash

###############################################################################
# KUBECTL EXEC
#
# PURPOSE:
# Execute a command inside a running container in a Kubernetes Pod.
#
# Common uses:
#   - Open a shell inside a container.
#   - Check files and directories.
#   - Test network connectivity.
#   - Inspect environment variables.
#   - Check application processes.
#   - Troubleshoot application problems.
#
# IMPORTANT:
# kubectl exec runs a command inside an existing container.
# It does not create a new Pod or restart the container.
###############################################################################


###############################################################################
# 1. BASIC SYNTAX
###############################################################################

# General syntax:
#
# kubectl exec POD -- COMMAND [ARGS...]
#
# With a specific container:
#
# kubectl exec POD -c CONTAINER -- COMMAND [ARGS...]
#
# You can also specify a supported resource:
#
# kubectl exec TYPE/NAME -- COMMAND [ARGS...]
#
# Examples of resource types:
#   pod
#   deployment (deploy)
#   service (svc)
#
# The double dash (--) separates kubectl options from the command
# that should run inside the container.


###############################################################################
# 2. BASIC EXEC EXAMPLES
###############################################################################

# Execute the date command inside Pod mypod.
kubectl exec mypod -- date

# Display the current working directory.
kubectl exec mypod -- pwd

# List files in the current directory.
kubectl exec mypod -- ls

# List files inside /usr.
kubectl exec mypod -- ls /usr

# Display the hostname from inside the container.
kubectl exec mypod -- hostname

# Display the current user.
kubectl exec mypod -- whoami

# Display environment variables.
kubectl exec mypod -- printenv

# IMPORTANT:
# The command must exist inside the container.
# Minimal container images may not include utilities such as bash,
# curl, ping, or even a full set of Linux commands.


###############################################################################
# 3. UNDERSTANDING THE DOUBLE DASH --
###############################################################################

# The double dash separates kubectl options from the command
# and arguments that should execute inside the container.
#
# Example:
kubectl exec mypod -- date

# Everything before -- is interpreted as kubectl arguments.
# Everything after -- is the remote command and its arguments.


# Example: Execute ls with its -t option.
kubectl exec mypod -- ls -t /usr

# Example: Execute ls with multiple options.
kubectl exec mypod -- ls -lah /var/log

# Example: Display the last 10 lines of a file.
kubectl exec mypod -- tail -n 10 /var/log/app.log

# IMPORTANT:
# Always use -- before the remote command.
#
# Without the separator, kubectl may interpret an option intended
# for the container command as one of its own options.


###############################################################################
# 4. -c, --container
###############################################################################

# Specifies which container inside the Pod should execute the command.
#
# If omitted:
#   1. kubectl checks the kubectl.kubernetes.io/default-container
#      annotation.
#   2. If that annotation is not present, the first container is selected.
#
# Example Pod:
#
#   Pod: mypod
#
#   Containers:
#     - frontend
#     - log-agent
#     - proxy


# Execute a command inside the frontend container.
kubectl exec mypod -c frontend -- date

# Execute a command inside the log-agent container.
kubectl exec mypod -c log-agent -- ls /var/log

# Execute a command inside the proxy container.
kubectl exec mypod -c proxy -- hostname

# Display container names in a Pod.
kubectl get pod mypod \
  -o jsonpath='{.spec.containers[*].name}'

# Display detailed Pod information.
kubectl describe pod mypod

# IMPORTANT:
# Always specify -c when you need to target a particular container
# in a multi-container Pod.


###############################################################################
# 5. -i, --stdin
###############################################################################

# Passes your terminal's standard input (stdin) to the container.
#
# Useful when:
#   - Running an interactive shell.
#   - Entering commands manually.
#   - Sending input to a program running inside the container.
#
# Example: Start an interactive shell.
kubectl exec -i mypod -- sh

# Example: Send input to a command.
kubectl exec -i mypod -- cat

# Type some text and press CTRL + D to finish the input.
#
# Example:
# kubectl exec -i mypod -- sh -c 'cat > /tmp/message.txt'
#
# Type your message, then press CTRL + D.
#
# IMPORTANT:
# -i passes input to the remote process.
# It does not automatically provide a full interactive terminal.
# For terminal behavior, use -t as well.


###############################################################################
# 6. -t, --tty
###############################################################################

# Allocates a TTY (terminal) for the remote process.
#
# Useful for interactive shell sessions.
#
# Example: Start an interactive shell with a terminal.
kubectl exec -i -t mypod -- sh

# Short form:
kubectl exec -it mypod -- sh

# If bash is installed, you can use bash.
kubectl exec -it mypod -- bash

# IMPORTANT:
# Some minimal containers do not have bash installed.
# In that case, use sh if available.
#
# -t requests a terminal.
# -i passes input to the remote process.
#
# For a normal interactive shell, -it is commonly used.


###############################################################################
# 7. OPEN A SHELL INSIDE A CONTAINER
###############################################################################

# Open sh inside a Pod.
kubectl exec -it mypod -- sh

# Open bash inside a Pod.
kubectl exec -it mypod -- bash

# Open bash as a login and interactive shell.
kubectl exec -it mypod -- bash -il

# Open a shell inside a specific container.
kubectl exec -it mypod -c frontend -- sh

# Open a shell inside a specific container using bash.
kubectl exec -it mypod -c frontend -- bash

# IMPORTANT:
# The shell must be installed in the container image.
#
# If you see an error such as:
#   exec: "bash": executable file not found
#
# Try:
kubectl exec -it mypod -- sh

# If neither shell exists, the container may be a minimal or distroless
# image. You may need an ephemeral debugging container using kubectl debug.


###############################################################################
# 8. EXECUTE COMMANDS IN A DEPLOYMENT
###############################################################################

# Execute date inside a Pod belonging to the Deployment.
kubectl exec deployment/mydeployment -- date

# Short resource name:
kubectl exec deploy/mydeployment -- date

# Execute a command inside a specific container.
kubectl exec deployment/mydeployment -c frontend -- hostname

# Open a shell in a Pod selected through the Deployment.
kubectl exec -it deployment/mydeployment -- sh

# IMPORTANT:
# A Deployment manages one or more Pods.
# kubectl resolves the Deployment to a Pod for the exec operation.
#
# If a Deployment has multiple replicas, do not assume that the selected
# Pod is a particular replica.
#
# If you need a specific Pod, first list the Pods:
kubectl get pods -l app=myapp

# Then execute directly inside the selected Pod:
kubectl exec -it myapp-abc123 -- sh


###############################################################################
# 9. EXECUTE COMMANDS IN A SERVICE
###############################################################################

# Execute date inside a Pod selected through a Service.
kubectl exec svc/myservice -- date

# Short form:
kubectl exec service/myservice -- date

# Execute a command in a specific container.
kubectl exec svc/myservice -c backend -- hostname

# IMPORTANT:
# A Service is not itself a container.
# kubectl resolves the Service to one of its backing Pods.
#
# If you need to choose a specific Pod, inspect the Service's endpoints
# or selectors and execute directly in the desired Pod.


###############################################################################
# 10. -f, --filename
###############################################################################

# Specifies a file identifying the resource to use for exec.
#
# Example:
kubectl exec -f pod.yaml -- date

# Example: Execute a command using a resource definition file.
kubectl exec -f deployment.yaml -- hostname

# IMPORTANT:
# The file identifies the Kubernetes resource.
# The resource must resolve to a Pod where a command can be executed.
#
# This option does not mean that kubectl runs a local shell script
# from the filename.


###############################################################################
# 11. --pod-running-timeout
###############################################################################

# Default: 1m0s
#
# Specifies how long kubectl waits for at least one Pod to be running
# before attempting the exec operation.
#
# Duration examples:
#   5s  = 5 seconds
#   30s = 30 seconds
#   1m  = 1 minute
#   2m  = 2 minutes
#   3h  = 3 hours
#
# The duration must be greater than zero.


# Example: Wait up to 1 minute.
kubectl exec mypod --pod-running-timeout=1m -- date

# Example: Wait up to 30 seconds.
kubectl exec mypod --pod-running-timeout=30s -- date

# Example: Wait longer for a Pod to start.
kubectl exec deployment/mydeployment \
  --pod-running-timeout=2m \
  -- date

# IMPORTANT:
# This option waits for a Pod to be Running.
# It does not guarantee that the application is Ready or healthy.


###############################################################################
# 12. -q, --quiet
###############################################################################

# Suppresses additional kubectl output so that only output from
# the remote session is printed.
#
# Example:
kubectl exec -q mypod -- date

# Example with a specific container.
kubectl exec -q mypod -c frontend -- hostname

# Example with an interactive shell.
kubectl exec -q -it mypod -- sh

# Useful when capturing command output in scripts.
#
# Example:
POD_DATE=$(kubectl exec -q mypod -- date)
echo "$POD_DATE"

# IMPORTANT:
# --quiet does not suppress output produced by the remote command.
# It suppresses additional kubectl output.


###############################################################################
# 13. EXECUTE COMMANDS WITH ARGUMENTS
###############################################################################

# Everything after -- is passed as the remote command and its arguments.


# Display files sorted by modification time.
kubectl exec mypod -- ls -t /usr

# Display files in long format.
kubectl exec mypod -- ls -l /var/log

# Display the last 20 lines of a log file.
kubectl exec mypod -- tail -n 20 /var/log/app.log

# Search for the word ERROR in a log file.
kubectl exec mypod -- grep ERROR /var/log/app.log

# Display disk usage.
kubectl exec mypod -- df -h

# Display memory information, if the image contains the file.
kubectl exec mypod -- cat /proc/meminfo

# IMPORTANT:
# Do not surround the remote command and its arguments with quotes
# unless that is how you would normally execute the command.
#
# Correct:
kubectl exec mypod -- ls -t /usr
#
# Usually incorrect:
kubectl exec mypod -- "ls -t /usr"
#
# The second form may try to execute a program literally named
# "ls -t /usr" instead of running ls with arguments.


###############################################################################
# 14. RUN A SHELL COMMAND USING sh -c
###############################################################################

# Use sh -c when you need shell features such as:
#   - Pipes
#   - Redirection
#   - Multiple commands
#   - Shell variables
#   - Command chaining


# Example: Run multiple commands.
kubectl exec mypod -- sh -c 'date; hostname; pwd'

# Example: List files and filter the output.
kubectl exec mypod -- sh -c 'ls -l /var/log | grep app'

# Example: Display an environment variable.
kubectl exec mypod -- sh -c 'echo "$HOSTNAME"'

# Example: Check whether a file exists.
kubectl exec mypod -- sh -c 'test -f /etc/hosts && echo "File exists"'

# Example: Display a file.
kubectl exec mypod -- sh -c 'cat /etc/hosts'

# IMPORTANT:
# The command after sh -c is interpreted by the shell inside the container.
# The container must have sh installed.
#
# Shell operators such as |, &&, and ; are not automatically interpreted
# when you execute a command directly without a shell.


###############################################################################
# 15. CHECK ENVIRONMENT VARIABLES
###############################################################################

# Display all environment variables.
kubectl exec mypod -- printenv

# Display a specific environment variable.
kubectl exec mypod -- printenv PATH

# Display the application environment variable.
kubectl exec mypod -- printenv APP_ENV

# Use sh to display multiple variables.
kubectl exec mypod -- sh -c 'echo "$APP_ENV"; echo "$HOSTNAME"'

# IMPORTANT:
# Environment variables may contain passwords, tokens, or other secrets.
# Avoid sharing the output publicly.


###############################################################################
# 16. CHECK NETWORK CONNECTIVITY
###############################################################################

# Check whether curl is installed.
kubectl exec mypod -- curl --version

# Test an application endpoint from inside the container.
kubectl exec mypod -- curl http://example.com

# Test a service inside the cluster.
kubectl exec mypod -- curl http://myservice

# Test a service using its namespace-qualified DNS name.
kubectl exec mypod -- curl http://myservice.my-namespace.svc.cluster.local

# Check DNS resolution if nslookup is installed.
kubectl exec mypod -- nslookup kubernetes.default

# IMPORTANT:
# These commands require the relevant utilities to exist in the image.
# Minimal images may not contain curl, nslookup, or ping.
#
# If network tools are missing, consider using a dedicated debugging
# Pod or an ephemeral debugging container.


###############################################################################
# 17. CHECK RUNNING PROCESSES
###############################################################################

# Display processes if ps is available.
kubectl exec mypod -- ps

# Display detailed process information.
kubectl exec mypod -- ps aux

# Display the current process information.
kubectl exec mypod -- cat /proc/1/status

# Display the command line of process 1.
kubectl exec mypod -- cat /proc/1/cmdline

# IMPORTANT:
# Available process utilities depend on the container image.
# Container process visibility can also depend on its namespaces
# and security configuration.


###############################################################################
# 18. PRACTICAL TROUBLESHOOTING SCENARIOS
###############################################################################

# SCENARIO 1:
# You want to check whether an application container is working.
#
# Step 1: Find the Pod.
kubectl get pods

# Step 2: Execute hostname.
kubectl exec mypod -- hostname

# Step 3: Check the current directory.
kubectl exec mypod -- pwd

# Step 4: Inspect application files.
kubectl exec mypod -- ls -lah /app


# SCENARIO 2:
# A Pod contains multiple containers.
# You need to inspect the backend container.
#
# Step 1: Check container names.
kubectl describe pod mypod

# Step 2: Execute a command in the backend container.
kubectl exec mypod -c backend -- hostname

# Step 3: Open its shell.
kubectl exec -it mypod -c backend -- sh


# SCENARIO 3:
# You want to check application configuration.
#
# Display environment variables.
kubectl exec mypod -- printenv

# Check a specific variable.
kubectl exec mypod -- printenv DATABASE_HOST

# Check the application configuration directory.
kubectl exec mypod -- ls /etc/app


# SCENARIO 4:
# You want to test communication between two applications.
#
# Execute curl from the frontend container to the backend Service.
kubectl exec frontend-pod -- \
  curl http://backend-service:8080

# This helps test connectivity from the frontend Pod
# to the backend Service.


# SCENARIO 5:
# You want to inspect a running Deployment.
#
# List its Pods.
kubectl get pods -l app=frontend

# Execute a command through the Deployment.
kubectl exec deployment/frontend -- hostname

# If you need a specific replica, execute directly in its Pod.
kubectl exec -it frontend-abc123 -- sh


# SCENARIO 6:
# The container image does not contain bash.
#
# First try sh.
kubectl exec -it mypod -- sh

# If sh is also unavailable, the image may be distroless.
# Consider adding an ephemeral debugging container.
#
# Example:
# kubectl debug -it mypod --image=busybox --target=app


###############################################################################
# 19. USEFUL COMMANDS TO USE WITH EXEC
###############################################################################

# List Pods.
kubectl get pods

# List Pods in all namespaces.
kubectl get pods -A

# Display detailed Pod information.
kubectl describe pod mypod

# Display container names.
kubectl get pod mypod \
  -o jsonpath='{.spec.containers[*].name}'

# Display init container names.
kubectl get pod mypod \
  -o jsonpath='{.spec.initContainers[*].name}'

# Display logs from a container.
kubectl logs mypod

# Display logs from a specific container.
kubectl logs mypod -c frontend

# Follow container logs.
kubectl logs -f mypod

# Check Pod status and restart count.
kubectl get pod mypod

# Watch Pod changes.
kubectl get pods -w

# Display recent Events.
kubectl get events --sort-by=.metadata.creationTimestamp


###############################################################################
# 20. IMPORTANT DIFFERENCE: EXEC VS LOGS VS DEBUG
###############################################################################

# kubectl exec:
# Runs a command inside an existing container.
#
# Example:
kubectl exec -it mypod -- sh


# kubectl logs:
# Displays logs produced by a container.
#
# Example:
kubectl logs mypod


# kubectl debug:
# Helps troubleshoot Pods or Nodes.
# It can add an ephemeral debugging container or create a modified copy
# of a Pod, depending on the options used.
#
# Example:
# kubectl debug -it mypod --image=busybox


###############################################################################
# 21. IMPORTANT THINGS TO REMEMBER
###############################################################################

# 1. kubectl exec executes commands inside an existing container.
#
# 2. Use -- to separate kubectl options from the remote command.
#
# 3. Use -c to select a specific container.
#
# 4. If -c is omitted, kubectl uses the default-container annotation
#    or the first container in the Pod.
#
# 5. Use -i to pass input to the container.
#
# 6. Use -t to allocate a terminal.
#
# 7. Use -it for an interactive shell.
#
# 8. Use sh -c when you need shell operators, pipes, or multiple commands.
#
# 9. The command or shell must exist inside the container.
#
# 10. Minimal or distroless images may not include a shell.
#
# 11. When executing through a Deployment or Service, kubectl resolves
#     the resource to a Pod. It does not execute inside the Deployment
#     or Service object itself.
#
# 12. Executing commands inside production containers can change files
#     or application state. Be careful with commands that modify data.
#
# 13. Avoid printing or sharing secrets from environment variables.
#
# 14. Use kubectl debug when exec is insufficient for troubleshooting.


###############################################################################
# END OF KUBECTL EXEC GUIDE
###############################################################################
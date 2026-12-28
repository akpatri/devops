#!/bin/bash

# ============================================================
# KUBECTL DEBUG
# ============================================================
#
# PURPOSE:
# kubectl debug creates debugging sessions to troubleshoot
# Kubernetes Pods, workloads, and nodes.
#
# It is especially useful when:
#   - A container does not have debugging tools installed.
#   - An application container keeps crashing.
#   - You need to inspect processes inside a Pod.
#   - You need to investigate network connectivity.
#   - You need to inspect a Kubernetes node.
#
# kubectl debug supports three common debugging approaches:
#
# 1. POD DEBUGGING:
#    Add an ephemeral debugging container to an existing Pod.
#
# 2. POD COPY:
#    Create a copy of an existing Pod with modified settings.
#    For example, use a different container image or command.
#
# 3. NODE DEBUGGING:
#    Create a debugging Pod that runs in the node's host
#    namespaces and can access its filesystem.
#
# IMPORTANT:
# Debugging may require additional Kubernetes permissions.
# Some debugging features also depend on cluster configuration.
#
# ============================================================
# 1. BASIC SYNTAX
# ============================================================
#
# kubectl debug (POD | TYPE[[.VERSION].GROUP]/NAME) [-- COMMAND [args...]]
#
# POD:
#   Name of an existing Pod.
#
# TYPE:
#   Resource type, such as pod or node.
#
# VERSION:
#   Optional API version.
#
# GROUP:
#   Optional API group.
#
# NAME:
#   Name of the resource.
#
# COMMAND:
#   Command to run inside the debugging container.
#
# args:
#   Arguments passed to that command.
#
# Examples of resource identifiers:
#
#   mypod
#   pod/mypod
#   node/mynode
#
# If no resource type is specified, Pod is used by default.
#
# ============================================================
# 2. DEBUG AN EXISTING POD
# ============================================================
#
# Start an interactive debugging container in an existing Pod:
#
kubectl debug mypod -it --image=busybox
#
# Explanation:
#
# mypod:
#   Existing Pod to debug.
#
# -i:
#   Keep standard input open.
#
# -t:
#   Allocate a terminal.
#
# --image=busybox:
#   Use the BusyBox image for the debugging container.
#
# BusyBox provides small Linux utilities useful for basic
# troubleshooting.
#
# Example:
# Check available commands inside the debug container:
#
#   ls
#   ps
#   hostname
#   cat /etc/resolv.conf
#
# IMPORTANT:
# This approach adds an ephemeral container to the existing
# Pod. It does not replace the original application container.
#
# ============================================================
# 3. DEBUG A POD USING A YAML FILE
# ============================================================
#
# -f, --filename
#
# Specifies a file identifying the resource to debug.
#
# Example:
#
kubectl debug -f pod.yaml -it --image=busybox
#
# Explanation:
#   -f pod.yaml identifies the Pod through its YAML manifest.
#   -it starts an interactive debugging session.
#   --image selects the debugging image.
#
# The documented example requires the EphemeralContainers
# feature to be enabled in the cluster.
#
# Useful when you have a Pod manifest but want to debug
# the Pod without manually typing its name.
#
# ============================================================
# 4. --image
# ============================================================
#
# Specifies the container image used by the debug container.
#
# Examples:
#
# Use BusyBox:
#
kubectl debug mypod -it --image=busybox
#
# Use Debian:
#
kubectl debug mypod -it --image=debian
#
# Use a custom debugging image:
#
kubectl debug mypod --image=myproj/debug-tools -c debugger
#
# Custom debugging images may contain tools such as:
#
#   curl       HTTP requests
#   wget       Download and connectivity checks
#   nslookup   DNS troubleshooting
#   dig        DNS queries
#   ping       Network connectivity checks
#   tcpdump    Network packet inspection
#   strace     Process system-call troubleshooting
#
# The tools available depend on the image.
#
# ============================================================
# 5. -c, --container
# ============================================================
#
# Specifies the name to use for the debug container.
#
# Example:
#
kubectl debug mypod \
  --image=busybox \
  -c debugger
#
# Here:
#   mypod      = Existing Pod being debugged.
#   busybox    = Debug container image.
#   debugger   = Name assigned to the debug container.
#
# Useful when you want a recognizable name instead of
# an automatically generated debug container name.
#
# ============================================================
# 6. --target
# ============================================================
#
# Specifies the name of the existing container whose
# processes the ephemeral debugging container should target.
#
# Example:
#
kubectl debug mypod \
  -it \
  --image=busybox \
  --target=app
#
# Here:
#   app is the existing application container.
#
# This can allow the debugging container to inspect
# processes in the target container's process namespace,
# depending on container runtime support.
#
# Useful when:
#   - You need to inspect application processes.
#   - The application container has no shell.
#   - You need to investigate a running process.
#
# IMPORTANT:
# --target is for ephemeral-container debugging.
# It does not itself create a copy of the Pod.
#
# ============================================================
# 7. --copy-to
# ============================================================
#
# Creates a copy of the target Pod using the specified name.
#
# This is useful when the original Pod is failing and you
# want to create a modified copy for investigation.
#
# Example:
#
kubectl debug mypod \
  -it \
  --image=busybox \
  --copy-to=my-debugger
#
# Explanation:
#   mypod             = Original Pod.
#   my-debugger       = Name of the new Pod.
#   --image=busybox   = Debugging image.
#
# The original Pod is not deleted by default.
#
# Another example:
# Create a copy and attach to it:
#
kubectl debug mypod \
  -it \
  --image=busybox \
  --copy-to=my-debugger
#
# You can inspect the new Pod:
#
kubectl get pods
#
# IMPORTANT:
# --copy-to creates a separate Pod.
# It does not add an ephemeral container to the original Pod.
#
# ============================================================
# 8. CHANGE THE COMMAND IN A COPIED POD
# ============================================================
#
# You can create a Pod copy and change the command
# executed by one of its existing containers.
#
# Example:
#
kubectl debug mypod \
  -it \
  --copy-to=my-debugger \
  --container=mycontainer \
  -- sh
#
# Explanation:
#
# --copy-to=my-debugger:
#   Create a copy named my-debugger.
#
# --container=mycontainer:
#   Select the existing container whose command is changed.
#
# --:
#   Separates kubectl options from the command and arguments
#   that should run in the container.
#
# sh:
#   Starts a shell inside the selected container.
#
# Useful when an application container normally starts
# an application process but you want to inspect it manually.
#
# NOTE:
# The copied container image must contain the requested
# command. For example, sh will not work if the image
# does not include a shell.
#
# ============================================================
# 9. --set-image
# ============================================================
#
# Changes container images in a copied Pod.
#
# Syntax:
#   --set-image=CONTAINER=IMAGE
#
# Multiple name=image pairs can be separated by commas.
#
# Example 1:
# Change one container image:
#
kubectl debug mypod \
  --copy-to=my-debugger \
  --set-image=app=app:debug
#
# Explanation:
#   app       = Existing container name.
#   app:debug = Replacement image.
#
# Example 2:
# Change two container images:
#
kubectl debug mypod \
  --copy-to=my-debugger \
  --set-image=app=app:debug,sidecar=sidecar:debug
#
# Example 3:
# Change every container image to BusyBox:
#
kubectl debug mypod \
  --copy-to=my-debugger \
  --set-image=*=busybox
#
# The wildcard * means all container images.
#
# Useful when:
#   - A production image has no debugging tools.
#   - You want to test a different image.
#   - You need to investigate startup problems.
#
# IMPORTANT:
# --set-image is used with --copy-to.
#
# ============================================================
# 10. --env
# ============================================================
#
# Default: []
#
# Adds environment variables to the debugging container.
#
# Syntax:
#   --env=NAME=VALUE
#
# Example:
#
kubectl debug mypod \
  -it \
  --image=busybox \
  --env=DEBUG_MODE=true
#
# Multiple environment variables:
#
kubectl debug mypod \
  -it \
  --image=busybox \
  --env=DEBUG_MODE=true,LOG_LEVEL=debug
#
# Explanation:
#   DEBUG_MODE=true  = Enables the example debug setting.
#   LOG_LEVEL=debug  = Sets an example logging level.
#
# Environment variables are useful for configuring
# debugging tools and scripts.
#
# ============================================================
# 11. --image-pull-policy
# ============================================================
#
# Specifies when Kubernetes should pull the debug image.
#
# Common Kubernetes image pull policies:
#
# Always:
#   Always attempt to pull the image when starting
#   the container.
#
# IfNotPresent:
#   Pull the image only if it is not already available
#   on the node.
#
# Never:
#   Never attempt to pull the image.
#   The image must already exist on the node.
#
# Example:
#
kubectl debug mypod \
  -it \
  --image=busybox \
  --image-pull-policy=IfNotPresent
#
# Another example:
#
kubectl debug mypod \
  -it \
  --image=busybox \
  --image-pull-policy=Always
#
# If this option is left empty, kubectl does not specify
# the policy and the API server applies its defaulting rules.
#
# ============================================================
# 12. --profile
# ============================================================
#
# Default: general
#
# Selects a built-in debugging profile.
#
# Available profiles:
#
# general:
#   General-purpose debugging profile.
#
# baseline:
#   Uses a more restricted set of security settings.
#
# restricted:
#   Uses a highly restricted security configuration.
#
# netadmin:
#   Intended for network troubleshooting tasks that require
#   additional network-related capabilities.
#
# sysadmin:
#   Intended for system-level troubleshooting and provides
#   more extensive privileges.
#
# Example:
#
kubectl debug mypod \
  -it \
  --image=busybox \
  --profile=general
#
# Network debugging example:
#
kubectl debug mypod \
  -it \
  --image=busybox \
  --profile=netadmin
#
# System-level debugging example:
#
kubectl debug mypod \
  -it \
  --image=busybox \
  --profile=sysadmin
#
# IMPORTANT SECURITY WARNING:
# More powerful profiles can grant additional privileges.
# Use the least privileged profile that meets your needs.
#
# ============================================================
# 13. --custom
# ============================================================
#
# Specifies a JSON or YAML file containing a partial
# container specification.
#
# This custom specification is used to customize a
# built-in debugging profile.
#
# Example:
#
kubectl debug mypod \
  -it \
  --image=busybox \
  --custom=./debug-custom.yaml
#
# The custom file can define selected container settings.
#
# Example partial YAML:
#
# apiVersion: v1
# kind: Pod
# spec:
#   containers:
#   - name: debugger
#     securityContext:
#       allowPrivilegeEscalation: false
#
# This is an illustrative partial configuration.
# The exact fields must be valid for the debug profile
# and Kubernetes version being used.
#
# Useful when built-in profiles do not provide the exact
# container configuration you need.
#
# ============================================================
# 14. --attach
# ============================================================
#
# Default: false
#
# Controls whether kubectl waits for the debug container
# to start and then attaches to it.
#
# If true:
#   Waits for the container to start running.
#   Then attaches to it, similar to kubectl attach.
#
# If false:
#   Does not automatically attach.
#
# Special default behavior:
#   If -i / --stdin is specified, --attach defaults to true.
#
# Example:
#
kubectl debug mypod \
  --image=busybox \
  --attach=true
#
# Example without automatic attachment:
#
kubectl debug mypod \
  --image=busybox \
  --attach=false
#
# Useful when you want kubectl to create a debugging
# container without immediately connecting your terminal.
#
# ============================================================
# 15. -i, --stdin
# ============================================================
#
# Keeps standard input (stdin) open inside the container,
# even when nothing is attached.
#
# Example:
#
kubectl debug mypod \
  --image=busybox \
  -i
#
# This is useful when you want to send commands or input
# to the debugging container.
#
# Commonly combined with -t:
#
kubectl debug mypod -i -t --image=busybox
#
# Short form:
#   -i
#
# Long form:
#   --stdin
#
# ============================================================
# 16. -t, --tty
# ============================================================
#
# Allocates a terminal (TTY) for the debugging container.
#
# Example:
#
kubectl debug mypod \
  -i \
  -t \
  --image=busybox
#
# Short form:
#   -t
#
# Long form:
#   --tty
#
# A TTY makes interactive shell sessions easier to use.
#
# Common combination:
#
kubectl debug mypod -it --image=busybox
#
# -i keeps stdin open.
# -t allocates a terminal.
#
# ============================================================
# 17. --arguments-only
# ============================================================
#
# Changes how arguments after -- are passed to the
# debugging container.
#
# Normally:
#   Everything after -- is interpreted as the command
#   and its arguments.
#
# With --arguments-only:
#   Everything after -- is passed as Args instead of Command.
#
# Example:
#
kubectl debug mypod \
  -it \
  --image=busybox \
  --arguments-only \
  -- sh
#
# Concept:
#
# Command:
#   The executable that the container starts.
#
# Args:
#   Arguments passed to that executable.
#
# This option is useful when you want to supply arguments
# to the container's configured entrypoint rather than
# replace the command itself.
#
# ============================================================
# 18. --keep-annotations
# ============================================================
#
# Only works with --copy-to.
#
# If true, keeps the original Pod's annotations
# in the copied Pod.
#
# Example:
#
kubectl debug mypod \
  --copy-to=my-debugger \
  --image=busybox \
  --keep-annotations
#
# Annotations are metadata commonly used by tools,
# controllers, and automation.
#
# Useful when the copied Pod needs the original annotations.
#
# ============================================================
# 19. --keep-labels
# ============================================================
#
# Only works with --copy-to.
#
# If true, keeps the original Pod's labels in the copy.
#
# Example:
#
kubectl debug mypod \
  --copy-to=my-debugger \
  --image=busybox \
  --keep-labels
#
# Labels are key-value pairs used to organize and select
# Kubernetes resources.
#
# IMPORTANT:
# Keeping labels can cause the copied Pod to match existing
# Service or controller selectors.
#
# Consider whether the copied Pod should receive traffic
# from existing Services before keeping its labels.
#
# ============================================================
# 20. --keep-init-containers
# ============================================================
#
# Default: true
#
# Only works with --copy-to.
#
# Controls whether init containers from the original Pod
# are included and run in the copied Pod.
#
# Init containers run before the regular application
# containers start.
#
# Example:
#
kubectl debug mypod \
  --copy-to=my-debugger \
  --image=busybox \
  --keep-init-containers=true
#
# To avoid keeping the original init containers:
#
kubectl debug mypod \
  --copy-to=my-debugger \
  --image=busybox \
  --keep-init-containers=false
#
# Useful when the original init containers are part of
# the problem or you want to avoid running them again.
#
# ============================================================
# 21. --keep-liveness
# ============================================================
#
# Only works with --copy-to.
#
# If true, keeps the original liveness probes in the copy.
#
# A liveness probe checks whether a container is alive.
# If it repeatedly fails, Kubernetes may restart the container.
#
# Example:
#
kubectl debug mypod \
  --copy-to=my-debugger \
  --image=busybox \
  --keep-liveness
#
# Useful when you want the copied Pod to retain
# the original liveness-check configuration.
#
# ============================================================
# 22. --keep-readiness
# ============================================================
#
# Only works with --copy-to.
#
# If true, keeps the original readiness probes.
#
# A readiness probe checks whether a container is ready
# to receive traffic.
#
# Example:
#
kubectl debug mypod \
  --copy-to=my-debugger \
  --image=busybox \
  --keep-readiness
#
# Useful when you want the copied Pod to retain
# the original readiness-check configuration.
#
# ============================================================
# 23. --keep-startup
# ============================================================
#
# Only works with --copy-to.
#
# If true, keeps the original startup probes.
#
# A startup probe checks whether an application has
# completed its startup process.
#
# Example:
#
kubectl debug mypod \
  --copy-to=my-debugger \
  --image=busybox \
  --keep-startup
#
# Useful when you want to retain the original startup
# probe configuration in the copied Pod.
#
# ============================================================
# 24. --share-processes
# ============================================================
#
# Default: true
#
# Only works with --copy-to.
#
# Enables process namespace sharing in the copied Pod.
#
# When process namespace sharing is enabled, containers
# in the Pod can see processes from other containers
# in the same Pod, subject to runtime and security settings.
#
# Example:
#
kubectl debug mypod \
  --copy-to=my-debugger \
  --image=busybox \
  --share-processes=true
#
# To disable process namespace sharing:
#
kubectl debug mypod \
  --copy-to=my-debugger \
  --image=busybox \
  --share-processes=false
#
# Useful when investigating processes running across
# multiple containers in a Pod.
#
# ============================================================
# 25. --same-node
# ============================================================
#
# Only works with --copy-to.
#
# Schedules the copied Pod on the same node as the
# original target Pod.
#
# Example:
#
kubectl debug mypod \
  --copy-to=my-debugger \
  --image=busybox \
  --same-node
#
# Useful when:
#   - Investigating node-specific problems.
#   - Comparing behavior on the same worker node.
#   - Debugging storage or networking issues tied to a node.
#
# ============================================================
# 26. --replace
# ============================================================
#
# Only works with --copy-to.
#
# Deletes the original Pod when creating the copy.
#
# Example:
#
kubectl debug mypod \
  --copy-to=my-debugger \
  --image=busybox \
  --replace
#
# IMPORTANT:
# This is potentially disruptive because the original Pod
# is deleted.
#
# Use it only when you understand the impact.
# Be particularly careful if the Pod is not managed by
# a Deployment, StatefulSet, or another controller.
#
# ============================================================
# 27. -q, --quiet
# ============================================================
#
# Suppresses informational messages.
#
# Example:
#
kubectl debug mypod \
  -it \
  --image=busybox \
  --quiet
#
# Short form:
#   -q
#
# Long form:
#   --quiet
#
# Useful when you want less informational output.
#
# ============================================================
# 28. -h, --help
# ============================================================
#
# Displays help information for the debug command.
#
kubectl debug --help
#
# ============================================================
# 29. NODE DEBUGGING
# ============================================================
#
# kubectl debug can also create a debugging Pod for a node.
#
# Example:
#
kubectl debug node/mynode -it --image=busybox
#
# Explanation:
#
# node/mynode:
#   Identifies the Kubernetes node named mynode.
#
# -it:
#   Starts an interactive terminal session.
#
# --image=busybox:
#   Uses BusyBox as the debugging image.
#
# Node debugging behavior:
#   - The debugging container runs in the node's host
#     namespaces.
#   - The node's filesystem is mounted at /host.
#
# Inside the debug container, inspect the host filesystem:
#
#   ls /host
#
# Example:
#
#   ls /host/etc
#
# Useful for investigating:
#   - Node-level configuration.
#   - Host filesystem problems.
#   - Node networking.
#   - Operating system issues.
#
# IMPORTANT:
# Node debugging can provide access to sensitive host data.
# Use appropriate permissions and handle the session carefully.
#
# ============================================================
# 30. PRACTICAL TROUBLESHOOTING SCENARIOS
# ============================================================
#
# SCENARIO 1:
# Application container has no shell or debugging utilities.
#
# Add a BusyBox ephemeral container:
#
kubectl debug mypod -it --image=busybox
#
# SCENARIO 2:
# Application is running, and you need to inspect its processes.
#
kubectl debug mypod \
  -it \
  --image=busybox \
  --target=mycontainer
#
# SCENARIO 3:
# Application Pod is failing, and you want a separate copy
# using a debugging image.
#
kubectl debug mypod \
  -it \
  --copy-to=my-debugger \
  --image=debian
#
# SCENARIO 4:
# The application image is problematic.
# Create a copy and replace the application image.
#
kubectl debug mypod \
  --copy-to=my-debugger \
  --set-image=app=app:debug
#
# SCENARIO 5:
# You need to investigate a particular worker node.
#
kubectl debug node/mynode \
  -it \
  --image=busybox
#
# SCENARIO 6:
# You need a network debugging container.
#
kubectl debug mypod \
  -it \
  --image=busybox \
  --profile=netadmin
#
# ============================================================
# 31. DEBUGGING COMMANDS TO USE INSIDE THE CONTAINER
# ============================================================
#
# Check the current user:
#
#   whoami
#
# Display the hostname:
#
#   hostname
#
# List files:
#
#   ls -la
#
# Display processes:
#
#   ps aux
#
# Check DNS configuration:
#
#   cat /etc/resolv.conf
#
# Test DNS resolution:
#
#   nslookup kubernetes.default
#
# Test HTTP connectivity:
#
#   wget -qO- http://example.com
#
# Check network interfaces:
#
#   ip addr
#
# Check routes:
#
#   ip route
#
# NOTE:
# These commands depend on the utilities installed
# in your debugging image.
#
# ============================================================
# 32. IMPORTANT SECURITY NOTE: NON-ROOT CONTAINERS
# ============================================================
#
# Kubernetes documentation warns that when a non-root user
# is configured for the entire target Pod, some capabilities
# granted by a debug profile may not work.
#
# In simple terms:
#   - Some debugging operations need extra Linux capabilities.
#   - A non-root security configuration may restrict them.
#   - Selecting a more privileged profile does not guarantee
#     every operation will work.
#
# Always follow your cluster's security policies.
#
# ============================================================
# 33. QUICK REFERENCE
# ============================================================
#
# Debug an existing Pod:
#   kubectl debug mypod -it --image=busybox
#
# Add a named debug container:
#   kubectl debug mypod --image=busybox -c debugger
#
# Target an existing container:
#   kubectl debug mypod -it --image=busybox --target=app
#
# Create a copied Pod:
#   kubectl debug mypod -it --image=busybox --copy-to=my-debugger
#
# Change the command in a copied container:
#   kubectl debug mypod -it --copy-to=my-debugger \
#     --container=mycontainer -- sh
#
# Change one container image:
#   kubectl debug mypod --copy-to=my-debugger \
#     --set-image=app=app:debug
#
# Change all container images:
#   kubectl debug mypod --copy-to=my-debugger \
#     --set-image=*=busybox
#
# Add environment variables:
#   kubectl debug mypod -it --image=busybox \
#     --env=DEBUG_MODE=true
#
# Debug a node:
#   kubectl debug node/mynode -it --image=busybox
#
# Use a network debugging profile:
#   kubectl debug mypod -it --image=busybox --profile=netadmin
#
# Display help:
#   kubectl debug --help
#
# ============================================================
# 34. IMPORTANT DIFFERENCES
# ============================================================
#
# EPHEMERAL CONTAINER:
#   kubectl debug mypod -it --image=busybox
#
#   Adds a temporary debugging container to the existing Pod.
#   The original application container is not replaced.
#
# COPIED POD:
#   kubectl debug mypod --copy-to=my-debugger --image=debian
#
#   Creates a separate Pod based on the original Pod,
#   allowing selected settings to be changed.
#
# NODE DEBUGGING:
#   kubectl debug node/mynode -it --image=busybox
#
#   Creates a debugging Pod with access to the node's
#   host namespaces and filesystem.
#
# ============================================================
# END OF KUBECTL DEBUG GUIDE
# ============================================================
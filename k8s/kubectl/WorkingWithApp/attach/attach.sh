#!/bin/bash

# ============================================================
# kubectl attach
# ============================================================
#
# PURPOSE:
#   Attach your terminal to a process that is already running
#   inside a container in a Kubernetes Pod.
#
#   You can use this command to:
#     - View output from a running container process.
#     - Send input to a running process.
#     - Interact with a process through a terminal.
#
# IMPORTANT:
#   attach connects to an EXISTING process.
#   It does not start a new process inside the container.
#
#   For example:
#     kubectl attach mypod -c ruby-container
#
#   attaches to the process already running in ruby-container.
#
#
# ============================================================
# BASIC SYNTAX
# ============================================================
#
#   kubectl attach POD -c CONTAINER
#
#   OR
#
#   kubectl attach TYPE/NAME -c CONTAINER
#
# POD:
#   The name of the Pod you want to attach to.
#
# CONTAINER:
#   The name of the container inside that Pod.
#
# TYPE/NAME:
#   You can identify a Pod through a supported resource reference.
#   Example:
#     rs/nginx
#
#   Here:
#     rs = ReplicaSet
#     nginx = ReplicaSet name
#
#
# ============================================================
# EXAMPLE 1: ATTACH TO A POD
# ============================================================
#
#   kubectl attach mypod
#
#   Attaches to a running process in Pod "mypod".
#
#   Which container is selected?
#     1. kubectl checks whether the Pod has the annotation:
#        kubectl.kubernetes.io/default-container
#
#     2. If that annotation is not available, kubectl selects
#        the first container in the Pod.
#
#   This is useful when the Pod has only one container.
#
#
# ============================================================
# EXAMPLE 2: SELECT A SPECIFIC CONTAINER
# ============================================================
#
#   kubectl attach mypod -c ruby-container
#
#   Attaches to a process in container "ruby-container"
#   inside Pod "mypod".
#
#   Use this when a Pod has multiple containers and you know
#   exactly which container you want to attach to.
#
#
# ============================================================
# EXAMPLE 3: ATTACH WITH INTERACTIVE TERMINAL
# ============================================================
#
#   kubectl attach mypod -c ruby-container -i -t
#
#   Combines three options:
#
#     -c ruby-container
#       Selects the container named ruby-container.
#
#     -i
#       Passes your terminal input (stdin) to the container.
#
#     -t
#       Requests a TTY (terminal).
#
#   In the documentation example:
#     - Input is sent to the already-running bash process.
#     - Output from bash (stdout and stderr) is sent back
#       to your terminal.
#
#   IMPORTANT:
#     -i and -t do not start bash.
#     They attach to a process that is already running.
#
#
# ============================================================
# EXAMPLE 4: ATTACH USING A REPLICASET
# ============================================================
#
#   kubectl attach rs/nginx
#
#   Uses the ReplicaSet reference "rs/nginx" to attach to a
#   running Pod associated with that ReplicaSet.
#
#   rs means ReplicaSet.
#
#   This example does not specify a container with -c.
#   Therefore, the default-container annotation is used when
#   available; otherwise, the first container is selected.
#
#
# ============================================================
# OPTIONS
# ============================================================
#
#
# ------------------------------------------------------------
# 1. -c, --container string
# ------------------------------------------------------------
#
#   Specifies the name of the container to attach to.
#
#   If omitted:
#     - kubectl checks the annotation:
#       kubectl.kubernetes.io/default-container
#
#     - If the annotation is not available, the first container
#       in the Pod is selected.
#
#   Example:
#
#     kubectl attach mypod -c ruby-container
#
#   Meaning:
#     Attach to the process in ruby-container inside mypod.
#
#   Short form:
#     -c
#
#   Long form:
#     --container
#
#
# ------------------------------------------------------------
# 2. --detach-keys string
#    Default: "ctrl-p,ctrl-q"
# ------------------------------------------------------------
#
#   Overrides the key sequence used to detach from a container.
#
#   Default detach sequence:
#     Ctrl + P, followed by Ctrl + Q
#
#   Example:
#
#     kubectl attach mypod -c ruby-container \
#       --detach-keys="ctrl-a,ctrl-d"
#
#   Meaning:
#     Use Ctrl+A followed by Ctrl+D as the detach sequence.
#
#   Why use this?
#     You may want a different key sequence if the default
#     conflicts with shortcuts used in your terminal or process.
#
#   IMPORTANT:
#     Detaching disconnects your terminal session.
#     It is different from stopping the container process.
#
#
# ------------------------------------------------------------
# 3. -h, --help
# ------------------------------------------------------------
#
#   Displays help information for the attach command.
#
#   Example:
#
#     kubectl attach --help
#
#   Use this when you want to see the command's usage and options.
#
#
# ------------------------------------------------------------
# 4. --pod-running-timeout duration
#    Default: 1m0s
# ------------------------------------------------------------
#
#   Specifies how long kubectl waits until at least one Pod
#   is running.
#
#   Default:
#     1m0s = 1 minute
#
#   Accepted duration examples from the documentation:
#     5s = 5 seconds
#     2m = 2 minutes
#     3h = 3 hours
#
#   The duration must be greater than zero.
#
#   Example:
#
#     kubectl attach mypod --pod-running-timeout=2m
#
#   Meaning:
#     Wait up to 2 minutes for at least one Pod to be running.
#
#   Another example:
#
#     kubectl attach mypod --pod-running-timeout=30s
#
#   Meaning:
#     Wait up to 30 seconds.
#
#   Why use this?
#     A Pod may not be running immediately when you issue
#     the attach command.
#
#
# ------------------------------------------------------------
# 5. -q, --quiet
# ------------------------------------------------------------
#
#   Only prints output from the remote session.
#
#   Example:
#
#     kubectl attach mypod -c ruby-container --quiet
#
#   Meaning:
#     Display only output from the process/session running
#     inside the remote container.
#
#   Short form:
#     -q
#
#   Long form:
#     --quiet
#
#
# ------------------------------------------------------------
# 6. -i, --stdin
# ------------------------------------------------------------
#
#   Passes your terminal input (stdin) to the container.
#
#   Example:
#
#     kubectl attach mypod -c ruby-container -i
#
#   Meaning:
#     Your input is passed to the attached process.
#
#   Without -i:
#     Your terminal input is not passed to the container.
#
#   Use this when you need to send input to an already-running
#   process.
#
#
# ------------------------------------------------------------
# 7. -t, --tty
# ------------------------------------------------------------
#
#   Requests a TTY (terminal) for the attached session.
#
#   Example:
#
#     kubectl attach mypod -c ruby-container -t
#
#   Meaning:
#     The attached session uses a terminal.
#
#   Commonly combined with -i:
#
#     kubectl attach mypod -c ruby-container -i -t
#
#   Here:
#     -i passes input to the container.
#     -t requests a terminal.
#
#
# ============================================================
# PRACTICAL WORKFLOW
# ============================================================
#
# STEP 1: Find your Pod.
#
#   kubectl get pods
#
# STEP 2: Check the containers in the Pod.
#
#   kubectl describe pod mypod
#
# STEP 3: Attach to the desired container.
#
#   kubectl attach mypod -c ruby-container
#
# STEP 4: If you need to send input and use a terminal:
#
#   kubectl attach mypod -c ruby-container -i -t
#
# STEP 5: Detach using the configured detach-key sequence.
#
#   Default:
#     Ctrl+P, then Ctrl+Q
#
#
# ============================================================
# QUICK COMPARISON: -i vs -t
# ============================================================
#
#   -i / --stdin:
#     Passes your input to the container.
#
#   -t / --tty:
#     Requests a terminal.
#
#   -i -t together:
#     Passes input and requests a terminal.
#
#
# ============================================================
# IMPORTANT THINGS TO REMEMBER
# ============================================================
#
#   1. attach connects to a process that is already running.
#
#   2. Use -c to select a particular container.
#
#   3. If -c is omitted, kubectl uses the default-container
#      annotation or selects the first container.
#
#   4. Use -i when you need to send input.
#
#   5. Use -t when you need a terminal.
#
#   6. The default detach sequence is Ctrl+P, then Ctrl+Q.
#
#   7. --pod-running-timeout defaults to 1 minute.
#
#   8. Detaching is not the same as stopping the container.
#
# ============================================================
# END OF kubectl attach GUIDE
# ============================================================
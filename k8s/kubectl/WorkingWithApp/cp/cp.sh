#!/bin/bash

################################################################################
# KUBECTL CP - COMPLETE BEGINNER-FRIENDLY GUIDE
#
# Purpose:
#   Copy files and directories between your local machine and containers
#   running inside Kubernetes Pods.
#
# You can copy:
#   1. Local machine  ---> Kubernetes container
#   2. Kubernetes container ---> Local machine
#
# IMPORTANT:
#   kubectl cp requires the 'tar' binary to be available inside the
#   container image.
#
#   If tar is missing, kubectl cp may fail.
################################################################################


################################################################################
# 1. BASIC SYNTAX
################################################################################

# Syntax:
#
#   kubectl cp <file-spec-src> <file-spec-dest>
#
# file-spec-src:
#   The source file or directory.
#
# file-spec-dest:
#   The destination file or directory.
#
# Either the source or destination can be a Kubernetes Pod path.
#
# Local path:
#
#   /tmp/file.txt
#
# Pod path:
#
#   <pod-name>:/tmp/file.txt
#
# Pod path with namespace:
#
#   <namespace>/<pod-name>:/tmp/file.txt
#
# The colon (:) separates the Pod reference from the container path.


################################################################################
# 2. UNDERSTANDING THE TWO COPY DIRECTIONS
################################################################################

#------------------------------------------------------------------------------
# A. LOCAL MACHINE TO KUBERNETES POD
#------------------------------------------------------------------------------

# Syntax:
#
#   kubectl cp LOCAL_PATH POD_NAME:CONTAINER_PATH
#
# Example:
#
#   kubectl cp ./file.txt nginx-pod:/tmp/file.txt
#
# Meaning:
#
#   ./file.txt
#       File on your local machine.
#
#   nginx-pod
#       Name of the Kubernetes Pod.
#
#   /tmp/file.txt
#       Destination path inside the container.
#
# The local file is copied into the Pod's container.


#------------------------------------------------------------------------------
# B. KUBERNETES POD TO LOCAL MACHINE
#------------------------------------------------------------------------------

# Syntax:
#
#   kubectl cp POD_NAME:CONTAINER_PATH LOCAL_PATH
#
# Example:
#
#   kubectl cp nginx-pod:/tmp/file.txt ./file.txt
#
# Meaning:
#
#   nginx-pod
#       Name of the Kubernetes Pod.
#
#   /tmp/file.txt
#       Source file inside the container.
#
#   ./file.txt
#       Destination file on your local machine.
#
# The file is copied from the container to your computer.


################################################################################
# 3. BASIC EXAMPLES
################################################################################

#------------------------------------------------------------------------------
# Example 1: Copy a local file into a Pod
#------------------------------------------------------------------------------

#   kubectl cp /tmp/foo nginx-pod:/tmp/bar
#
# Copies the local file /tmp/foo into the Pod.
#
# The destination path is /tmp/bar inside the container.


#------------------------------------------------------------------------------
# Example 2: Copy a file from a Pod to your local machine
#------------------------------------------------------------------------------

#   kubectl cp nginx-pod:/tmp/foo /tmp/bar
#
# Copies /tmp/foo from the container to your local machine at /tmp/bar.


#------------------------------------------------------------------------------
# Example 3: Copy a local directory into a Pod
#------------------------------------------------------------------------------

#   kubectl cp /tmp/foo_dir nginx-pod:/tmp/bar_dir
#
# Copies the local directory and its contents into the container.
#
# Useful when you need to upload:
#
#   - Configuration files.
#   - Application files.
#   - Scripts.
#   - Certificates.
#   - Test data.


#------------------------------------------------------------------------------
# Example 4: Copy a directory from a Pod to your local machine
#------------------------------------------------------------------------------

#   kubectl cp nginx-pod:/var/log /tmp/nginx-logs
#
# Copies the directory /var/log from the container to your local machine.
#
# Useful when collecting application logs or diagnostic files.


################################################################################
# 4. COPYING FILES IN A SPECIFIC NAMESPACE
################################################################################

# By default, kubectl uses the current namespace.
#
# You can specify the namespace directly in the Pod file specification.
#
# Syntax:
#
#   kubectl cp LOCAL_PATH NAMESPACE/POD_NAME:CONTAINER_PATH
#
#
# Example 1: Local machine to Pod
#
#   kubectl cp /tmp/foo \
#     production/nginx-pod:/tmp/bar
#
# This copies /tmp/foo into nginx-pod in the production namespace.
#
#
# Example 2: Pod to local machine
#
#   kubectl cp production/nginx-pod:/tmp/foo /tmp/bar
#
# This copies /tmp/foo from nginx-pod in the production namespace.
#
#
# Example 3: Use the current namespace
#
#   kubectl cp /tmp/foo nginx-pod:/tmp/bar
#
# This uses the namespace selected by the current kubectl context.
#
#
# Check your current namespace:
#
#   kubectl config view --minify \
#     -o jsonpath='{..namespace}'
#
# Check Pods in a namespace:
#
#   kubectl get pods -n production


################################################################################
# 5. COPYING FILES TO A SPECIFIC CONTAINER
################################################################################

# A Pod can contain multiple containers.
#
# Example:
#
#   Pod: application-pod
#
#   Containers:
#       1. application
#       2. sidecar
#       3. log-agent
#
# If you do not specify a container, kubectl chooses:
#
#   1. The container specified by the annotation:
#
#      kubectl.kubernetes.io/default-container
#
#   2. Otherwise, the first container in the Pod.
#
# You can explicitly select a container using -c or --container.


#------------------------------------------------------------------------------
# -c, --container string
#------------------------------------------------------------------------------

# Description:
#   Specifies the container inside the Pod where the copy operation
#   should take place.
#
# Short form:
#
#   -c
#
# Long form:
#
#   --container
#
#
# Example 1: Copy a file into the application container
#
#   kubectl cp ./config.json application-pod:/app/config.json \
#     -c application
#
#
# Example 2: Copy a file from the sidecar container
#
#   kubectl cp application-pod:/var/log/sidecar.log ./sidecar.log \
#     -c sidecar
#
#
# Example 3: Copy a file into a container in a specific namespace
#
#   kubectl cp ./config.json \
#     production/application-pod:/app/config.json \
#     -c application
#
#
# Example 4: Copy a file from a specific container
#
#   kubectl cp production/application-pod:/app/config.json \
#     ./config.json \
#     -c application
#
# Useful when:
#
#   - Your Pod contains multiple containers.
#   - You need to inspect a sidecar's files.
#   - You need to upload a file to the application container.
#
# IMPORTANT:
#   The container name must exist inside the selected Pod.
#
#   List containers:
#
#       kubectl get pod application-pod \
#         -o jsonpath='{.spec.containers[*].name}'
#
#   Also check init containers when troubleshooting a Pod:
#
#       kubectl get pod application-pod -o yaml


################################################################################
# 6. COPYING FILES WITHOUT PRESERVING OWNERSHIP AND PERMISSIONS
################################################################################

#------------------------------------------------------------------------------
# --no-preserve
#------------------------------------------------------------------------------

# Description:
#   Prevents the copied file or directory's ownership and permissions
#   from being preserved in the container.
#
# Example:
#
#   kubectl cp ./config.json nginx-pod:/tmp/config.json --no-preserve
#
# This copies the file without preserving its original ownership
# and permissions.
#
# When might you use it?
#
#   - The local file belongs to a user ID that does not exist in the container.
#   - You encounter permission problems during copying.
#   - You do not need to preserve the original file ownership.
#
# IMPORTANT:
#
#   File ownership and permissions affect whether an application can
#   read, write, or execute a file.
#
#   After copying, check permissions inside the container:
#
#       kubectl exec nginx-pod -- ls -l /tmp/config.json
#
#   You may need to adjust permissions or ownership separately.
#
#   Example:
#
#       kubectl exec nginx-pod -- chmod 644 /tmp/config.json
#
#   Do not assume --no-preserve automatically gives the file every
#   permission required by your application.


################################################################################
# 7. RETRYING COPY OPERATIONS
################################################################################

#------------------------------------------------------------------------------
# --retries int
# Default: 0
#------------------------------------------------------------------------------

# Description:
#   Specifies how many times kubectl should retry a copy operation
#   from a container.
#
# Default:
#
#   0
#
# Accepted behavior:
#
#   0:
#       Disable retries.
#
#   Positive number:
#       Retry the copy operation the specified number of times.
#
#   Negative number:
#       Retry indefinitely.
#
#
# Example 1: No retries
#
#   kubectl cp nginx-pod:/tmp/data.txt ./data.txt --retries=0
#
#
# Example 2: Retry 3 times
#
#   kubectl cp nginx-pod:/tmp/data.txt ./data.txt --retries=3
#
#
# Example 3: Retry indefinitely
#
#   kubectl cp nginx-pod:/tmp/data.txt ./data.txt --retries=-1
#
# When might you use it?
#
#   - The container is temporarily unavailable.
#   - The copy operation occasionally fails.
#   - You are copying data from an unstable Pod.
#
# IMPORTANT:
#
#   - The documented retry behavior applies to copying from a container.
#   - Infinite retries can cause the command to keep running indefinitely.
#   - Retries do not fix missing files, missing tar binaries, or
#     permission problems.
#
#   Use a reasonable retry count for automated scripts.


################################################################################
# 8. HELP OPTION
################################################################################

#------------------------------------------------------------------------------
# -h, --help
#------------------------------------------------------------------------------

# Description:
#   Displays help information for kubectl cp.
#
# Example:
#
#   kubectl cp --help
#
# Useful when you need to check the available flags and syntax.


################################################################################
# 9. IMPORTANT REQUIREMENT: TAR MUST EXIST IN THE CONTAINER
################################################################################

# kubectl cp uses tar to package and transfer files.
#
# The tar binary must be available inside the container.
#
# Example:
#
#   kubectl cp ./file.txt nginx-pod:/tmp/file.txt
#
# Internally, kubectl uses tar-related operations to transfer the file.
#
# If tar is missing, kubectl cp can fail.
#
#
# Check whether tar exists:
#
#   kubectl exec nginx-pod -- tar --version
#
# Or:
#
#   kubectl exec nginx-pod -- which tar
#
# IMPORTANT:
#
#   Some minimal container images do not include tar.
#
#   Examples of images that may be very minimal:
#
#       Distroless images
#       Scratch-based images
#       Custom minimal application images
#
#   If tar is unavailable, use an alternative transfer method such as
#   an ephemeral debugging container or an appropriate application-specific
#   mechanism.
#
#   Do not assume you can install tar into a running container.
#   The image may not contain a package manager, and modifying a running
#   container is generally not a good long-term solution.


################################################################################
# 10. ADVANCED METHOD: USING KUBECTL EXEC AND TAR
################################################################################

# The kubectl cp documentation demonstrates using kubectl exec and tar
# directly for advanced copying scenarios.
#
# This is useful when you need more control over archive creation,
# extraction, symlinks, wildcards, or file modes.


#------------------------------------------------------------------------------
# A. COPY A LOCAL FILE INTO A POD USING TAR
#------------------------------------------------------------------------------

# Example:
#
#   tar cf - /tmp/foo \
#     | kubectl exec -i -n production nginx-pod -- \
#         tar xf - -C /tmp/bar
#
# Explanation:
#
#   tar cf -
#       Creates a tar archive and writes it to standard output.
#
#   |
#       Sends the archive to kubectl exec.
#
#   kubectl exec -i
#       Runs a command inside the container and keeps standard input open.
#
#   -n production
#       Selects the production namespace.
#
#   nginx-pod
#       Selects the Pod.
#
#   --
#       Separates kubectl options from the command executed in the container.
#
#   tar xf -
#       Extracts the incoming tar archive from standard input.
#
#   -C /tmp/bar
#       Extracts the archive into /tmp/bar.
#
# IMPORTANT:
#   The destination directory must exist unless you create it first.
#
#   Example:
#
#       kubectl exec -n production nginx-pod -- mkdir -p /tmp/bar
#
#   Then run the tar pipeline.


#------------------------------------------------------------------------------
# B. COPY A FILE FROM A POD TO YOUR LOCAL MACHINE USING TAR
#------------------------------------------------------------------------------

# Example:
#
#   kubectl exec -n production nginx-pod -- \
#     tar cf - /tmp/foo \
#     | tar xf - -C /tmp/bar
#
# Explanation:
#
#   kubectl exec
#       Runs a command inside the Pod.
#
#   tar cf -
#       Creates an archive and writes it to standard output.
#
#   |
#       Sends the archive to the local tar command.
#
#   tar xf -
#       Extracts the archive received through standard input.
#
#   -C /tmp/bar
#       Extracts the contents into the local /tmp/bar directory.
#
# IMPORTANT:
#   The local destination directory must exist.
#
#   Create it first:
#
#       mkdir -p /tmp/bar


################################################################################
# 11. ADVANCED COPYING: WILDCARDS, SYMLINKS AND FILE MODES
################################################################################

# The kubectl cp command is convenient for ordinary file and directory
# copying.
#
# However, advanced requirements may need kubectl exec and tar directly.
#
#
# A. WILDCARD EXPANSION
#
# Example:
#
#   kubectl exec nginx-pod -- sh -c 'tar cf - /var/log/*.log' \
#     | tar xf - -C ./logs
#
# Explanation:
#
#   sh -c:
#       Runs the wildcard expression inside the container's shell.
#
#   /var/log/*.log:
#       Selects matching log files.
#
# IMPORTANT:
#   Wildcard expansion depends on the shell and command inside the
#   container.
#   Not every container image includes sh.
#
#
# B. SYMLINKS
#
#   If you need precise control over symbolic links, use tar options
#   supported by the tar implementation inside the container.
#
#   Different tar implementations can have different options.
#
#
# C. FILE PERMISSIONS
#
#   If you need to preserve file modes, use tar options and verify the
#   behavior of both the local and container tar implementations.
#
# IMPORTANT:
#   Do not assume GNU tar options work with every BusyBox or other
#   minimal tar implementation.


################################################################################
# 12. PRACTICAL SCENARIO: UPLOAD A CONFIGURATION FILE
################################################################################

# Scenario:
#
#   You have a local application configuration file:
#
#       ./application.conf
#
#   You want to copy it into a Pod named app-pod in the production
#   namespace.
#
# Step 1: Verify the Pod exists.
#
#   kubectl get pod app-pod -n production
#
# Step 2: Check the container names.
#
#   kubectl get pod app-pod -n production \
#     -o jsonpath='{.spec.containers[*].name}'
#
# Step 3: Copy the configuration file.
#
#   kubectl cp ./application.conf \
#     production/app-pod:/app/config/application.conf
#
# Step 4: Verify the file.
#
#   kubectl exec -n production app-pod -- \
#     ls -l /app/config/application.conf
#
# Step 5: Check the contents if appropriate.
#
#   kubectl exec -n production app-pod -- \
#     cat /app/config/application.conf
#
# IMPORTANT:
#   Avoid printing files containing passwords, tokens, or other secrets
#   into terminal logs or shared command output.
#
#   Also remember that manually copying a file into a running Pod is
#   usually temporary. If the Pod is recreated, the copied file may disappear.


################################################################################
# 13. PRACTICAL SCENARIO: DOWNLOAD APPLICATION LOGS
################################################################################

# Scenario:
#
#   Your application writes logs to:
#
#       /var/log/app/
#
#   You want to download them for troubleshooting.
#
# Step 1: Check the Pod.
#
#   kubectl get pods -n production
#
# Step 2: Create a local destination directory.
#
#   mkdir -p ./app-logs
#
# Step 3: Copy the log directory.
#
#   kubectl cp production/app-pod:/var/log/app ./app-logs
#
# Step 4: Inspect the copied files.
#
#   ls -lah ./app-logs
#
# IMPORTANT:
#   If you only need logs written to stdout or stderr, use:
#
#       kubectl logs app-pod -n production
#
#   To save those logs locally:
#
#       kubectl logs app-pod -n production > app.log
#
#   kubectl cp is for files stored inside the container filesystem.
#   kubectl logs is for the container's captured application output.


################################################################################
# 14. PRACTICAL SCENARIO: COPY FROM A MULTI-CONTAINER POD
################################################################################

# Scenario:
#
#   Pod:
#
#       web-pod
#
#   Containers:
#
#       nginx
#       log-agent
#
#   You want to download a log file from the log-agent container.
#
# Example:
#
#   kubectl cp web-pod:/var/log/agent.log ./agent.log \
#     -c log-agent
#
# If the Pod is in the monitoring namespace:
#
#   kubectl cp monitoring/web-pod:/var/log/agent.log ./agent.log \
#     -c log-agent
#
# Verify:
#
#   ls -l ./agent.log
#
# IMPORTANT:
#   Selecting the wrong container may cause the file-not-found error
#   because the file may exist only in another container's filesystem.


################################################################################
# 15. IMPORTANT: CONTAINER FILESYSTEM VS PERSISTENT STORAGE
################################################################################

# A file copied into a container is not automatically permanent.
#
# Example:
#
#   kubectl cp ./config.json nginx-pod:/app/config.json
#
# The file is copied into that container's filesystem.
#
# If the Pod is deleted and recreated, the file may disappear.
#
# Why?
#
#   A container's writable filesystem is generally tied to that
#   particular container instance.
#
# For persistent application data, use appropriate Kubernetes storage:
#
#   PersistentVolume (PV)
#   PersistentVolumeClaim (PVC)
#   StorageClass
#
# For application configuration, consider:
#
#   ConfigMap
#   Secret
#
# Example: Create a ConfigMap from a local file.
#
#   kubectl create configmap app-config \
#     --from-file=config.json=./config.json \
#     -n production
#
# Mount that ConfigMap into a Pod through its Pod specification.
#
# For sensitive configuration, use a Secret and appropriate access controls.
#
# IMPORTANT:
#   kubectl cp is useful for temporary file transfer and troubleshooting.
#   It is not usually the best way to manage permanent application
#   configuration or persistent application data.


################################################################################
# 16. COMMON ERRORS AND TROUBLESHOOTING
################################################################################

#------------------------------------------------------------------------------
# Error 1: tar executable not found
#------------------------------------------------------------------------------

# Possible message:
#
#   tar: executable file not found in $PATH
#
# Meaning:
#   The container image does not contain tar or tar is not available
#   through its PATH.
#
# Check:
#
#   kubectl exec nginx-pod -- which tar
#
# Possible solution:
#
#   Use a debugging container or another suitable transfer method.
#
#   For advanced copying, kubectl exec and tar can be used only when
#   tar is actually available.


#------------------------------------------------------------------------------
# Error 2: Pod not found
#------------------------------------------------------------------------------

# Possible cause:
#   Incorrect Pod name or namespace.
#
# Check:
#
#   kubectl get pods
#
# Check all namespaces:
#
#   kubectl get pods -A
#
# Copy using the correct namespace:
#
#   kubectl cp production/nginx-pod:/tmp/file.txt ./file.txt


#------------------------------------------------------------------------------
# Error 3: Container not found
#------------------------------------------------------------------------------

# Possible cause:
#   The -c option contains an incorrect container name.
#
# Check container names:
#
#   kubectl get pod nginx-pod \
#     -o jsonpath='{.spec.containers[*].name}'
#
# Retry with the correct container:
#
#   kubectl cp ./file.txt nginx-pod:/tmp/file.txt -c nginx


#------------------------------------------------------------------------------
# Error 4: Permission denied
#------------------------------------------------------------------------------

# Possible cause:
#   The container user cannot write to the destination directory.
#
# Check directory permissions:
#
#   kubectl exec nginx-pod -- ls -ld /app
#
# Check the container user:
#
#   kubectl exec nginx-pod -- id
#
# You may need to select a writable destination directory.
#
# Example:
#
#   kubectl cp ./file.txt nginx-pod:/tmp/file.txt
#
# Use --no-preserve if ownership or permission preservation is causing
# a problem:
#
#   kubectl cp ./file.txt nginx-pod:/tmp/file.txt --no-preserve
#
# Important:
#   --no-preserve does not override every filesystem permission restriction.


#------------------------------------------------------------------------------
# Error 5: Destination directory does not exist
#------------------------------------------------------------------------------

# Possible cause:
#   The target directory is missing inside the container.
#
# Create it:
#
#   kubectl exec nginx-pod -- mkdir -p /app/config
#
# Then copy:
#
#   kubectl cp ./config.json nginx-pod:/app/config/config.json


#------------------------------------------------------------------------------
# Error 6: Copy operation fails or is interrupted
#------------------------------------------------------------------------------

# Possible causes:
#
#   - Pod is terminating.
#   - Container is restarting.
#   - Network connection is interrupted.
#   - Container is unavailable.
#
# Check Pod status:
#
#   kubectl get pod nginx-pod -o wide
#
# Check container status:
#
#   kubectl describe pod nginx-pod
#
# Retry a download if appropriate:
#
#   kubectl cp nginx-pod:/tmp/file.txt ./file.txt --retries=3


################################################################################
# 17. KUBECTL CP VS KUBECTL EXEC VS KUBECTL LOGS
################################################################################

# kubectl cp:
#
#   Copies files and directories between local machine and containers.
#
# Example:
#
#   kubectl cp ./file.txt nginx-pod:/tmp/file.txt
#
#
# kubectl exec:
#
#   Runs commands inside a container.
#
# Example:
#
#   kubectl exec nginx-pod -- ls -l /tmp
#
#   kubectl exec nginx-pod -- cat /tmp/file.txt
#
#
# kubectl logs:
#
#   Reads captured application output from a container.
#
# Example:
#
#   kubectl logs nginx-pod
#
#
# QUICK MEMORY TRICK:
#
#   cp   = Copy files.
#   exec = Execute commands.
#   logs = Read application logs.


################################################################################
# 18. IMPORTANT SECURITY CONSIDERATIONS
################################################################################

# 1. Only copy files into Pods where you have appropriate access.
#
# 2. Do not casually copy passwords, private keys, or tokens into
#    containers.
#
# 3. Avoid printing sensitive files using kubectl exec cat.
#
# 4. Remember that a copied file may remain accessible to the application
#    or other processes running in the container.
#
# 5. Do not assume a copied file will survive Pod recreation.
#
# 6. Use ConfigMaps for non-sensitive configuration.
#
# 7. Use Secrets with suitable RBAC and access controls for sensitive
#    configuration.
#
# 8. Be careful when copying files from production containers to local
#    machines because those files may contain sensitive information.


################################################################################
# 19. QUICK REFERENCE
################################################################################

# Copy local file to Pod:
#
#   kubectl cp ./file.txt nginx-pod:/tmp/file.txt
#
# Copy Pod file to local machine:
#
#   kubectl cp nginx-pod:/tmp/file.txt ./file.txt
#
# Copy local directory to Pod:
#
#   kubectl cp ./mydir nginx-pod:/tmp/mydir
#
# Copy Pod directory to local machine:
#
#   kubectl cp nginx-pod:/var/log ./logs
#
# Specify namespace:
#
#   kubectl cp ./file.txt production/nginx-pod:/tmp/file.txt
#
# Specify container:
#
#   kubectl cp ./file.txt nginx-pod:/tmp/file.txt -c nginx
#
# Disable ownership and permission preservation:
#
#   kubectl cp ./file.txt nginx-pod:/tmp/file.txt --no-preserve
#
# Retry a copy operation from a container:
#
#   kubectl cp nginx-pod:/tmp/file.txt ./file.txt --retries=3
#
# Display help:
#
#   kubectl cp --help


################################################################################
# 20. FINAL THINGS TO REMEMBER
################################################################################

# 1. kubectl cp copies files and directories between your machine
#    and Kubernetes containers.
#
# 2. The basic syntax is:
#
#       kubectl cp SOURCE DESTINATION
#
# 3. Use Pod-name:/container/path for a Pod location.
#
# 4. Use namespace/pod-name:/container/path to select a namespace.
#
# 5. Use -c to select a specific container in a multi-container Pod.
#
# 6. The tar binary must be present inside the container.
#
# 7. --no-preserve disables preservation of copied file ownership
#    and permissions.
#
# 8. --retries controls retries when copying from a container.
#
# 9. Use kubectl exec and tar for advanced copying requirements.
#
# 10. Files copied into a container's writable filesystem may disappear
#     when the container or Pod is recreated.
#
# 11. Use ConfigMaps, Secrets, and persistent volumes for durable
#     application configuration and data.
#
# 12. Use kubectl logs when you need application stdout/stderr output,
#     rather than copying log files from the container.


################################################################################
# END OF KUBECTL CP GUIDE
################################################################################
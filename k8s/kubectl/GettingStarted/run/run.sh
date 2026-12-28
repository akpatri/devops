#!/bin/bash

#####################################################################
# KUBECTL RUN
#
# PURPOSE:
#   Create and run a Pod using a specified container image.
#
# kubectl run is commonly used for:
#   - Creating a quick test Pod.
#   - Running Nginx, BusyBox, or other container images.
#   - Testing network connectivity.
#   - Running temporary troubleshooting containers.
#   - Creating interactive Pods.
#   - Testing environment variables and container commands.
#
# IMPORTANT:
#   Modern kubectl run creates a Pod directly.
#   It does not create a Deployment by default.
#
#   If you want a Deployment, use:
#     kubectl create deployment
#####################################################################


#####################################################################
# 1. BASIC SYNTAX
#####################################################################

# General syntax:
#
# kubectl run NAME --image=IMAGE [OPTIONS] -- [COMMAND] [ARGS...]
#
# NAME:
#   Name of the Pod to create.
#
# --image:
#   Container image to run.
#
# OPTIONS:
#   Additional settings such as environment variables, labels,
#   ports, restart policy, and interactive mode.
#
# --:
#   Separates kubectl options from the command and arguments
#   that should be passed to the container.


#####################################################################
# 2. CREATE A BASIC NGINX POD
#####################################################################

# Create a Pod named nginx using the nginx image:
kubectl run nginx --image=nginx

# What happens?
# - Kubernetes creates a Pod named nginx.
# - The Pod contains a container using the nginx image.
# - The container starts using the image's default command.
#
# Check the Pod:
kubectl get pods

# Get detailed information:
kubectl describe pod nginx

# View container logs:
kubectl logs nginx

# Delete the Pod:
kubectl delete pod nginx


#####################################################################
# 3. CREATE A POD WITH A SPECIFIC IMAGE
#####################################################################

# Run BusyBox:
kubectl run busybox --image=busybox

# Run Alpine:
kubectl run alpine --image=alpine

# Run Redis:
kubectl run redis --image=redis

# Run Nginx:
kubectl run nginx --image=nginx

# Run a specific image version:
kubectl run nginx --image=nginx:1.27

# IMPORTANT:
# Using a specific image tag makes the image version explicit.
# Using latest can result in different image contents over time.


#####################################################################
# 4. EXPOSE A CONTAINER PORT
#####################################################################

# Create a Hazelcast Pod and specify container port 5701:
kubectl run hazelcast \
  --image=hazelcast/hazelcast \
  --port=5701

# What does --port mean?
# - Sets the container port in the generated Pod specification.
# - Documents the port that the container is expected to use.
#
# IMPORTANT:
# --port does NOT automatically expose the Pod outside the cluster.
# It does not create a Service unless --expose is also specified.
#
# To check the Pod:
kubectl get pod hazelcast -o yaml


#####################################################################
# 5. SET ENVIRONMENT VARIABLES
#####################################################################

# Create a Hazelcast Pod with environment variables:
kubectl run hazelcast \
  --image=hazelcast/hazelcast \
  --env="DNS_DOMAIN=cluster" \
  --env="POD_NAMESPACE=default"

# Multiple --env options can be used.
#
# Inside the container, the application can read:
#
# DNS_DOMAIN=cluster
# POD_NAMESPACE=default
#
# Another example:
kubectl run nginx \
  --image=nginx \
  --env="APP_ENV=production" \
  --env="APP_VERSION=1.0"

# IMPORTANT:
# Environment variables are passed into the container.
# Avoid putting passwords or sensitive tokens directly in command
# history. Use Kubernetes Secrets for sensitive values.


#####################################################################
# 6. APPLY LABELS TO THE POD
#####################################################################

# Create a Hazelcast Pod with labels:
kubectl run hazelcast \
  --image=hazelcast/hazelcast \
  --labels="app=hazelcast,env=prod"

# Labels are key-value pairs attached to the Pod.
#
# Check labels:
kubectl get pods --show-labels

# Find Pods with app=hazelcast:
kubectl get pods -l app=hazelcast

# Find production Pods:
kubectl get pods -l env=prod

# Labels are useful for:
# - Finding related Pods.
# - Filtering resources.
# - Connecting Services to Pods.
# - Organizing Kubernetes workloads.


#####################################################################
# 7. CREATE A POD WITHOUT ACTUALLY CREATING IT
#####################################################################

# Client-side dry-run:
kubectl run nginx \
  --image=nginx \
  --dry-run=client

# Server-side dry-run:
kubectl run nginx \
  --image=nginx \
  --dry-run=server

# Available values:
#
# none:
#   Default behavior.
#   Actually create the Pod.
#
# client:
#   Generate and print the object locally.
#   Do not send it to the API server.
#
# server:
#   Submit the request for server-side processing and validation.
#   Do not persist the Pod.
#
# Generate YAML without creating the Pod:
kubectl run nginx \
  --image=nginx \
  --dry-run=client \
  -o yaml

# Save generated YAML to a file:
kubectl run nginx \
  --image=nginx \
  --dry-run=client \
  -o yaml > nginx-pod.yaml

# Create the Pod later using the manifest:
kubectl apply -f nginx-pod.yaml

# IMPORTANT:
# Dry-run is useful for generating manifests and checking
# configuration before creating real resources.


#####################################################################
# 8. OVERRIDE THE GENERATED POD SPECIFICATION
#####################################################################

# Use --overrides to customize the generated object with JSON.
#
# Example:
kubectl run nginx \
  --image=nginx \
  --overrides='{
    "apiVersion": "v1",
    "spec": {
      "containers": [
        {
          "name": "nginx",
          "image": "nginx",
          "resources": {
            "requests": {
              "cpu": "100m",
              "memory": "128Mi"
            },
            "limits": {
              "cpu": "500m",
              "memory": "256Mi"
            }
          }
        }
      ]
    }
  }'

# Explanation:
# - apiVersion identifies the Kubernetes API version.
# - spec contains the Pod specification.
# - containers defines the container configuration.
# - resources.requests defines requested CPU and memory.
# - resources.limits defines maximum CPU and memory.
#
# --overrides replaces or modifies parts of the generated object
# according to the selected override type.
#
# IMPORTANT:
# The JSON must be valid and must supply a valid apiVersion.
# Be careful when overriding containers because an override can
# replace generated container configuration.


#####################################################################
# 9. RUN A POD IN INTERACTIVE MODE
#####################################################################

# Start BusyBox interactively:
kubectl run -i -t busybox \
  --image=busybox \
  --restart=Never

# Explanation:
# -i keeps standard input open.
# -t allocates a terminal.
# --restart=Never means the Pod is not automatically restarted
#   after its container exits.
#
# You can interact with the container's terminal.
#
# Example:
# Run commands inside BusyBox:
#
#   ls
#   pwd
#   hostname
#   echo "Hello Kubernetes"
#
# Exit the shell:
#
#   exit


#####################################################################
# 10. RUN A POD AND KEEP IT IN THE FOREGROUND
#####################################################################

# Run BusyBox with an interactive shell:
kubectl run busybox \
  --image=busybox \
  --restart=Never \
  -i -t \
  --command -- sh

# Explanation:
# --command tells kubectl that the arguments after -- are the
# container command rather than arguments to the image's default
# command.
#
# sh starts a shell inside the BusyBox container.
#
# You can execute commands interactively.


#####################################################################
# 11. COMMAND VS ARGUMENTS
#####################################################################

# This is an important Kubernetes concept.
#
# Kubernetes container fields:
#
# command:
#   Overrides the container image's default ENTRYPOINT.
#
# args:
#   Supplies arguments to the container command.
#
# Without --command, extra arguments after -- are used as
# container arguments (args).


# Example 1: Use the image's default command with custom arguments:
kubectl run nginx \
  --image=nginx \
  -- --help

# The image's default command is retained.
# --help is supplied as an argument to that command.
#
# The actual result depends on how the image's default command
# handles the supplied argument.


# Example 2: Specify a different command:
kubectl run busybox \
  --image=busybox \
  --command -- \
  sh -c 'echo Hello Kubernetes; sleep 3600'

# Explanation:
# --command tells kubectl to use the supplied command.
# sh starts the shell.
# -c tells the shell to execute the following command string.
# echo prints a message.
# sleep keeps the container running for one hour.


# Example 3: Run a simple command and exit:
kubectl run test \
  --image=busybox \
  --restart=Never \
  --command -- \
  sh -c 'echo Kubernetes test completed'

# Check the Pod:
kubectl get pod test

# View its logs:
kubectl logs test


#####################################################################
# 12. CREATE A SERVICE WHILE RUNNING A POD
#####################################################################

# Create a Pod and an associated ClusterIP Service:
kubectl run nginx \
  --image=nginx \
  --port=80 \
  --expose

# Explanation:
# --expose creates a ClusterIP Service associated with the Pod.
# --port specifies the port used for the generated Pod and Service.
#
# Check the Pod:
kubectl get pods

# Check the Service:
kubectl get services

# IMPORTANT:
# --expose requires --port.
# The generated Service is ClusterIP by default.
# ClusterIP makes the Service reachable inside the cluster.
#
# It does not automatically expose the application to the internet.


#####################################################################
# 13. SET IMAGE PULL POLICY
#####################################################################

# Always pull the image:
kubectl run nginx \
  --image=nginx:1.27 \
  --image-pull-policy=Always

# Pull only if the image is not already present:
kubectl run nginx \
  --image=nginx:1.27 \
  --image-pull-policy=IfNotPresent

# Never pull the image:
kubectl run nginx \
  --image=nginx:1.27 \
  --image-pull-policy=Never

# Common image pull policies:
#
# Always:
#   Kubernetes attempts to pull the image whenever it starts
#   the container.
#
# IfNotPresent:
#   Kubernetes uses a locally available image if present.
#   Otherwise, it attempts to pull the image.
#
# Never:
#   Kubernetes does not pull the image.
#   The image must already exist on the node.
#
# If --image-pull-policy is omitted:
#   The client does not specify it.
#   Kubernetes applies the server-side defaulting rules.
#
# IMPORTANT:
# The defaulting behavior can depend on the image tag and
# Kubernetes rules. Check the resulting Pod specification.


#####################################################################
# 14. OPTIONS AND FLAGS
#####################################################################

# ---------------------------------------------------------------
# --allow-missing-template-keys
# Default: true
# ---------------------------------------------------------------
#
# Controls how missing fields or map keys are handled in templates.
#
# When true:
#   Ignore errors caused by missing fields or keys in a template.
#
# When false:
#   Missing fields or keys can cause template processing to fail.
#
# Only applies to Go-template and JSONPath output formats.
#
# Example:
kubectl run nginx \
  --image=nginx \
  --dry-run=client \
  -o go-template \
  --template='{{.metadata.name}}'
#
# This option affects template processing, not Pod creation.


# ---------------------------------------------------------------
# --annotations
# ---------------------------------------------------------------
#
# Adds annotations to the Pod.
#
# Annotations store additional metadata as key-value pairs.
#
# Example:
kubectl run nginx \
  --image=nginx \
  --annotations="owner=devops,description=web-server"
#
# Check annotations:
kubectl get pod nginx -o yaml
#
# Labels and annotations are different:
#
# Labels:
#   Used for selecting and grouping resources.
#
# Annotations:
#   Store additional descriptive metadata.
#
# Annotations are not normally used as Service selectors.


# ---------------------------------------------------------------
# --attach
# ---------------------------------------------------------------
#
# Waits for the Pod to start running and attaches to the container.
#
# Example:
kubectl run busybox \
  --image=busybox \
  --restart=Never \
  --attach \
  --command -- \
  sh -c 'echo Hello; sleep 30'
#
# What happens?
# - kubectl waits for the Pod to start.
# - It attaches to the container.
# - Container output can be displayed in your terminal.
#
# Default:
#   false, unless -i/--stdin is specified.
#
# When -i is specified, the default for --attach becomes true.
#
# With --restart=Never, the container process exit code is returned.
#
# Useful when you want to see the output of a short-running command.


# ---------------------------------------------------------------
# --cascade
# Default: background
# ---------------------------------------------------------------
#
# Specifies the deletion cascading strategy for dependent resources.
#
# Available values:
#   background
#   foreground
#   orphan
#
# Example:
kubectl run nginx --image=nginx
#
# The cascade option is primarily relevant when deleting resources.
# It controls what happens to dependent objects.
#
# background:
#   The owner is deleted first; dependents are deleted afterward.
#
# foreground:
#   The owner remains until dependents are deleted.
#
# orphan:
#   Dependents are not deleted as part of the cascading deletion.
#
# IMPORTANT:
# This is not a container restart policy.
# It does not control whether the Pod's container restarts.


# ---------------------------------------------------------------
# --command
# ---------------------------------------------------------------
#
# Treats extra arguments after -- as the container command.
#
# Example:
kubectl run busybox \
  --image=busybox \
  --restart=Never \
  --command -- \
  sh -c 'echo Hello'
#
# Without --command:
#   Extra arguments are used as container args.
#
# With --command:
#   Extra arguments are used as the container command.
#
# Remember:
#   command = overrides image ENTRYPOINT.
#   args    = supplies arguments to the command.


# ---------------------------------------------------------------
# --detach-keys
# Default: ctrl-p,ctrl-q
# ---------------------------------------------------------------
#
# Changes the keyboard sequence used to detach from an attached
# container without stopping it.
#
# Example:
kubectl run busybox \
  --image=busybox \
  -i -t \
  --detach-keys="ctrl-a,ctrl-d"
#
# Default detach sequence:
#   Ctrl + P, followed by Ctrl + Q
#
# Useful when you want to leave an interactive container session
# while keeping the container running.


# ---------------------------------------------------------------
# --dry-run
# Default: none
# ---------------------------------------------------------------
#
# Controls whether the Pod is actually created.
#
# Available values:
#   none
#   client
#   server
#
# none:
#   Actually create the Pod.
#
# client:
#   Generate and print the object locally.
#
# server:
#   Submit the request for server-side processing and validation,
#   without saving the resource.
#
# Examples:
kubectl run nginx --image=nginx --dry-run=client

kubectl run nginx --image=nginx --dry-run=server

kubectl run nginx --image=nginx --dry-run=client -o yaml


# ---------------------------------------------------------------
# --env
# ---------------------------------------------------------------
#
# Sets environment variables inside the container.
#
# Example:
kubectl run nginx \
  --image=nginx \
  --env="APP_ENV=production" \
  --env="APP_PORT=8080"
#
# Multiple environment variables can be specified.
#
# Inside the container:
#   APP_ENV=production
#   APP_PORT=8080
#
# Avoid passing sensitive credentials directly in command history.


# ---------------------------------------------------------------
# --expose
# ---------------------------------------------------------------
#
# Creates a ClusterIP Service associated with the Pod.
#
# Must be used with --port.
#
# Example:
kubectl run nginx \
  --image=nginx \
  --port=80 \
  --expose
#
# This creates:
#   1. A Pod.
#   2. A ClusterIP Service associated with the Pod.
#
# The Service provides a stable network endpoint inside the cluster.


# ---------------------------------------------------------------
# --field-manager
# Default: "kubectl-run"
# ---------------------------------------------------------------
#
# Specifies the manager name used to track field ownership.
#
# Example:
kubectl run nginx \
  --image=nginx \
  --field-manager=my-deployment-tool
#
# Kubernetes tracks which manager owns or manages resource fields.
# This helps with field ownership and server-side apply operations.


# ---------------------------------------------------------------
# --force
# ---------------------------------------------------------------
#
# Immediately removes resources from the API and bypasses graceful
# deletion.
#
# This is primarily relevant to deletion operations.
#
# IMPORTANT:
# --force is not a normal way to start or restart a Pod.
# Immediate deletion can cause inconsistency or data loss.
# It may require confirmation.
#
# Do not use force deletion unless you understand the consequences.


# ---------------------------------------------------------------
# --grace-period
# Default: -1
# ---------------------------------------------------------------
#
# Specifies the number of seconds Kubernetes gives a resource
# to terminate gracefully.
#
# Example:
#   --grace-period=30
#
# Gives the resource up to 30 seconds for graceful termination.
#
# Special behavior:
#   Negative value = use the default termination grace period.
#   1             = request a very short termination period.
#   0             = only permitted with --force.
#
# IMPORTANT:
# This option is relevant to deletion behavior, not normal
# container startup.


# ---------------------------------------------------------------
# -h, --help
# ---------------------------------------------------------------
#
# Displays help information for kubectl run.
#
# Example:
kubectl run --help


# ---------------------------------------------------------------
# --image
# ---------------------------------------------------------------
#
# Specifies the container image to run.
#
# Example:
kubectl run nginx --image=nginx
#
# Example with a version:
kubectl run nginx --image=nginx:1.27
#
# Example with another image:
kubectl run redis --image=redis:7
#
# An image contains the application and its runtime dependencies.
#
# The image must be accessible to the Kubernetes node.
# Private images may require image pull credentials.


# ---------------------------------------------------------------
# --image-pull-policy
# ---------------------------------------------------------------
#
# Controls when Kubernetes pulls the container image.
#
# Values:
#   Always
#   IfNotPresent
#   Never
#
# Example:
kubectl run nginx \
  --image=nginx \
  --image-pull-policy=IfNotPresent
#
# If omitted, the client leaves this field unspecified and the
# API server applies defaulting rules.


# ---------------------------------------------------------------
# -k, --kustomize
# ---------------------------------------------------------------
#
# Processes a Kustomize directory.
#
# Example:
kubectl run nginx --image=nginx -k ./kustomize/
#
# IMPORTANT:
# This flag cannot be used together with:
#   -f, --filename
#   -R, --recursive
#
# For ordinary kubectl run usage, you usually specify the Pod
# directly rather than using Kustomize.


# ---------------------------------------------------------------
# -l, --labels
# ---------------------------------------------------------------
#
# Adds labels to the Pod.
#
# Example:
kubectl run nginx \
  --image=nginx \
  --labels="app=nginx,env=production"
#
# Multiple labels are separated by commas.
#
# If a label key already exists, the supplied value overrides
# the previous value.
#
# Check labels:
kubectl get pod nginx --show-labels
#
# Select the Pod:
kubectl get pods -l app=nginx


# ---------------------------------------------------------------
# --leave-stdin-open
# ---------------------------------------------------------------
#
# Keeps standard input open after the first attach completes.
#
# Example:
kubectl run busybox \
  --image=busybox \
  --restart=Never \
  -i \
  --leave-stdin-open \
  --command -- sh
#
# By default:
#   Standard input is closed after the first attach completes.
#
# When enabled:
#   Standard input remains open.
#
# Useful for interactive or input-driven containers.


# ---------------------------------------------------------------
# -o, --output
# ---------------------------------------------------------------
#
# Specifies the output format.
#
# Supported formats:
#
# json
#   Display the generated or returned object as JSON.
#
# yaml
#   Display the object as YAML.
#
# kyaml
#   Display output using Kubernetes YAML formatting.
#
# name
#   Display the resource name and type.
#
# go-template
#   Format output using a Go template.
#
# go-template-file
#   Read a Go template from a file.
#
# template
#   Use a template format.
#
# templatefile
#   Read a template from a file.
#
# jsonpath
#   Extract fields using JSONPath.
#
# jsonpath-as-json
#   Extract fields and return JSON-formatted output.
#
# jsonpath-file
#   Read JSONPath instructions from a file.
#
# Example:
kubectl run nginx \
  --image=nginx \
  --dry-run=client \
  -o yaml
#
# This generates the Pod YAML without creating it.


# ---------------------------------------------------------------
# --override-type
# Default: merge
# ---------------------------------------------------------------
#
# Specifies how the JSON override is applied.
#
# Available values:
#   json
#   merge
#   strategic
#
# json:
#   Uses JSON Patch operations.
#
# merge:
#   Uses JSON Merge Patch behavior.
#
# strategic:
#   Uses Kubernetes strategic merge patch behavior.
#
# Example:
kubectl run nginx \
  --image=nginx \
  --overrides='{"apiVersion":"v1","spec":{"terminationGracePeriodSeconds":30}}' \
  --override-type=merge
#
# The patch type affects how fields are combined or replaced.
# Be especially careful when overriding arrays such as containers.


# ---------------------------------------------------------------
# --overrides
# ---------------------------------------------------------------
#
# Supplies inline JSON to customize the generated object.
#
# Example:
kubectl run nginx \
  --image=nginx \
  --overrides='{
    "apiVersion": "v1",
    "spec": {
      "terminationGracePeriodSeconds": 30
    }
  }'
#
# The JSON must contain a valid apiVersion.
#
# Use this when you need to set Pod fields that do not have
# dedicated kubectl run flags.
#
# For complicated Pod specifications, generating YAML and editing
# the manifest is often easier.


# ---------------------------------------------------------------
# --pod-running-timeout
# Default: 1m0s
# ---------------------------------------------------------------
#
# Specifies how long kubectl waits for at least one Pod to be running.
#
# Examples:
kubectl run nginx \
  --image=nginx \
  --pod-running-timeout=30s

kubectl run nginx \
  --image=nginx \
  --pod-running-timeout=2m
#
# Accepted duration examples:
#   5s
#   30s
#   2m
#   3h
#
# The value must be greater than zero.
#
# IMPORTANT:
# Running does not necessarily mean Ready.
# A Pod may be running while its application is not yet ready.


# ---------------------------------------------------------------
# --port
# ---------------------------------------------------------------
#
# Specifies the container port.
#
# Example:
kubectl run nginx --image=nginx --port=80
#
# Example:
kubectl run hazelcast \
  --image=hazelcast/hazelcast \
  --port=5701
#
# This sets the container port in the Pod specification.
#
# IMPORTANT:
# --port alone does not create a Service or expose the Pod externally.
# Use --expose when you also want a ClusterIP Service.


# ---------------------------------------------------------------
# --privileged
# ---------------------------------------------------------------
#
# Runs the container in privileged mode.
#
# Example:
kubectl run privileged-test \
  --image=busybox \
  --privileged \
  --restart=Never \
  --command -- sleep 3600
#
# Privileged containers receive significantly elevated access
# to the host and kernel resources.
#
# Possible use cases:
# - Certain low-level system operations.
# - Specialized node troubleshooting.
# - Hardware or kernel-level tasks.
#
# SECURITY WARNING:
# Privileged containers are highly sensitive.
# They can weaken container isolation and increase the risk
# to the entire node.
#
# Use only when absolutely necessary and permitted by cluster
# security policies.


# ---------------------------------------------------------------
# -q, --quiet
# ---------------------------------------------------------------
#
# Suppresses prompt messages.
#
# Example:
kubectl run nginx \
  --image=nginx \
  --quiet
#
# Useful in scripts where you want less interactive output.


# ---------------------------------------------------------------
# -R, --recursive
# ---------------------------------------------------------------
#
# Processes directories recursively.
#
# This option is primarily useful with filename-based resource
# processing.
#
# IMPORTANT:
# kubectl run's main purpose is to generate and create a Pod
# directly. This flag is not normally needed for basic Pod creation.


# ---------------------------------------------------------------
# --restart
# Default: Always
# ---------------------------------------------------------------
#
# Specifies the Pod restart policy.
#
# Legal values:
#   Always
#   OnFailure
#   Never
#
# Always:
#   Kubernetes restarts the container whenever it exits.
#
# OnFailure:
#   Kubernetes restarts the container when it exits unsuccessfully.
#
# Never:
#   Kubernetes does not automatically restart the container
#   after it exits.
#
# Examples:
kubectl run nginx \
  --image=nginx \
  --restart=Always

kubectl run test \
  --image=busybox \
  --restart=OnFailure

kubectl run task \
  --image=busybox \
  --restart=Never \
  --command -- echo "Task completed"
#
# IMPORTANT:
# This is the Pod restartPolicy.
# It does not create a Deployment, Job, or CronJob.
#
# For kubectl run, the Pod is created directly.


# ---------------------------------------------------------------
# --rm
# ---------------------------------------------------------------
#
# Deletes the Pod after it exits.
#
# This option is only valid when attaching to the container,
# such as with --attach or -i/--stdin.
#
# Example:
kubectl run temporary-test \
  --image=busybox \
  --restart=Never \
  -i \
  --rm \
  --command -- sh -c 'echo Temporary test completed'
#
# After the container exits, kubectl deletes the Pod.
#
# Useful for temporary troubleshooting commands.
#
# IMPORTANT:
# Do not use this when you need to inspect the Pod after it exits.


# ---------------------------------------------------------------
# --save-config
# ---------------------------------------------------------------
#
# Saves the configuration in the kubectl.kubernetes.io/last-applied-
# configuration annotation.
#
# Example:
kubectl run nginx \
  --image=nginx \
  --save-config
#
# This can help when you want to manage the object later using
# kubectl apply.
#
# It does not save a YAML file on your computer.
# It stores configuration information in the resource annotation.


# ---------------------------------------------------------------
# --show-managed-fields
# ---------------------------------------------------------------
#
# Includes managedFields when displaying resources in JSON or YAML.
#
# Example:
kubectl run nginx \
  --image=nginx \
  --dry-run=client \
  -o yaml \
  --show-managed-fields
#
# managedFields contains information about field ownership.
# Usually not needed for everyday Pod creation.


# ---------------------------------------------------------------
# -i, --stdin
# ---------------------------------------------------------------
#
# Keeps standard input open on the container.
#
# Example:
kubectl run busybox \
  --image=busybox \
  --restart=Never \
  -i -t
#
# -i allows input to be sent to the container.
#
# Useful for interactive shells and commands that read input.
#
# When -i is specified, --attach defaults to true unless
# explicitly overridden.


# ---------------------------------------------------------------
# --template
# ---------------------------------------------------------------
#
# Specifies a Go-template string or template file.
#
# Used with:
#   -o go-template
#   -o go-template-file
#
# Example:
kubectl run nginx \
  --image=nginx \
  --dry-run=client \
  -o go-template \
  --template='{{.metadata.name}}'
#
# Prints the generated Pod name.
#
# Another example:
kubectl run nginx \
  --image=nginx \
  --dry-run=client \
  -o go-template \
  --template='{{.spec.containers}}'


# ---------------------------------------------------------------
# --timeout
# ---------------------------------------------------------------
#
# Specifies how long to wait before giving up on a delete operation.
#
# Examples:
#   --timeout=30s
#   --timeout=2m
#   --timeout=5m
#
# A value of zero means kubectl determines a timeout based on
# the size of the object.
#
# IMPORTANT:
# This option is related to deletion behavior.
# It is not the same as --pod-running-timeout.
#
# Difference:
#   --pod-running-timeout = Wait for a Pod to become running.
#   --timeout             = Timeout for a delete operation.


# ---------------------------------------------------------------
# -t, --tty
# ---------------------------------------------------------------
#
# Allocates a terminal (TTY) for the container.
#
# Example:
kubectl run busybox \
  --image=busybox \
  --restart=Never \
  -i -t \
  --command -- sh
#
# -t provides terminal behavior.
# -i keeps standard input open.
#
# Commonly used together for interactive shells.


# ---------------------------------------------------------------
# --wait
# ---------------------------------------------------------------
#
# Waits for resources to be gone before returning.
#
# This includes waiting for finalizers to complete.
#
# Finalizers are mechanisms that allow Kubernetes controllers
# to perform cleanup before an object is fully deleted.
#
# IMPORTANT:
# This option concerns waiting for deletion.
# It does not mean waiting for the Pod to become Ready.
#
# Do not confuse it with --pod-running-timeout.


#####################################################################
# 15. COMMON POD CREATION SCENARIOS
#####################################################################

# Scenario 1:
# Create a simple Nginx Pod:
kubectl run nginx --image=nginx


# Scenario 2:
# Create a Pod with a specific image version:
kubectl run nginx --image=nginx:1.27


# Scenario 3:
# Create a Pod with environment variables:
kubectl run app \
  --image=nginx \
  --env="APP_ENV=production"


# Scenario 4:
# Create a Pod with labels:
kubectl run nginx \
  --image=nginx \
  --labels="app=nginx,env=prod"


# Scenario 5:
# Create a Pod and a ClusterIP Service:
kubectl run nginx \
  --image=nginx \
  --port=80 \
  --expose


# Scenario 6:
# Create an interactive BusyBox Pod:
kubectl run busybox \
  --image=busybox \
  --restart=Never \
  -i -t \
  --command -- sh


# Scenario 7:
# Run a temporary command and delete the Pod afterward:
kubectl run temporary-task \
  --image=busybox \
  --restart=Never \
  -i --rm \
  --command -- sh -c 'echo Done'


# Scenario 8:
# Generate YAML without creating a Pod:
kubectl run nginx \
  --image=nginx \
  --dry-run=client \
  -o yaml


#####################################################################
# 16. POD VS DEPLOYMENT VS JOB
#####################################################################

# kubectl run:
kubectl run nginx --image=nginx
#
# Creates a Pod directly.


# Create a Deployment:
kubectl create deployment nginx --image=nginx
#
# Creates a Deployment that manages Pods.
# The Deployment controller maintains the desired number of replicas.


# Create a Job:
kubectl create job task --image=busybox \
  -- sh -c 'echo Task completed'
#
# Creates a Job for a task that should run to completion.
#
# Remember:
#
# Pod:
#   Runs one or more containers.
#
# Deployment:
#   Manages replicated application Pods.
#
# Job:
#   Manages Pods that perform tasks until completion.


#####################################################################
# 17. VERIFY AND MANAGE THE CREATED POD
#####################################################################

# List Pods:
kubectl get pods

# List Pods with additional information:
kubectl get pods -o wide

# Display labels:
kubectl get pods --show-labels

# Describe a Pod:
kubectl describe pod nginx

# View Pod YAML:
kubectl get pod nginx -o yaml

# View logs:
kubectl logs nginx

# Follow logs:
kubectl logs -f nginx

# Execute a command inside a running container:
kubectl exec -it nginx -- sh

# Delete the Pod:
kubectl delete pod nginx


#####################################################################
# 18. IMPORTANT PRODUCTION AND SECURITY NOTES
#####################################################################

# 1. kubectl run creates a Pod directly, not a Deployment.
#
# 2. A standalone Pod is not automatically recreated if it is deleted.
#
# 3. --port does not expose a Pod outside the cluster.
#
# 4. Use --expose together with --port to create a ClusterIP Service.
#
# 5. Use Secrets instead of plain environment variables for sensitive
#    credentials.
#
# 6. Avoid privileged containers unless absolutely necessary.
#
# 7. Prefer specific image versions instead of relying on latest.
#
# 8. Use --dry-run=client -o yaml to generate a manifest before
#    creating complicated Pods.
#
# 9. Use Deployments for applications that need managed replicas
#    and self-healing.
#
# 10. Use Jobs for tasks that should run to completion.
#
# 11. Running does not necessarily mean Ready.
#     Check readiness separately using kubectl get pods.
#
# 12. Interactive Pods can exit when their shell or command exits.


#####################################################################
# 19. QUICK REFERENCE
#####################################################################

# Create Nginx Pod:
kubectl run nginx --image=nginx

# Create Pod with image version:
kubectl run nginx --image=nginx:1.27

# Create Pod with port:
kubectl run nginx --image=nginx --port=80

# Create Pod with environment variable:
kubectl run nginx --image=nginx --env="APP_ENV=production"

# Create Pod with labels:
kubectl run nginx --image=nginx --labels="app=nginx"

# Create Pod and Service:
kubectl run nginx --image=nginx --port=80 --expose

# Create Pod with Never restart policy:
kubectl run busybox --image=busybox --restart=Never

# Create interactive Pod:
kubectl run busybox --image=busybox -i -t --restart=Never

# Run a custom command:
kubectl run test --image=busybox --restart=Never \
  --command -- echo "Hello Kubernetes"

# Generate YAML:
kubectl run nginx --image=nginx --dry-run=client -o yaml

# Generate and save YAML:
kubectl run nginx --image=nginx \
  --dry-run=client -o yaml > nginx.yaml

# Create a temporary Pod and remove it after exit:
kubectl run test --image=busybox --restart=Never \
  -i --rm --command -- echo "Temporary test"

# Check Pods:
kubectl get pods

# Delete Pod:
kubectl delete pod nginx

# Get help:
kubectl run --help


#####################################################################
# END OF KUBECTL RUN GUIDE
#####################################################################
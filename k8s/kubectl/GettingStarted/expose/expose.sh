#!/bin/bash

###############################################################################
# KUBECTL EXPOSE
#
# PURPOSE:
# Expose an existing Kubernetes resource as a new Kubernetes Service.
#
# kubectl expose can create a Service for:
#   - Pod
#   - ReplicationController
#   - Deployment
#   - ReplicaSet
#   - Existing Service
#
# WHY DO WE NEED IT?
#
# Pods can be recreated and their IP addresses can change.
# A Kubernetes Service provides a stable network endpoint for accessing
# application Pods.
#
# Example:
# Your application runs inside an nginx Pod on container port 8000.
# You want other applications to access it through Service port 80.
#
# kubectl expose creates a Service that forwards traffic to the selected Pods.
#
# IMPORTANT:
# - This command creates a new Service.
# - It does not create a Deployment or Pod.
# - The Service uses labels to identify the Pods it should send traffic to.
###############################################################################


###############################################################################
# 1. BASIC SYNTAX
###############################################################################

# General syntax:
kubectl expose TYPE NAME

# Alternative syntax:
kubectl expose -f FILENAME

# TYPE:
# The Kubernetes resource type to expose.
#
# NAME:
# The name of the existing resource.
#
# FILENAME:
# A saved file identifying the resource to expose.
#
# Supported resource types and short names:
#
# pod (po)
#   Individual Pod.
#
# service (svc)
#   Existing Service.
#
# replicationcontroller (rc)
#   ReplicationController.
#
# deployment (deploy)
#   Deployment.
#
# replicaset (rs)
#   ReplicaSet.
#
# Resource names are case-insensitive.


###############################################################################
# 2. UNDERSTANDING SERVICE PORTS
###############################################################################

# Before using kubectl expose, understand these three important ports:
#
# PORT:
# The port exposed by the Service.
#
# TARGET-PORT:
# The port on the selected Pod/container where traffic should be sent.
#
# NODEPORT:
# A port opened on Kubernetes nodes for NodePort Services.
#
# Example:
#
# Service:
#   port: 80
#   targetPort: 8000
#
# Meaning:
# Client sends traffic to Service port 80.
# Service forwards traffic to the selected Pod on port 8000.
#
# Traffic flow:
#
# Client
#   |
#   | Port 80
#   v
# Kubernetes Service
#   |
#   | Port 8000
#   v
# Application Pod
#   |
#   v
# Container


###############################################################################
# 3. EXPOSE A REPLICATIONCONTROLLER
###############################################################################

# Example from the documentation:
kubectl expose rc nginx --port=80 --target-port=8000

# Explanation:
#
# rc nginx:
#   Selects the ReplicationController named nginx.
#
# --port=80:
#   Creates a Service listening on port 80.
#
# --target-port=8000:
#   Sends traffic to the application on Pod port 8000.
#
# Result:
# A new Service is created for the Pods managed by the nginx
# ReplicationController.
#
# Practical scenario:
# Your ReplicationController maintains multiple nginx Pods.
# You want to access them through one stable Service endpoint.


###############################################################################
# 4. EXPOSE A RESOURCE USING A YAML FILE
###############################################################################

# Example:
kubectl expose -f nginx-controller.yaml --port=80 --target-port=8000

# -f:
#   Specifies the saved resource configuration file.
#
# nginx-controller.yaml:
#   File identifying the ReplicationController to expose.
#
# --port=80:
#   Service port.
#
# --target-port=8000:
#   Application port inside the selected Pods.
#
# Practical scenario:
# You have a ReplicationController configuration saved in YAML.
# Instead of specifying its type and name manually, you identify it
# through the file.


###############################################################################
# 5. EXPOSE A POD
###############################################################################

# Example:
kubectl expose pod valid-pod --port=444 --name=frontend

# Explanation:
#
# pod valid-pod:
#   Selects the Pod named valid-pod.
#
# --port=444:
#   Service listens on port 444.
#
# --name=frontend:
#   Names the newly created Service frontend.
#
# Example:
kubectl get pods
kubectl expose pod valid-pod --port=444 --name=frontend
kubectl get services

# IMPORTANT:
# The Service uses the Pod's labels as its selector by default.
# The Pod must have suitable labels for the Service to select it.
#
# A Service can exist without selecting any Pods.
# In that case, it will not have usable Pod endpoints.


###############################################################################
# 6. EXPOSE AN EXISTING SERVICE
###############################################################################

# Example:
kubectl expose service nginx \
    --port=443 \
    --target-port=8443 \
    --name=nginx-https

# Explanation:
#
# service nginx:
#   Uses the existing Service named nginx as the source resource.
#
# --port=443:
#   New Service listens on port 443.
#
# --target-port=8443:
#   Sends traffic to the selected Pods on port 8443.
#
# --name=nginx-https:
#   Names the newly created Service nginx-https.
#
# Practical scenario:
# You want to create another Service using the selector from an existing
# Service but expose a different port.
#
# IMPORTANT:
# This creates another Service. It does not modify the original Service.


###############################################################################
# 7. EXPOSE A REPLICATIONCONTROLLER USING UDP
###############################################################################

# Example:
kubectl expose rc streamer \
    --port=4100 \
    --protocol=UDP \
    --name=video-stream

# Explanation:
#
# rc streamer:
#   Selects the ReplicationController named streamer.
#
# --port=4100:
#   Service port is 4100.
#
# --protocol=UDP:
#   Uses UDP instead of the default TCP protocol.
#
# --name=video-stream:
#   Names the new Service video-stream.
#
# Practical scenario:
# Your application handles streaming traffic using UDP.
# You want a Service that forwards UDP traffic to the application Pods.


###############################################################################
# 8. EXPOSE A REPLICASET
###############################################################################

# Example:
kubectl expose rs nginx --port=80 --target-port=8000

# rs nginx:
#   Selects the ReplicaSet named nginx.
#
# --port=80:
#   Service port.
#
# --target-port=8000:
#   Container/application port.
#
# The new Service uses the ReplicaSet's selector to identify Pods.
#
# IMPORTANT:
# The ReplicaSet selector must be convertible into a Service-compatible
# equality-based selector.


###############################################################################
# 9. EXPOSE A DEPLOYMENT
###############################################################################

# Example:
kubectl expose deployment nginx --port=80 --target-port=8000

# deployment nginx:
#   Selects the Deployment named nginx.
#
# --port=80:
#   Service port.
#
# --target-port=8000:
#   Port on the selected Pods.
#
# Practical scenario:
# You have an nginx Deployment with multiple replicas.
# You want one Service to distribute traffic across its Pods.
#
# IMPORTANT:
# A Deployment or ReplicaSet can be exposed only when its selector can
# be converted into a Service-compatible selector.
#
# In particular, the selector must contain only the matchLabels component.
# A selector using matchExpressions cannot be represented directly as a
# Service selector by this command.


###############################################################################
# 10. --port
###############################################################################

# Option:
# --port string
#
# Specifies the port on which the new Service should serve traffic.
#
# Example:
kubectl expose deployment nginx --port=80

# The Service listens on port 80.
#
# Example with a different port:
kubectl expose deployment nginx --port=8080

# IMPORTANT:
# If --port is not specified, kubectl copies the port from the resource
# being exposed when available.
#
# If the exposed resource has multiple ports and --port is omitted,
# all those ports are reused by the new Service.
#
# Example:
kubectl expose deployment nginx --name=nginx-service
#
# If the source resource has multiple ports, the generated Service
# can include all of them.


###############################################################################
# 11. --target-port
###############################################################################

# Option:
# --target-port string
#
# Specifies the port on the selected Pod/container where Service traffic
# should be directed.
#
# It can be:
#   - A port number.
#   - A named container port.
#
# Example using a number:
kubectl expose deployment nginx \
    --port=80 \
    --target-port=8000

# Traffic flow:
# Service port 80 --> Pod port 8000.
#
# Example using a named port:
kubectl expose deployment nginx \
    --port=80 \
    --target-port=http

# Here, http refers to a named container port defined in the Pod template.
#
# Example container definition:
#
# containers:
#   - name: nginx
#     image: nginx
#     ports:
#       - name: http
#         containerPort: 8000
#
# IMPORTANT:
# --target-port is optional.
# If omitted, it defaults to the Service port.
#
# Example:
kubectl expose deployment nginx --port=80
#
# In this example, the target port defaults to 80.


###############################################################################
# 12. --protocol
###############################################################################

# Option:
# --protocol string
#
# Specifies the network protocol used by the Service port.
#
# Supported values:
#   TCP
#   UDP
#   SCTP
#
# Default:
# TCP
#
# Example: TCP (default).
kubectl expose deployment nginx \
    --port=80 \
    --protocol=TCP

# Example: UDP.
kubectl expose deployment streamer \
    --port=4100 \
    --protocol=UDP

# Example: SCTP.
kubectl expose deployment my-app \
    --port=5000 \
    --protocol=SCTP

# Practical scenarios:
#
# TCP:
#   Common web applications, HTTP and database connections.
#
# UDP:
#   DNS, streaming and other UDP-based applications.
#
# SCTP:
#   Applications that specifically require the SCTP transport protocol.


###############################################################################
# 13. --name
###############################################################################

# Option:
# --name string
#
# Specifies the name of the newly created Service.
#
# Example:
kubectl expose deployment nginx \
    --port=80 \
    --name=frontend-service

# The new Service will be named frontend-service.
#
# If --name is not provided, kubectl derives the name from the
# resource being exposed.
#
# Practical scenario:
# You want to create multiple Services based on the same application
# resource, each with a different name.


###############################################################################
# 14. --type
###############################################################################

# Option:
# --type string
#
# Specifies the type of Kubernetes Service to create.
#
# Default:
# ClusterIP
#
# Supported values:
#
# ClusterIP:
#   Exposes the Service using an internal cluster IP.
#   Normally accessible only from inside the cluster.
#
# NodePort:
#   Exposes the Service on a port of each eligible node.
#   Can be accessed using:
#       NODE-IP:NODE-PORT
#
# LoadBalancer:
#   Requests an external load balancer through the configured
#   cloud or load-balancer integration.
#
# ExternalName:
#   Maps the Service to an external DNS name.
#   It does not select Pods in the normal way.
#
# Example: ClusterIP (default).
kubectl expose deployment nginx \
    --port=80 \
    --type=ClusterIP

# Example: NodePort.
kubectl expose deployment nginx \
    --port=80 \
    --type=NodePort

# Example: LoadBalancer.
kubectl expose deployment nginx \
    --port=80 \
    --type=LoadBalancer

# Example: ExternalName.
kubectl expose service external-service \
    --type=ExternalName

# IMPORTANT:
# ExternalName requires an appropriate externalName DNS target.
# Use a suitable Service configuration or override when setting it up.
#
# Practical scenarios:
#
# ClusterIP:
#   Internal communication between applications.
#
# NodePort:
#   Access through a Kubernetes node's IP and allocated port.
#
# LoadBalancer:
#   Expose an application through an external load balancer.
#
# ExternalName:
#   Provide a Kubernetes Service DNS name that aliases an external hostname.


###############################################################################
# 15. --cluster-ip
###############################################################################

# Option:
# --cluster-ip string
#
# Specifies the ClusterIP address assigned to the Service.
#
# Possible values:
#
# Empty:
#   Kubernetes automatically allocates a ClusterIP.
#
# A valid IP address:
#   Requests a specific Service IP address.
#
# None:
#   Creates a headless Service.
#
# Example: Automatically allocate ClusterIP.
kubectl expose deployment nginx \
    --port=80 \
    --cluster-ip=""

# Example: Request a specific ClusterIP.
kubectl expose deployment nginx \
    --port=80 \
    --cluster-ip=10.96.10.50

# Example: Create a headless Service.
kubectl expose deployment nginx \
    --port=80 \
    --cluster-ip=None

# WHAT IS A HEADLESS SERVICE?
#
# A normal Service has a ClusterIP.
# A headless Service does not have a virtual ClusterIP.
#
# Headless Services are commonly used when applications need direct
# discovery of individual Pods through DNS.
#
# IMPORTANT:
# A manually requested ClusterIP must be available and valid for the
# cluster's Service IP range.
#
# Headless Service behavior is commonly used with StatefulSets.


###############################################################################
# 16. --external-ip
###############################################################################

# Option:
# --external-ip string
#
# Specifies an additional external IP address for the Service.
#
# This IP address is not managed by Kubernetes.
#
# If the IP is routed to a Kubernetes node, the Service can accept traffic
# through this IP in addition to its generated Service IP.
#
# Example:
kubectl expose deployment nginx \
    --port=80 \
    --external-ip=203.0.113.10

# Practical scenario:
# Your network administrator has configured an external IP address
# and routed it to a Kubernetes node.
# You want the Service to accept traffic through that address.
#
# IMPORTANT:
# Setting --external-ip does not automatically allocate or configure
# the external IP.
# Network routing must already be configured correctly.


###############################################################################
# 17. --load-balancer-ip
###############################################################################

# Option:
# --load-balancer-ip string
#
# Requests a specific IP address for a LoadBalancer Service.
#
# Example:
kubectl expose deployment nginx \
    --port=80 \
    --type=LoadBalancer \
    --load-balancer-ip=203.0.113.20

# Practical scenario:
# Your infrastructure provider supports assigning a requested IP
# to a load balancer.
#
# If no IP is specified:
# A provider-specific ephemeral IP may be allocated.
#
# IMPORTANT:
# This option depends on the cloud provider or load-balancer
# implementation.
# Specifying an IP does not guarantee that it will be assigned.
#
# Note:
# The behavior of requested load-balancer IPs varies between providers
# and Kubernetes implementations.


###############################################################################
# 18. --selector
###############################################################################

# Option:
# --selector string
#
# Specifies the label selector used by the new Service to find Pods.
#
# If empty:
# kubectl infers the selector from the resource being exposed.
#
# Only equality-based selector requirements are supported.
#
# Example:
kubectl expose deployment nginx \
    --port=80 \
    --selector=app=nginx

# The Service selects Pods with:
#   app=nginx
#
# Example using multiple labels:
kubectl expose deployment nginx \
    --port=80 \
    --selector='app=nginx,environment=production'

# The Service selects Pods matching both:
#   app=nginx
#   environment=production
#
# Practical scenario:
# You want a Service to select only production Pods.
#
# IMPORTANT:
# The Service selector must match the labels on the intended Pods.
# If it does not match any Pods, the Service will have no usable endpoints.
#
# Supported selector requirements are equality-based.
# Do not assume set-based selector expressions such as "in" are supported.


###############################################################################
# 19. --labels
###############################################################################

# Option:
# -l, --labels string
#
# Adds labels to the newly created Service itself.
#
# IMPORTANT:
# These labels are different from the Service selector.
#
# --labels:
#   Labels attached to the Service object.
#
# --selector:
#   Labels used to find the Pods that receive traffic.
#
# Example:
kubectl expose deployment nginx \
    --port=80 \
    --labels='team=platform,environment=production'

# The new Service receives:
#   team=platform
#   environment=production
#
# Example using both labels and selector:
kubectl expose deployment nginx \
    --port=80 \
    --labels='team=platform' \
    --selector='app=nginx'

# The Service object gets the label:
#   team=platform
#
# The Service selects Pods matching:
#   app=nginx
#
# Practical scenario:
# Your organization wants to organize Services using team and environment
# labels while selecting application Pods using app labels.


###############################################################################
# 20. --session-affinity
###############################################################################

# Option:
# --session-affinity string
#
# Specifies the session affinity behavior of the Service.
#
# Supported values:
#
# None:
#   No client-IP-based session affinity.
#
# ClientIP:
#   Routes requests from the same client IP to the same Pod,
#   subject to the Service's session-affinity configuration.
#
# Default:
# None
#
# Example: No session affinity.
kubectl expose deployment nginx \
    --port=80 \
    --session-affinity=None

# Example: Client IP session affinity.
kubectl expose deployment nginx \
    --port=80 \
    --session-affinity=ClientIP

# Practical scenario:
# Your application stores session information locally in a Pod.
# You want requests from the same client IP to continue reaching
# the same backend Pod.
#
# IMPORTANT:
# ClientIP affinity is not a replacement for proper shared session storage.
# It also does not guarantee that a Pod will remain available.


###############################################################################
# 21. --dry-run
###############################################################################

# Option:
# --dry-run string[="unchanged"]
#
# Default:
# none
#
# Controls whether the Service is actually created.
#
# Supported values:
#
# none:
#   Normal operation.
#   Creates the Service.
#
# client:
#   Generates and prints the object locally.
#   Does not send it to the API server.
#
# server:
#   Sends the request to the API server for validation/processing
#   without persisting the resource.
#
# Example: Client-side dry run.
kubectl expose deployment nginx \
    --port=80 \
    --dry-run=client

# Displays the Service object that would be created.
# Does not create the Service.
#
# Example: Server-side dry run.
kubectl expose deployment nginx \
    --port=80 \
    --dry-run=server

# Sends the request to the server without saving the new Service.
#
# Example: Normal creation.
kubectl expose deployment nginx \
    --port=80 \
    --dry-run=none

# Actually creates the Service.
#
# Practical scenario:
# You want to inspect the generated Service YAML before creating it.
#
# Recommended:
kubectl expose deployment nginx \
    --port=80 \
    --dry-run=client \
    -o yaml
#
# IMPORTANT:
# Dry-run does not persist the Service.
# Server-side dry-run can validate against server behavior, but it
# does not save the resource.


###############################################################################
# 22. --field-manager
###############################################################################

# Option:
# --field-manager string
#
# Default:
# kubectl-expose
#
# Specifies the manager name used to track field ownership.
#
# Example:
kubectl expose deployment nginx \
    --port=80 \
    --field-manager=my-service-manager

# Practical scenario:
# Your team uses different tools to manage Kubernetes resources.
# You want to identify which manager created or manages particular fields.
#
# Field ownership information is especially relevant to server-side apply.


###############################################################################
# 23. --save-config
###############################################################################

# Option:
# --save-config
#
# Saves the configuration of the created Service in the
# kubectl.kubernetes.io/last-applied-configuration annotation.
#
# Example:
kubectl expose deployment nginx \
    --port=80 \
    --save-config

# Practical scenario:
# You create a Service using kubectl expose and plan to manage it
# with kubectl apply later.
#
# The annotation stores the last-applied configuration.
#
# IMPORTANT:
# This does not save a YAML file on your computer.
# It stores configuration information in an annotation on the Service.


###############################################################################
# 24. --output / -o
###############################################################################

# Option:
# -o, --output string
#
# Specifies the output format.
#
# Supported values:
#
# json:
#   JSON output.
#
# yaml:
#   YAML output.
#
# kyaml:
#   Kubernetes YAML-oriented output format.
#
# name:
#   Resource name output.
#
# go-template:
#   Uses a Go template string.
#
# go-template-file:
#   Uses a Go template file.
#
# template:
#   Uses a template string.
#
# templatefile:
#   Uses a template file.
#
# jsonpath:
#   Uses a JSONPath expression.
#
# jsonpath-as-json:
#   Uses JSONPath and formats the result as JSON.
#
# jsonpath-file:
#   Uses a JSONPath expression from a file.
#
# Example: Display the generated Service as YAML.
kubectl expose deployment nginx \
    --port=80 \
    --dry-run=client \
    -o yaml

# Example: Display as JSON.
kubectl expose deployment nginx \
    --port=80 \
    --dry-run=client \
    -o json

# Example: Display only the resource name.
kubectl expose deployment nginx \
    --port=80 \
    --dry-run=client \
    -o name

# Practical scenario:
# You want to generate a Service manifest, inspect it, and save it
# for later use.
#
# Example:
kubectl expose deployment nginx \
    --port=80 \
    --dry-run=client \
    -o yaml > nginx-service.yaml

# IMPORTANT:
# The above command generates YAML locally.
# It does not create the Service in the cluster.


###############################################################################
# 25. --override-type
###############################################################################

# Option:
# --override-type string
#
# Default:
# merge
#
# Specifies the method used to apply an override to the generated object.
#
# Supported values:
#
# json:
#   Uses JSON patch behavior.
#
# merge:
#   Uses JSON Merge Patch behavior.
#
# strategic:
#   Uses Kubernetes strategic merge patch behavior.
#
# Example:
kubectl expose deployment nginx \
    --port=80 \
    --overrides='{"apiVersion":"v1","kind":"Service","metadata":{"labels":{"team":"platform"}}}' \
    --override-type=merge

# Practical scenario:
# You want to customize the generated Service object beyond the
# standard expose flags.
#
# IMPORTANT:
# This option controls how --overrides is applied.
# It does not independently create an override.


###############################################################################
# 26. --overrides
###############################################################################

# Option:
# --overrides string
#
# Specifies inline JSON used to override the generated Service object.
#
# The override must provide a valid apiVersion field.
#
# Example:
kubectl expose deployment nginx \
    --port=80 \
    --overrides='{"apiVersion":"v1","kind":"Service","metadata":{"labels":{"team":"platform"}}}'

# The generated Service receives the additional metadata label.
#
# Example: Override Service type.
kubectl expose deployment nginx \
    --port=80 \
    --overrides='{"apiVersion":"v1","kind":"Service","spec":{"type":"NodePort"}}'

# Practical scenario:
# You want to customize fields that are not directly covered by
# the basic expose command options.
#
# IMPORTANT:
# --overrides must contain valid JSON.
# The generated object must remain a valid Kubernetes resource.
#
# --override-type controls how the override is applied.


###############################################################################
# 27. --allow-missing-template-keys
###############################################################################

# Option:
# --allow-missing-template-keys
#
# Default:
# true
#
# If true, ignore errors in templates when a field or map key is missing.
#
# Applies only to:
#   - Go template output formats.
#   - JSONPath output formats.
#
# Example:
kubectl expose deployment nginx \
    --port=80 \
    --dry-run=client \
    -o go-template \
    --allow-missing-template-keys=true

# true:
#   Missing template fields or keys are ignored.
#
# false:
#   Missing template fields or keys can produce errors.
#
# This option is not important when using normal YAML output.


###############################################################################
# 28. --template
###############################################################################

# Option:
# --template string
#
# Specifies a Go template string or path to a template file.
#
# Used with:
#   -o go-template
#   -o go-template-file
#
# Example:
kubectl expose deployment nginx \
    --port=80 \
    --dry-run=client \
    -o go-template \
    --template='{{.metadata.name}}'

# This displays the name of the generated Service.
#
# Example using a template file:
kubectl expose deployment nginx \
    --port=80 \
    --dry-run=client \
    -o go-template-file \
    --template=./service-template.txt

# Practical scenario:
# You want to extract or format selected information from the
# generated Service object.


###############################################################################
# 29. --show-managed-fields
###############################################################################

# Option:
# --show-managed-fields
#
# If true, includes managedFields when printing resources in JSON or YAML.
#
# managedFields contains information about field ownership.
#
# Example:
kubectl expose deployment nginx \
    --port=80 \
    --dry-run=client \
    -o yaml \
    --show-managed-fields

# Practical scenario:
# You want to inspect which manager owns particular fields in the
# generated object.
#
# Without this option, managedFields are normally omitted from output.


###############################################################################
# 30. -k / --kustomize
###############################################################################

# Option:
# -k, --kustomize string
#
# Processes a Kustomize directory.
#
# Example:
kubectl expose -k ./application/

# The directory should contain a kustomization.yaml file.
#
# IMPORTANT:
# --kustomize cannot be combined with:
#   -f / --filename
#   -R / --recursive


###############################################################################
# 31. -R / --recursive
###############################################################################

# Option:
# -R, --recursive
#
# Processes the directory specified using -f / --filename recursively.
#
# Example:
kubectl expose -f ./manifests/ -R

# Useful when resource files are stored in nested directories.
#
# IMPORTANT:
# This option is used with -f / --filename.
# It cannot be combined with -k / --kustomize.


###############################################################################
# 32. -h / --help
###############################################################################

# Option:
# -h, --help
#
# Displays help information for kubectl expose.
#
# Example:
kubectl expose --help


###############################################################################
# 33. IMPORTANT: HOW SERVICE SELECTORS WORK
###############################################################################

# A Service uses a selector to identify the Pods that should receive traffic.
#
# Example Deployment Pod labels:
#
# metadata:
#   labels:
#     app: nginx
#
# A Service selector might be:
#
# selector:
#   app: nginx
#
# Kubernetes finds Pods with the matching label.
#
# Example:
kubectl get pods --show-labels

# Expose the Deployment:
kubectl expose deployment nginx --port=80

# Inspect the new Service:
kubectl describe service nginx

# Check its endpoints:
kubectl get endpoints nginx

# On Kubernetes versions where EndpointSlice is preferred:
kubectl get endpointslices

# IMPORTANT:
# If the Service selector does not match the Pod labels,
# the Service may have no endpoints.
#
# A Service does not automatically select every Pod in the cluster.


###############################################################################
# 34. IMPORTANT: DEPLOYMENT AND REPLICASET SELECTORS
###############################################################################

# Deployments and ReplicaSets use selectors to identify their Pods.
#
# A Service supports equality-based label selectors.
#
# Example compatible selector:
#
# selector:
#   matchLabels:
#     app: nginx
#
# This can be represented as:
#
# selector:
#   app: nginx
#
# However, a selector containing matchExpressions cannot be directly
# converted into the Service selector format by kubectl expose.
#
# Example:
#
# selector:
#   matchExpressions:
#     - key: app
#       operator: In
#       values:
#         - nginx
#
# IMPORTANT:
# kubectl expose may fail if the Deployment or ReplicaSet selector
# cannot be converted to a Service-compatible selector.


###############################################################################
# 35. COMMON REAL-WORLD WORKFLOWS
###############################################################################

# WORKFLOW 1:
# Expose an nginx Deployment internally.
#
# Step 1: Create the Deployment.
kubectl create deployment nginx --image=nginx
#
# Step 2: Create a Service.
kubectl expose deployment nginx --port=80 --target-port=80
#
# Step 3: Check the Service.
kubectl get services
#
# Step 4: Inspect the Service.
kubectl describe service nginx
#
# The Service uses ClusterIP by default.


# WORKFLOW 2:
# Expose a Deployment using NodePort.
kubectl expose deployment nginx \
    --port=80 \
    --target-port=80 \
    --type=NodePort
#
# Check the assigned NodePort:
kubectl get service nginx
#
# The Service can be accessed using:
# NODE-IP:NODE-PORT
#
# Make sure network access and firewall rules permit the traffic.


# WORKFLOW 3:
# Expose an application through LoadBalancer.
kubectl expose deployment nginx \
    --port=80 \
    --target-port=80 \
    --type=LoadBalancer
#
# Check the Service:
kubectl get services
#
# An external address may appear when the load-balancer integration
# provisions it.


# WORKFLOW 4:
# Generate Service YAML without creating the Service.
kubectl expose deployment nginx \
    --port=80 \
    --target-port=8000 \
    --dry-run=client \
    -o yaml > nginx-service.yaml
#
# Inspect the generated file:
cat nginx-service.yaml
#
# Create the Service later:
kubectl apply -f nginx-service.yaml


# WORKFLOW 5:
# Create a Service with custom labels and selector.
kubectl expose deployment nginx \
    --port=80 \
    --labels='team=platform,environment=production' \
    --selector='app=nginx'
#
# The Service receives team and environment labels.
# It selects Pods with app=nginx.


###############################################################################
# 36. QUICK REFERENCE
###############################################################################

# Expose a Pod:
kubectl expose pod nginx --port=80

# Expose a Deployment:
kubectl expose deployment nginx --port=80

# Expose a ReplicaSet:
kubectl expose rs nginx --port=80

# Expose a ReplicationController:
kubectl expose rc nginx --port=80

# Expose an existing Service:
kubectl expose service nginx --port=443 --name=nginx-https

# Specify target port:
kubectl expose deployment nginx --port=80 --target-port=8000

# Specify protocol:
kubectl expose deployment nginx --port=4100 --protocol=UDP

# Specify Service name:
kubectl expose deployment nginx --port=80 --name=frontend

# Create NodePort Service:
kubectl expose deployment nginx --port=80 --type=NodePort

# Create LoadBalancer Service:
kubectl expose deployment nginx --port=80 --type=LoadBalancer

# Create headless Service:
kubectl expose deployment nginx --port=80 --cluster-ip=None

# Specify selector:
kubectl expose deployment nginx --port=80 --selector=app=nginx

# Add labels to the Service:
kubectl expose deployment nginx --port=80 --labels=team=platform

# Set session affinity:
kubectl expose deployment nginx --port=80 --session-affinity=ClientIP

# Preview generated YAML:
kubectl expose deployment nginx --port=80 --dry-run=client -o yaml

# Save generated YAML:
kubectl expose deployment nginx --port=80 --dry-run=client -o yaml > service.yaml

# Save last-applied configuration:
kubectl expose deployment nginx --port=80 --save-config

# Display help:
kubectl expose --help


###############################################################################
# 37. IMPORTANT DIFFERENCES: expose vs create service vs apply
###############################################################################

# kubectl expose:
# Creates a Service based on an existing resource's selector.
#
# Example:
kubectl expose deployment nginx --port=80

# kubectl create service:
# Creates a Service using the Service type and options you specify.
#
# Example:
kubectl create service clusterip nginx --tcp=80:80

# kubectl apply:
# Creates or updates a Service using a YAML/JSON manifest.
#
# Example:
kubectl apply -f service.yaml
#
# Remember:
#
# expose = Build a Service using an existing resource.
# create = Create a Service using explicit command options.
# apply  = Create or update a Service from configuration.


###############################################################################
# FINAL REMINDER
###############################################################################

# kubectl expose is useful when an application already exists in Kubernetes
# and you want to make it accessible through a Service.
#
# Recommended workflow:
#
#   1. Check the existing resource:
#        kubectl get deployments
#
#   2. Check its labels:
#        kubectl get pods --show-labels
#
#   3. Expose the resource:
#        kubectl expose deployment nginx --port=80 --target-port=8000
#
#   4. Verify the Service:
#        kubectl get services
#
#   5. Inspect its configuration:
#        kubectl describe service nginx
#
#   6. Check whether it selects Pods:
#        kubectl get endpoints nginx
#
# IMPORTANT:
# A Service needs a correct selector and matching Pods to route traffic.
#
# Remember the port relationship:
#
#   Service port = Port clients connect to.
#   Target port  = Port receiving traffic on the selected Pod.
#
# Default Service type:
#   ClusterIP
#
# Default protocol:
#   TCP
###############################################################################
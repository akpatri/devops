#!/bin/bash

###############################################################################
# KUBECTL PORT-FORWARD
#
# PURPOSE:
# Forward a port on your local computer to a port inside a Kubernetes Pod.
#
# This allows you to access an application running inside Kubernetes
# without exposing it through a Kubernetes Service, NodePort or LoadBalancer.
#
# EXAMPLE:
# Your application runs inside a Pod on port 8080.
# You want to access it from your laptop using localhost:8080.
#
# kubectl port-forward creates a temporary connection:
#
# Your Computer                         Kubernetes Cluster
#
# localhost:8080  ------------------>   Pod:8080
#
# You can then open:
# http://localhost:8080
#
# IMPORTANT:
# - Port forwarding runs only while the command is running.
# - Press Ctrl+C to stop port forwarding.
# - If the selected Pod terminates, the forwarding session ends.
# - Run the command again to resume forwarding.
# - This is mainly useful for development, debugging and temporary access.
###############################################################################


###############################################################################
# 1. BASIC SYNTAX
###############################################################################

# General syntax:
#
# kubectl port-forward TYPE/NAME [OPTIONS] [LOCAL_PORT:]REMOTE_PORT [...]
#
# TYPE:
#   Kubernetes resource type.
#
# NAME:
#   Name of the Kubernetes resource.
#
# LOCAL_PORT:
#   Port on your local computer.
#
# REMOTE_PORT:
#   Port inside the selected Pod.
#
# OPTIONS:
#   Additional settings such as listening address and startup timeout.
#
# You can forward one port or multiple ports.


###############################################################################
# 2. PORT-FORWARD TO A POD
###############################################################################

# Example:
kubectl port-forward pod/mypod 8080:80

# Explanation:
#
# pod/mypod:
#   Selects the Pod named mypod.
#
# 8080:80:
#   Local port 8080 forwards to Pod port 80.
#
# Open this address on your computer:
# http://localhost:8080
#
# Traffic flow:
#
# Browser
#    |
#    | localhost:8080
#    v
# kubectl port-forward
#    |
#    | Pod port 80
#    v
# Kubernetes Pod


###############################################################################
# 3. RESOURCE TYPE CAN BE OMITTED
###############################################################################

# When the resource type is omitted, kubectl assumes the resource is a Pod.
#
# Example:
kubectl port-forward mypod 8080:80

# Equivalent to:
kubectl port-forward pod/mypod 8080:80

# Using pod/ explicitly is often clearer when reading commands.


###############################################################################
# 4. UNDERSTANDING LOCAL_PORT AND REMOTE_PORT
###############################################################################

# General format:
#
# LOCAL_PORT:REMOTE_PORT
#
# LOCAL_PORT:
#   The port opened on your computer.
#
# REMOTE_PORT:
#   The destination port inside the Pod.
#
# Example:
kubectl port-forward pod/mypod 8888:5000

# Explanation:
#
# Your computer listens on port 8888.
# Traffic is forwarded to port 5000 inside the Pod.
#
# Open:
# http://localhost:8888
#
# Example:
kubectl port-forward pod/mypod 3000:8080

# Local port 3000 forwards to Pod port 8080.
#
# IMPORTANT:
# The local and remote ports do not need to be the same.


###############################################################################
# 5. USE THE SAME PORT LOCALLY AND REMOTELY
###############################################################################

# If you provide only one port number:
#
# kubectl uses that port as both the local and remote port.
#
# Example:
kubectl port-forward pod/mypod 8080

# Equivalent to:
kubectl port-forward pod/mypod 8080:8080

# Local port 8080 forwards to Pod port 8080.
#
# Another example:
kubectl port-forward pod/mypod 5000

# Local port 5000 forwards to Pod port 5000.


###############################################################################
# 6. FORWARD MULTIPLE PORTS
###############################################################################

# You can forward multiple ports in one command.
#
# Example from the documentation:
kubectl port-forward pod/mypod 5000 6000

# Explanation:
#
# 5000:
#   Local port 5000 forwards to Pod port 5000.
#
# 6000:
#   Local port 6000 forwards to Pod port 6000.
#
# Equivalent to:
kubectl port-forward pod/mypod 5000:5000 6000:6000

# Another example:
kubectl port-forward pod/mypod 8080:80 8443:443

# Port mappings:
#
# localhost:8080  --> Pod:80
# localhost:8443  --> Pod:443
#
# Practical scenario:
# Your application provides:
#   HTTP on Pod port 80.
#   HTTPS on Pod port 443.
#
# You want to access both through your local computer.


###############################################################################
# 7. PORT-FORWARD TO A DEPLOYMENT
###############################################################################

# You do not have to specify an individual Pod.
# You can specify a Deployment.
#
# Example:
kubectl port-forward deployment/mydeployment 8080:80

# Explanation:
#
# deployment/mydeployment:
#   Selects a Pod through the Deployment.
#
# 8080:80:
#   Local port 8080 forwards to Pod port 80.
#
# Practical scenario:
# Your Deployment manages multiple application Pods.
# You want to access one of its Pods locally.
#
# IMPORTANT:
# kubectl automatically selects a matching Pod.
# If multiple Pods match, one is selected automatically.
#
# The command does not forward traffic through the Deployment itself.
# It forwards traffic to the selected Pod.
#
# If that Pod terminates, the forwarding session ends.


###############################################################################
# 8. PORT-FORWARD TO A SERVICE
###############################################################################

# You can specify a Service as the resource.
#
# Example:
kubectl port-forward service/myservice 8080:80

# Explanation:
#
# service/myservice:
#   Uses the Service to select a Pod.
#
# 8080:80:
#   Local port 8080 forwards to the selected Pod's target port
#   corresponding to Service port 80.
#
# Practical scenario:
# You already have a Service named myservice.
# You want to access its application from your local computer.
#
# IMPORTANT:
# kubectl selects a Pod associated with the Service.
# It does not create a permanent tunnel through the Service's ClusterIP.
#
# The forwarding session is tied to the selected Pod.


###############################################################################
# 9. USE A NAMED SERVICE PORT
###############################################################################

# A Service can define a named port.
#
# Example Service configuration:
#
# apiVersion: v1
# kind: Service
# metadata:
#   name: myservice
# spec:
#   selector:
#     app: myapp
#   ports:
#     - name: https
#       port: 443
#       targetPort: 8443
#
# You can use the Service port name in port-forward.
#
# Example from the documentation:
kubectl port-forward service/myservice 8443:https

# Explanation:
#
# service/myservice:
#   Selects the Service named myservice.
#
# 8443:
#   Local port on your computer.
#
# https:
#   Name of the Service port.
#
# The Service's named port resolves to its targetPort.
#
# In this example:
#
# localhost:8443 --> Pod:8443
#
# IMPORTANT:
# The name must match a port name defined in the Service.


###############################################################################
# 10. USE A RANDOM LOCAL PORT
###############################################################################

# You can ask kubectl to select an available local port automatically.
#
# Example from the documentation:
kubectl port-forward pod/mypod :5000

# Explanation:
#
# :5000:
#   Local port is omitted.
#
#   Remote port is 5000.
#
# kubectl selects an available local port automatically.
#
# Example:
# kubectl may select local port 49152.
#
# Mapping:
# localhost:49152 --> Pod:5000
#
# IMPORTANT:
# The actual selected local port is displayed in the command output.
# Use that port when accessing the application.


###############################################################################
# 11. --address
###############################################################################

# Option:
# --address strings
#
# Default:
# localhost
#
# Specifies the local address or addresses on which kubectl listens.
#
# Accepted values:
#   - localhost
#   - An IP address
#   - Multiple comma-separated addresses
#
# IMPORTANT:
# Only IP addresses or localhost are accepted.
#
# By default, port-forward listens on localhost.
# It is normally accessible only from your own computer.


# EXAMPLE 1: DEFAULT LOCALHOST
kubectl port-forward pod/mypod 8080:80

# Equivalent to:
kubectl port-forward --address=localhost pod/mypod 8080:80

# The connection listens on localhost.
#
# kubectl tries to bind to both:
#   127.0.0.1 (IPv4 localhost)
#   ::1       (IPv6 localhost)
#
# It fails if neither address can be bound.


# EXAMPLE 2: LISTEN ON ALL IPv4 INTERFACES
kubectl port-forward --address=0.0.0.0 pod/mypod 8080:80

# Explanation:
#
# 0.0.0.0:
#   Listens on all available IPv4 network interfaces.
#
# This can allow other computers that can reach your machine
# to connect to the forwarded port.
#
# SECURITY WARNING:
# This may expose the application beyond your local computer.
# Use it only when needed and protect access with appropriate
# network and firewall controls.


# EXAMPLE 3: LISTEN ON A SPECIFIC IP ADDRESS
kubectl port-forward --address=10.19.21.23 pod/mypod 8080:80

# kubectl listens on the specified local IP address.
#
# IMPORTANT:
# The IP address must belong to an available local network interface
# and must be bindable by your computer.


# EXAMPLE 4: LISTEN ON MULTIPLE ADDRESSES
kubectl port-forward \
    --address=localhost,10.19.21.23 \
    pod/mypod 8080:80

# kubectl attempts to listen on both:
#   localhost
#   10.19.21.23
#
# Practical scenario:
# You want local access through localhost and access through
# a particular network interface.


###############################################################################
# 12. --pod-running-timeout
###############################################################################

# Option:
# --pod-running-timeout duration
#
# Default:
# 1m0s (one minute)
#
# Specifies how long kubectl waits for at least one matching Pod
# to be running before starting port forwarding.
#
# Accepted duration examples:
#
# 5s:
#   Five seconds.
#
# 30s:
#   Thirty seconds.
#
# 2m:
#   Two minutes.
#
# 3h:
#   Three hours.
#
# The duration must be greater than zero.
#
# Example: Wait up to two minutes.
kubectl port-forward \
    --pod-running-timeout=2m \
    deployment/mydeployment 8080:80

# Example: Wait up to 30 seconds.
kubectl port-forward \
    --pod-running-timeout=30s \
    pod/mypod 8080:80

# Practical scenario:
# Your Pod takes time to start.
# You want kubectl to wait longer for a running Pod before giving up.
#
# IMPORTANT:
# This controls the initial wait for a running Pod.
# It does not keep the forwarding session alive if the selected Pod
# later terminates.


###############################################################################
# 13. -h / --help
###############################################################################

# Option:
# -h, --help
#
# Displays help information for kubectl port-forward.
#
# Example:
kubectl port-forward --help


###############################################################################
# 14. REAL-WORLD WORKFLOW: ACCESS AN NGINX POD
###############################################################################

# Step 1: Create an nginx Deployment.
kubectl create deployment nginx --image=nginx

# Step 2: Check the Deployment.
kubectl get deployments

# Step 3: Check its Pods.
kubectl get pods

# Step 4: Forward local port 8080 to Pod port 80.
kubectl port-forward deployment/nginx 8080:80

# Step 5: Open this address in your browser:
#
# http://localhost:8080
#
# You should see the nginx welcome page if the application is ready
# and reachable.
#
# Step 6:
# Press Ctrl+C in the terminal to stop port forwarding.


###############################################################################
# 15. REAL-WORLD WORKFLOW: ACCESS A DATABASE
###############################################################################

# Suppose a database runs inside a Pod on port 5432.
#
# Forward local port 5432 to Pod port 5432.
kubectl port-forward pod/database-pod 5432:5432

# Your local database client can connect to:
#
# Host: localhost
# Port: 5432
#
# Example connection command for PostgreSQL:
#
# psql -h localhost -p 5432 -U myuser mydatabase
#
# IMPORTANT:
# Port forwarding only provides network access.
# You still need valid database credentials.
#
# Do not expose database ports on public interfaces unnecessarily.


###############################################################################
# 16. REAL-WORLD WORKFLOW: ACCESS A SERVICE
###############################################################################

# Step 1: List Services.
kubectl get services

# Step 2: Inspect the Service.
kubectl describe service myservice

# Step 3: Forward local port 8080 to Service port 80.
kubectl port-forward service/myservice 8080:80

# Step 4: Access the application:
#
# http://localhost:8080
#
# IMPORTANT:
# kubectl selects a matching Pod for the Service.
# The selected Pod must be running and the application must be
# listening on the destination port.


###############################################################################
# 17. REAL-WORLD WORKFLOW: DEBUG A DEPLOYMENT
###############################################################################

# Suppose an application is not accessible externally.
#
# You suspect the application is running but its Service or
# external networking configuration may have a problem.
#
# Step 1: Check the Pods.
kubectl get pods

# Step 2: Check the Deployment.
kubectl get deployment mydeployment

# Step 3: Forward a local port directly to the Deployment's selected Pod.
kubectl port-forward deployment/mydeployment 8080:80

# Step 4: Test locally:
#
# curl http://localhost:8080
#
# If this works:
# The application is reachable through the port-forward connection.
#
# You can investigate the Service, Ingress, DNS or external networking
# separately.
#
# IMPORTANT:
# A successful port-forward does not prove that the application's
# normal Service or external networking configuration is correct.


###############################################################################
# 18. CHECK PORT-FORWARD OUTPUT
###############################################################################

# When port-forward starts successfully, kubectl displays messages
# similar to:
#
# Forwarding from 127.0.0.1:8080 -> 80
# Forwarding from [::1]:8080 -> 80
#
# This means:
#
# 127.0.0.1:8080 --> Pod port 80
# ::1:8080       --> Pod port 80
#
# When a client connects, you may see:
#
# Handling connection for 8080
#
# This indicates that kubectl is handling a local connection.


###############################################################################
# 19. COMMON PROBLEMS AND TROUBLESHOOTING
###############################################################################

# PROBLEM 1:
# Unable to connect to the Pod.
#
# Check whether the Pod is running:
kubectl get pods

# Inspect the Pod:
kubectl describe pod mypod

# Check container logs:
kubectl logs mypod


# PROBLEM 2:
# Local port is already in use.
#
# Example:
# Port 8080 is already being used by another application.
#
# Use another local port:
kubectl port-forward pod/mypod 8888:80
#
# Now access:
# http://localhost:8888


# PROBLEM 3:
# The Pod terminates and port-forward stops.
#
# Check the Pod:
kubectl get pods
#
# Check the Deployment:
kubectl get deployment mydeployment
#
# Run port-forward again:
kubectl port-forward deployment/mydeployment 8080:80
#
# IMPORTANT:
# The existing forwarding session does not automatically resume
# when its selected Pod terminates.


# PROBLEM 4:
# The application is not listening on the target port.
#
# Check the container's port configuration:
kubectl describe pod mypod
#
# Check application logs:
kubectl logs mypod
#
# Remember:
# A declared containerPort is documentation/configuration.
# The application must actually listen on the target port.


# PROBLEM 5:
# The selected resource has no matching running Pod.
#
# Check labels:
kubectl get pods --show-labels
#
# Check the Deployment:
kubectl describe deployment mydeployment
#
# Check the Service selector:
kubectl describe service myservice
#
# kubectl needs a suitable Pod to establish forwarding.


###############################################################################
# 20. IMPORTANT SECURITY NOTES
###############################################################################

# 1. By default, port-forward listens on localhost.
#
# 2. Using --address=0.0.0.0 can make the forwarded port reachable
#    from other computers, depending on network and firewall settings.
#
# 3. Avoid exposing sensitive services such as databases or internal
#    administration tools on public network interfaces.
#
# 4. Port-forward is temporary. It is not a permanent application
#    exposure mechanism.
#
# 5. Kubernetes access permissions are required to establish forwarding.
#
# 6. Port-forward traffic travels through the Kubernetes API connection.
#
# 7. Do not assume port-forward provides application authentication.
#    Your application may still require its own credentials.


###############################################################################
# 21. QUICK REFERENCE
###############################################################################

# Forward Pod port 80 to local port 8080:
kubectl port-forward pod/mypod 8080:80

# Forward the same port locally and remotely:
kubectl port-forward pod/mypod 8080

# Forward multiple ports:
kubectl port-forward pod/mypod 5000 6000

# Forward multiple different port mappings:
kubectl port-forward pod/mypod 8080:80 8443:443

# Forward to a Deployment:
kubectl port-forward deployment/mydeployment 8080:80

# Forward to a Service:
kubectl port-forward service/myservice 8080:80

# Use a named Service port:
kubectl port-forward service/myservice 8443:https

# Select a random local port:
kubectl port-forward pod/mypod :5000

# Listen on all IPv4 interfaces:
kubectl port-forward --address=0.0.0.0 pod/mypod 8080:80

# Listen on localhost and a specific IP:
kubectl port-forward --address=localhost,10.19.21.23 pod/mypod 8080:80

# Wait longer for a running Pod:
kubectl port-forward --pod-running-timeout=2m pod/mypod 8080:80

# Display help:
kubectl port-forward --help


###############################################################################
# 22. IMPORTANT DIFFERENCES: port-forward vs expose
###############################################################################

# kubectl port-forward:
# Creates a temporary local connection to a selected Pod.
#
# Example:
kubectl port-forward pod/mypod 8080:80
#
# Access:
# http://localhost:8080
#
# The command must keep running.


# kubectl expose:
# Creates a Kubernetes Service for an existing resource.
#
# Example:
kubectl expose deployment nginx --port=80 --target-port=80
#
# The Service remains in the cluster until it is deleted.
#
# Remember:
#
# port-forward = Temporary access through your local computer.
# expose       = Create a Kubernetes Service for network access.


###############################################################################
# FINAL REMINDER
###############################################################################

# kubectl port-forward is especially useful for:
#
#   - Testing applications locally.
#   - Debugging Pods.
#   - Accessing internal dashboards.
#   - Connecting to databases temporarily.
#   - Testing applications without creating an external Service.
#
# Recommended workflow:
#
#   1. Find the resource:
#        kubectl get pods
#
#   2. Start port forwarding:
#        kubectl port-forward pod/mypod 8080:80
#
#   3. Open the local address:
#        http://localhost:8080
#
#   4. Stop forwarding:
#        Press Ctrl+C
#
# KEY POINTS:
#
#   LOCAL_PORT  = Port on your computer.
#   REMOTE_PORT = Port inside the selected Pod.
#   --address   = Local network address to listen on.
#   --pod-running-timeout = How long to wait for a running Pod.
#
# The forwarding session ends when the selected Pod terminates.
###############################################################################
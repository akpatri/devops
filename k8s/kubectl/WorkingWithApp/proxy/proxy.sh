#!/bin/bash

###############################################################################
# KUBECTL PROXY
#
# PURPOSE:
# Run a local proxy server that forwards HTTP requests to the Kubernetes
# API server.
#
# It creates a connection between:
#
# Your Computer                  Kubernetes Cluster
#
# Browser / curl
#      |
#      v
# localhost:8001
#      |
#      v
# kubectl proxy
#      |
#      v
# Kubernetes API Server
#
# You can use this proxy to access Kubernetes API endpoints through
# your local computer.
#
# Example:
#   curl http://localhost:8001/api/v1/pods
#
# IMPORTANT:
# - kubectl proxy is different from kubectl port-forward.
# - port-forward connects to a port inside a Pod.
# - proxy forwards HTTP requests to the Kubernetes API server.
# - The proxy runs until you stop it, usually with Ctrl+C.
# - By default, it listens only on 127.0.0.1.
###############################################################################


###############################################################################
# 1. BASIC SYNTAX
###############################################################################

# General syntax:
#
# kubectl proxy [--port=PORT] [--www=static-dir] \
#               [--www-prefix=prefix] [--api-prefix=prefix]
#
# --port:
#   Local port on which the proxy server listens.
#
# --www:
#   Directory containing static files that should also be served.
#
# --www-prefix:
#   URL prefix used to access those static files.
#
# --api-prefix:
#   URL prefix used to access the Kubernetes API through the proxy.
#
# All incoming HTTP requests are handled by the local proxy.
# Requests matching the static-content path are served locally.
# Other accepted requests are forwarded to the Kubernetes API server.


###############################################################################
# 2. START A BASIC PROXY
###############################################################################

# Start the proxy with default settings.
kubectl proxy

# Default local address:
#   127.0.0.1
#
# Default local port:
#   8001
#
# The proxy is available at:
#   http://127.0.0.1:8001
#
# You can also use:
#   http://localhost:8001
#
# Keep this terminal running while using the proxy.
#
# Press Ctrl+C to stop it.


###############################################################################
# 3. ACCESS THE KUBERNETES API
###############################################################################

# Example: List Pods across all namespaces.
curl http://localhost:8001/api/v1/pods

# Explanation:
#
# localhost:8001:
#   Your local kubectl proxy.
#
# /api/v1/pods:
#   Kubernetes API endpoint for listing Pods.
#
# The request flow is:
#
# curl
#   |
#   v
# localhost:8001/api/v1/pods
#   |
#   v
# kubectl proxy
#   |
#   v
# Kubernetes API server
#
# The response is returned to curl.


# List Namespaces:
curl http://localhost:8001/api/v1/namespaces

# List Nodes:
curl http://localhost:8001/api/v1/nodes

# List Services:
curl http://localhost:8001/api/v1/services

# List Deployments in the default namespace:
curl http://localhost:8001/apis/apps/v1/namespaces/default/deployments

# List Pods in a particular namespace:
curl http://localhost:8001/api/v1/namespaces/default/pods


###############################################################################
# 4. --port
###############################################################################

# Option:
# -p, --port int
#
# Default:
# 8001
#
# Specifies the local TCP port on which the proxy server listens.
#
# Accepted value:
#   Integer port number.
#
# Special value:
#   0 = Automatically choose an available local port.
#
# EXAMPLE 1: USE DEFAULT PORT
kubectl proxy

# Proxy listens on port 8001.


# EXAMPLE 2: USE A CUSTOM PORT
kubectl proxy --port=8011

# Proxy listens on:
#   http://localhost:8011
#
# Access Pods:
curl http://localhost:8011/api/v1/pods


# EXAMPLE 3: USE A RANDOM PORT
kubectl proxy --port=0

# kubectl selects an available local port automatically.
#
# The selected port is printed to standard output.
# Check the terminal output to find the actual port.
#
# Use that port in your curl or browser requests.


###############################################################################
# 5. --address
###############################################################################

# Option:
# --address string
#
# Default:
# 127.0.0.1
#
# Specifies the local IP address on which the proxy listens.
#
# By default:
#   127.0.0.1 = IPv4 loopback address.
#
# This means the proxy is normally accessible only from your own computer.


# EXAMPLE 1: DEFAULT ADDRESS
kubectl proxy

# Equivalent to:
kubectl proxy --address=127.0.0.1


# EXAMPLE 2: USE LOCALHOST
kubectl proxy --address=127.0.0.1 --port=8001

# The proxy listens on the local loopback interface.


# EXAMPLE 3: LISTEN ON ALL IPv4 INTERFACES
kubectl proxy --address=0.0.0.0 --port=8001

# 0.0.0.0 means the proxy listens on all available IPv4 interfaces.
#
# Other computers may be able to reach this proxy if the network
# and firewall allow it.
#
# SECURITY WARNING:
# This can expose access to your Kubernetes API through the proxy.
# Do not use this casually on public or untrusted networks.
#
# Prefer the default 127.0.0.1 unless remote access is genuinely required.


###############################################################################
# 6. --api-prefix
###############################################################################

# Option:
# --api-prefix string
#
# Default:
# /
#
# Specifies the URL prefix under which the Kubernetes API is available.
#
# In simple terms:
# It changes the beginning of the URL used to access the API.
#
# EXAMPLE 1: DEFAULT API PREFIX
kubectl proxy --api-prefix=/

# The API is available at paths such as:
#   http://localhost:8001/api/v1/pods
#
# Example:
curl http://localhost:8001/api/v1/pods


# EXAMPLE 2: CHANGE THE API PREFIX
kubectl proxy --api-prefix=/custom/

# The API is now available under:
#   http://localhost:8001/custom/
#
# Example:
curl http://localhost:8001/custom/api/v1/pods
#
# Notice:
# The path now starts with /custom/ instead of /.


# EXAMPLE 3: USE A CUSTOM PREFIX NAME
kubectl proxy --api-prefix=/k8s-api

# Access the Pods API:
curl http://localhost:8001/k8s-api/api/v1/pods
#
# Practical scenario:
# You want the Kubernetes API to be accessible under a custom URL path
# instead of the default root path.


###############################################################################
# 7. --www
###############################################################################

# Option:
# --www string
#
# Default:
# No static directory is configured.
#
# Specifies a local directory containing static files to serve through
# the proxy.
#
# Static files may include:
#   - HTML files
#   - CSS files
#   - JavaScript files
#   - Images
#
# Example directory:
#
# ./local/www/
#   |
#   |-- index.html
#   |-- style.css
#   |-- app.js
#   |-- logo.png
#
# EXAMPLE:
kubectl proxy --www=./local/www/

# kubectl serves static files from:
#   ./local/www/
#
# Static content is served under the configured www-prefix.
#
# The default www-prefix is:
#   /static/
#
# For example, a file named index.html can be requested at:
#   http://localhost:8001/static/index.html
#
# IMPORTANT:
# The directory must exist and contain the files you want to serve.


###############################################################################
# 8. --www-prefix
###############################################################################

# Option:
# -P, --www-prefix string
#
# Default:
# /static/
#
# Specifies the URL prefix under which static files are served.
#
# This option is useful only when a static directory is configured
# using --www.
#
# EXAMPLE 1: DEFAULT STATIC PREFIX
kubectl proxy --www=./local/www/

# Static files are available under:
#   http://localhost:8001/static/
#
# Example:
#   http://localhost:8001/static/index.html


# EXAMPLE 2: CHANGE THE STATIC PREFIX
kubectl proxy \
    --www=./local/www/ \
    --www-prefix=/files/

# Static files are now served under:
#   http://localhost:8001/files/
#
# Example:
#   http://localhost:8001/files/index.html


# EXAMPLE 3: CUSTOM STATIC PREFIX AND API PREFIX
kubectl proxy \
    --www=./local/www/ \
    --www-prefix=/static/ \
    --api-prefix=/api/

# Static files:
#   http://localhost:8001/static/index.html
#
# Kubernetes API:
#   http://localhost:8001/api/api/v1/pods
#
# IMPORTANT:
# The API path includes the configured API prefix followed by the
# Kubernetes API endpoint path.
#
# Choose prefixes carefully so your static content and API paths
# do not overlap.


###############################################################################
# 9. --accept-hosts
###############################################################################

# Option:
# --accept-hosts string
#
# Default:
# ^localhost$,^127\.0\.0\.1$,\^\[::1\]$
#
# Specifies a regular expression used to decide which HTTP Host values
# the proxy accepts.
#
# Default accepted host values include:
#   localhost
#   127.0.0.1
#   [::1]
#
# A regular expression is a pattern used to match text.
#
# IMPORTANT:
# This setting controls the HTTP Host header accepted by the proxy.
# It is not the same as --address.
#
# --address:
#   Controls the local IP address on which the proxy listens.
#
# --accept-hosts:
#   Controls which HTTP host values the proxy accepts.
#
# Example:
kubectl proxy \
    --accept-hosts='^localhost$,^127\.0\.0\.1$'

# This example accepts requests whose Host value matches either
# localhost or 127.0.0.1.
#
# SECURITY NOTE:
# Do not broaden accepted hosts without understanding the effect.
# Host filtering is one part of the proxy's request protection.


###############################################################################
# 10. --accept-paths
###############################################################################

# Option:
# --accept-paths string
#
# Default:
# ^.*
#
# Specifies a regular expression describing URL paths the proxy accepts.
#
# The default pattern matches all paths.
#
# Example:
kubectl proxy --accept-paths='^/api/.*'

# This pattern accepts paths beginning with /api/.
#
# Example accepted path:
#   /api/v1/pods
#
# A path that does not match the configured pattern is rejected.
#
# IMPORTANT:
# Rejected paths cannot be made acceptable simply by matching
# --accept-paths if they also match --reject-paths.
# Rejected paths take precedence.


###############################################################################
# 11. --reject-paths
###############################################################################

# Option:
# --reject-paths string
#
# Default rejected path patterns:
#
# ^/api/.*/pods/.*/exec
# ^/api/.*/pods/.*/attach
# ^/api/.*/nodes/.*/proxy/run
#
# Specifies URL paths that the proxy must reject.
#
# These paths are rejected even if they match --accept-paths.
#
# The default patterns cover sensitive API operations such as:
#
#   - Executing commands inside a Pod.
#   - Attaching to a running process inside a Pod.
#   - Certain node proxy operations.
#
# EXAMPLE: REJECT SOME ADDITIONAL PATHS
kubectl proxy \
    --reject-paths='^/api/.*/pods/.*/exec,^/api/.*/pods/.*/attach,^/api/.*/secrets'

# This example rejects matching Pod exec, Pod attach and Secret paths.
#
# IMPORTANT:
# Supplying a custom reject-paths value replaces the configured
# pattern value; do not assume the default patterns are automatically
# retained when you provide your own.
#
# If you customize this option, include any default restrictions
# you still want to keep.


###############################################################################
# 12. --reject-methods
###############################################################################

# Option:
# --reject-methods string
#
# Default:
# ^$
#
# Specifies a regular expression for HTTP methods that the proxy rejects.
#
# HTTP methods describe the type of request.
#
# Common HTTP methods:
#
# GET:
#   Retrieve information.
#
# POST:
#   Create a resource or submit data.
#
# PUT:
#   Replace a resource.
#
# PATCH:
#   Partially update a resource.
#
# DELETE:
#   Delete a resource.
#
# EXAMPLE FROM THE DOCUMENTATION:
kubectl proxy --reject-methods='POST,PUT,PATCH'

# This rejects requests using POST, PUT or PATCH.
#
# Practical scenario:
# You want to allow read-style API requests but reject certain
# modification methods.
#
# IMPORTANT:
# This is a regular-expression setting, not a general HTTP permission
# system. Understand the pattern and its matching behavior before
# relying on it for security.
#
# Also remember that Kubernetes RBAC permissions still apply.


###############################################################################
# 13. --disable-filter
###############################################################################

# Option:
# --disable-filter
#
# Default:
# Filtering is enabled.
#
# When this flag is supplied, request filtering is disabled.
#
# Example:
kubectl proxy --disable-filter

# IMPORTANT SECURITY WARNING:
#
# The documentation explicitly warns that disabling request filtering
# is dangerous.
#
# It can leave you vulnerable to Cross-Site Request Forgery (XSRF)
# attacks when the proxy is accessible through a port.
#
# XSRF / CSRF:
# An attack where a malicious website may cause a user's browser
# to send an unwanted request to another service.
#
# Recommended:
# Do not use --disable-filter unless you fully understand the security
# implications and have appropriate protections in place.


###############################################################################
# 14. --append-server-path
###############################################################################

# Option:
# --append-server-path
#
# Default:
# Disabled unless the flag is supplied.
#
# Enables automatic appending of the Kubernetes context server path
# to each request.
#
# Some Kubernetes API server URLs may contain a path component.
#
# This option helps preserve that configured server path when
# constructing proxied requests.
#
# Example:
kubectl proxy --append-server-path

# Practical scenario:
# Your current kubeconfig context points to an API server URL
# that includes a path prefix.
#
# Enabling this option allows kubectl proxy to append that server path
# automatically to each request.
#
# IMPORTANT:
# Most users using a standard Kubernetes API server URL do not need
# to specify this flag.


###############################################################################
# 15. --keepalive
###############################################################################

# Option:
# --keepalive duration
#
# Specifies the keep-alive period for an active network connection.
#
# Keep-alive helps maintain an active network connection.
#
# Accepted values are durations.
#
# Examples:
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
# Special value:
# 0 disables keep-alive.
#
# EXAMPLE 1: SET KEEP-ALIVE PERIOD
kubectl proxy --keepalive=30s

# Sets the keep-alive period to 30 seconds.


# EXAMPLE 2: DISABLE KEEP-ALIVE
kubectl proxy --keepalive=0

# Disables keep-alive for active network connections.
#
# Practical scenario:
# You need to control how long active connections remain
# maintained by the proxy's networking behavior.


###############################################################################
# 16. --unix-socket
###############################################################################

# Option:
# -u, --unix-socket string
#
# Specifies a Unix domain socket on which to run the proxy.
#
# A Unix socket is a local communication endpoint represented by
# a filesystem path rather than a TCP IP address and port.
#
# Example:
kubectl proxy --unix-socket=/tmp/kubectl-proxy.sock

# The proxy uses the specified Unix socket.
#
# Practical scenario:
# A local application or tool needs to communicate with the proxy
# through a Unix socket instead of a TCP port.
#
# IMPORTANT:
# Unix domain sockets are generally used on Unix-like operating systems.
# Make sure the socket path is appropriate for your environment.
#
# When using a Unix socket, clients must connect through that socket
# rather than using localhost:8001.


###############################################################################
# 17. -h / --help
###############################################################################

# Option:
# -h, --help
#
# Displays help information for kubectl proxy.
#
# Example:
kubectl proxy --help


###############################################################################
# 18. EXAMPLE: PROXY ONLY THE KUBERNETES API
###############################################################################

# Example from the documentation:
kubectl proxy --api-prefix=/

# Purpose:
# Proxy the Kubernetes API without configuring a static content directory.
#
# Access Pods:
curl http://localhost:8001/api/v1/pods

# Access Nodes:
curl http://localhost:8001/api/v1/nodes

# Access Namespaces:
curl http://localhost:8001/api/v1/namespaces


###############################################################################
# 19. EXAMPLE: PROXY THE API AND SERVE STATIC FILES
###############################################################################

# Example from the documentation:
kubectl proxy \
    --www=/my/files \
    --www-prefix=/static/ \
    --api-prefix=/api/

# Purpose:
# Serve local static files and proxy Kubernetes API requests.
#
# Static files:
#   /static/
#
# Kubernetes API:
#   /api/
#
# Example API request:
curl http://localhost:8001/api/api/v1/pods
#
# Example static file request:
# curl http://localhost:8001/static/index.html
#
# IMPORTANT:
# /my/files must be an existing local directory.
# The API prefix is added before the normal Kubernetes API path.


###############################################################################
# 20. EXAMPLE: SERVE THE API UNDER A CUSTOM ROOT
###############################################################################

# Example from the documentation:
kubectl proxy --api-prefix=/custom/

# The Kubernetes API is available under /custom/.
#
# Example:
curl http://localhost:8001/custom/api/v1/pods
#
# Instead of:
#   http://localhost:8001/api/v1/pods
#
# The custom prefix changes the URL used to reach the API.


###############################################################################
# 21. EXAMPLE: RUN ON PORT 8011 AND SERVE STATIC CONTENT
###############################################################################

# Example from the documentation:
kubectl proxy \
    --port=8011 \
    --www=./local/www/

# Proxy listens on:
#   http://localhost:8011
#
# Static content is served under the default prefix:
#   /static/
#
# Example:
#   http://localhost:8011/static/index.html
#
# API access:
#   http://localhost:8011/api/v1/pods


###############################################################################
# 22. EXAMPLE: USE A RANDOM LOCAL PORT
###############################################################################

# Example from the documentation:
kubectl proxy --port=0

# kubectl automatically chooses an available local port.
#
# The selected port is printed to standard output.
#
# Check the terminal output before sending requests.
#
# Example:
# If the selected port is 49152, use:
#
# curl http://localhost:49152/api/v1/pods


###############################################################################
# 23. REAL-WORLD WORKFLOW: INSPECT PODS USING CURL
###############################################################################

# Step 1: Start the proxy.
kubectl proxy

# Keep this terminal open.
#
# Step 2: Open another terminal.
#
# Step 3: List Pods in all namespaces.
curl http://localhost:8001/api/v1/pods

# Step 4: List Pods in the default namespace.
curl http://localhost:8001/api/v1/namespaces/default/pods

# Step 5: List Services in the default namespace.
curl http://localhost:8001/api/v1/namespaces/default/services

# Step 6: List Deployments in the default namespace.
curl http://localhost:8001/apis/apps/v1/namespaces/default/deployments

# Step 7: Stop the proxy.
#
# Return to the first terminal and press Ctrl+C.


###############################################################################
# 24. REAL-WORLD WORKFLOW: USE A CUSTOM PORT AND API PREFIX
###############################################################################

# Start the proxy:
kubectl proxy --port=8011 --api-prefix=/k8s-api

# The Kubernetes API is now available under:
#   http://localhost:8011/k8s-api/
#
# List Pods:
curl http://localhost:8011/k8s-api/api/v1/pods

# List Namespaces:
curl http://localhost:8011/k8s-api/api/v1/namespaces
#
# Remember:
# The API endpoint path is appended after the custom API prefix.


###############################################################################
# 25. REAL-WORLD WORKFLOW: USE A STATIC DASHBOARD PAGE
###############################################################################

# Suppose you have a local directory:
#
# ./dashboard/
#   |
#   |-- index.html
#   |-- dashboard.css
#   |-- dashboard.js
#
# Start the proxy:
kubectl proxy \
    --www=./dashboard/ \
    --www-prefix=/dashboard/ \
    --api-prefix=/api/

# Open the static page:
#
# http://localhost:8001/dashboard/index.html
#
# The page can also make requests to the proxied Kubernetes API,
# using the configured API prefix.
#
# Example API URL:
# http://localhost:8001/api/api/v1/pods
#
# IMPORTANT:
# Serving a static page does not automatically make it a Kubernetes
# dashboard application.
# Your HTML and JavaScript must implement the required API requests.
#
# Access to Kubernetes resources is still governed by the credentials
# and permissions used by kubectl.


###############################################################################
# 26. SECURITY: UNDERSTAND THE IMPORTANT OPTIONS
###############################################################################

# The following options affect proxy security:
#
# --address:
#   Controls which local network interface accepts connections.
#
# --accept-hosts:
#   Controls which HTTP Host values are accepted.
#
# --accept-paths:
#   Controls which URL paths are accepted.
#
# --reject-paths:
#   Blocks specified URL paths, even if they match accept-paths.
#
# --reject-methods:
#   Blocks specified HTTP methods.
#
# --disable-filter:
#   Disables request filtering. This is dangerous.
#
# SECURITY RECOMMENDATIONS:
#
# 1. Keep the default address 127.0.0.1 whenever possible.
#
# 2. Do not expose the proxy on 0.0.0.0 without understanding
#    who can reach it.
#
# 3. Do not disable request filtering casually.
#
# 4. Do not assume that accepting a request at the proxy means
#    Kubernetes RBAC will allow the requested operation.
#
# 5. Protect access to the computer running the proxy.
#
# 6. Be careful when serving static content alongside the API.
#
# 7. Avoid using the proxy as a publicly accessible Kubernetes API gateway.


###############################################################################
# 27. COMMON TROUBLESHOOTING
###############################################################################

# PROBLEM 1:
# Connection refused.
#
# Possible reasons:
#   - kubectl proxy is not running.
#   - You are using the wrong local port.
#   - The proxy failed to start.
#
# Check whether the proxy is running.
#
# Start it again:
kubectl proxy


# PROBLEM 2:
# HTTP 404 Not Found.
#
# Possible reasons:
#   - Incorrect API endpoint.
#   - Incorrect API prefix.
#   - Incorrect namespace or resource path.
#
# Check the default Pods endpoint:
curl http://localhost:8001/api/v1/pods


# PROBLEM 3:
# HTTP 403 Forbidden.
#
# Possible reason:
# The identity used by kubectl does not have permission
# to perform the requested Kubernetes API operation.
#
# Check your current identity:
kubectl auth whoami
#
# Check whether you can list Pods:
kubectl auth can-i list pods --all-namespaces


# PROBLEM 4:
# Static file not found.
#
# Check that the directory exists:
ls -la ./local/www/
#
# Check that you are using the correct static prefix.
#
# Example:
kubectl proxy \
    --www=./local/www/ \
    --www-prefix=/static/
#
# Then try:
# http://localhost:8001/static/index.html


# PROBLEM 5:
# Proxy rejects a request.
#
# Check:
#   --accept-hosts
#   --accept-paths
#   --reject-methods
#   --reject-paths
#
# Remember:
# A path matching --reject-paths is rejected even if it matches
# --accept-paths.


###############################################################################
# 28. DIFFERENCE BETWEEN kubectl proxy AND kubectl port-forward
###############################################################################

# kubectl proxy:
#
# Forwards HTTP requests to the Kubernetes API server.
#
# Example:
kubectl proxy
#
# Access Kubernetes API:
curl http://localhost:8001/api/v1/pods
#
# Typical use:
#   - Query Kubernetes API endpoints.
#   - Build local tools that communicate with the Kubernetes API.
#   - Serve local static files alongside API access.


# kubectl port-forward:
#
# Forwards a local TCP port to a port inside a selected Pod.
#
# Example:
kubectl port-forward pod/mypod 8080:80
#
# Access the application:
#   http://localhost:8080
#
# Typical use:
#   - Access a web application inside a Pod.
#   - Connect to a database inside a Pod.
#   - Debug an application running in Kubernetes.


###############################################################################
# 29. QUICK REFERENCE
###############################################################################

# Start proxy with defaults:
kubectl proxy

# Use custom port:
kubectl proxy --port=8011

# Use a random port:
kubectl proxy --port=0

# Listen on a specific local IP:
kubectl proxy --address=127.0.0.1

# Listen on all IPv4 interfaces:
kubectl proxy --address=0.0.0.0

# Change Kubernetes API URL prefix:
kubectl proxy --api-prefix=/custom/

# Serve local static files:
kubectl proxy --www=./local/www/

# Change static content URL prefix:
kubectl proxy --www=./local/www/ --www-prefix=/files/

# Set accepted HTTP hosts:
kubectl proxy --accept-hosts='^localhost$'

# Set accepted URL paths:
kubectl proxy --accept-paths='^/api/.*'

# Reject HTTP methods:
kubectl proxy --reject-methods='POST,PUT,PATCH'

# Set keep-alive period:
kubectl proxy --keepalive=30s

# Disable keep-alive:
kubectl proxy --keepalive=0

# Append the Kubernetes context server path:
kubectl proxy --append-server-path

# Use a Unix socket:
kubectl proxy --unix-socket=/tmp/kubectl-proxy.sock

# Display help:
kubectl proxy --help


###############################################################################
# FINAL REMINDER
###############################################################################

# kubectl proxy creates a local HTTP proxy to the Kubernetes API server.
#
# DEFAULT SETTINGS:
#
# Address:
#   127.0.0.1
#
# Port:
#   8001
#
# API prefix:
#   /
#
# Static content prefix:
#   /static/
#
# Accepted hosts:
#   localhost, 127.0.0.1 and [::1]
#
# KEY DIFFERENCES:
#
# --port:
#   Local port used by the proxy.
#
# --address:
#   Local IP address used by the proxy.
#
# --api-prefix:
#   URL prefix for Kubernetes API requests.
#
# --www:
#   Local directory containing static files.
#
# --www-prefix:
#   URL prefix for static files.
#
# --accept-hosts:
#   Controls accepted HTTP Host values.
#
# --accept-paths:
#   Controls accepted URL paths.
#
# --reject-paths:
#   Blocks specified URL paths.
#
# --reject-methods:
#   Blocks specified HTTP methods.
#
# --disable-filter:
#   Disables request filtering and introduces security risks.
#
# BASIC WORKFLOW:
#
#   1. Start the proxy:
#        kubectl proxy
#
#   2. Query the Kubernetes API:
#        curl http://localhost:8001/api/v1/pods
#
#   3. Stop the proxy:
#        Press Ctrl+C
#
# Remember:
# kubectl proxy is an API proxy, not a Pod application port-forward.
###############################################################################
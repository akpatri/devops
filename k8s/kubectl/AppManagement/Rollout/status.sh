#!/bin/bash

#####################################################################
# KUBECTL ROLLOUT STATUS
#
# PURPOSE:
#   Display and monitor the status of a Kubernetes workload rollout.
#
# HOW IT WORKS:
#   By default, kubectl rollout status watches the latest rollout
#   until it completes.
#
#   It helps you determine whether new Pods have been created,
#   become ready, and successfully replaced the old Pods.
#
# COMMON USE CASES:
#   - Check whether a Deployment update has completed.
#   - Monitor a rolling update.
#   - Check whether new application Pods are ready.
#   - Detect a rollout that is taking too long.
#   - Monitor a specific Deployment revision.
#####################################################################


#####################################################################
# 1. BASIC SYNTAX
#####################################################################

# General syntax:
#
# kubectl rollout status (TYPE NAME | TYPE/NAME) [flags]
#
# TYPE identifies the workload resource type.
# NAME identifies the resource.
#
# Examples:
#   deployment nginx
#   deployment/nginx
#   daemonset/my-daemonset
#   statefulset/my-statefulset


#####################################################################
# 2. CHECK DEPLOYMENT ROLLOUT STATUS
#####################################################################

# Watch the rollout status of the nginx Deployment:
kubectl rollout status deployment/nginx

# By default:
# - kubectl watches the latest rollout.
# - It waits until the rollout completes.
# - It displays progress messages.
# - The command finishes when the rollout completes or an error
#   or timeout condition occurs.
#
# Example of a successful rollout message:
#
# deployment "nginx" successfully rolled out
#
# This means Kubernetes considers the Deployment rollout complete.


#####################################################################
# 3. UNDERSTAND ROLLOUT PROGRESS
#####################################################################

# First, update a Deployment image:
kubectl set image deployment/nginx nginx=nginx:1.27

# Immediately check rollout status:
kubectl rollout status deployment/nginx

# What happens?
# - Kubernetes starts updating the Deployment.
# - New Pods are created according to the rollout strategy.
# - Old Pods are replaced as the new Pods become available.
# - kubectl rollout status monitors this process.
#
# You may see progress messages indicating that updated replicas
# are becoming available.


#####################################################################
# 4. CHECK STATUS WITHOUT WAITING
#####################################################################

# Use --watch=false:
kubectl rollout status deployment/nginx --watch=false

# What does this do?
# - Checks the rollout status without continuously watching.
# - Returns the status available at the time of the check.
# - Does not wait for the rollout to finish.
#
# Useful when:
# - You want a quick status check.
# - You are writing a script.
# - You do not want the terminal command to wait.
#
# IMPORTANT:
# A rollout that is still progressing may not be complete when
# this command returns.


#####################################################################
# 5. WATCH A SPECIFIC REVISION
#####################################################################

# Check the current rollout history:
kubectl rollout history deployment/nginx

# Example:
#
# REVISION  CHANGE-CAUSE
# 1         Initial deployment
# 2         Updated nginx image
# 3         Updated application configuration
#
# Watch revision 2:
kubectl rollout status deployment/nginx --revision=2

# What does --revision do?
# - Pins the status check to a specific rollout revision.
# - Prevents kubectl from silently switching to a newer revision.
# - If another revision supersedes the selected revision,
#   the command aborts instead of following the newer revision.
#
# Example:
# You are monitoring revision 2.
# Another user starts revision 3.
# Your command does not switch to revision 3.
#
# IMPORTANT:
# Revision numbers are workload rollout revisions.
# They are not Pod numbers or application version numbers.


#####################################################################
# 6. UNDERSTAND THE DEFAULT REVISION
#####################################################################

# Default:
# --revision=0
#
# A revision value of 0 means the latest rollout revision.
#
# Example:
kubectl rollout status deployment/nginx --revision=0
#
# This is effectively the default behavior when --revision
# is not specified.
#
# To monitor a particular revision:
kubectl rollout status deployment/nginx --revision=3


#####################################################################
# 7. SET A TIMEOUT
#####################################################################

# Wait up to 2 minutes:
kubectl rollout status deployment/nginx --timeout=2m

# Wait up to 30 seconds:
kubectl rollout status deployment/nginx --timeout=30s

# Wait up to 5 minutes:
kubectl rollout status deployment/nginx --timeout=5m

# Wait up to 1 hour:
kubectl rollout status deployment/nginx --timeout=1h

# What does --timeout do?
# - Specifies how long kubectl waits for the status watch.
# - If the timeout is reached before completion, the command ends.
#
# Accepted duration examples:
#   1s   = 1 second
#   30s  = 30 seconds
#   2m   = 2 minutes
#   3h   = 3 hours
#
# A value of zero means wait indefinitely.
#
# Example:
kubectl rollout status deployment/nginx --timeout=0
#
# IMPORTANT:
# A kubectl timeout does not automatically cancel or roll back
# the Deployment update.
# The rollout can continue in Kubernetes after the command exits.


#####################################################################
# 8. OPTIONS AND FLAGS
#####################################################################

# ---------------------------------------------------------------
# -f, --filename
# ---------------------------------------------------------------
#
# Identifies resources using a manifest file, directory, or URL.
#
# Example:
kubectl rollout status -f deployment.yaml
#
# Example:
kubectl rollout status -f ./manifests/
#
# The file identifies the resource whose rollout status is checked.
#
# This flag is useful when you know the manifest location but
# do not want to specify the resource type and name separately.


# ---------------------------------------------------------------
# -h, --help
# ---------------------------------------------------------------
#
# Displays help information for the status command.
#
# Example:
kubectl rollout status --help
#
# Shows the available options and usage information.


# ---------------------------------------------------------------
# -k, --kustomize
# ---------------------------------------------------------------
#
# Processes resources from a Kustomize directory.
#
# Example:
kubectl rollout status -k ./kustomize/
#
# Kustomize helps organize and customize Kubernetes manifests.
#
# IMPORTANT:
# This flag cannot be used together with:
#   -f, --filename
#   -R, --recursive


# ---------------------------------------------------------------
# -R, --recursive
# ---------------------------------------------------------------
#
# Processes directories specified using -f recursively.
#
# Example:
kubectl rollout status -f ./manifests/ -R
#
# Useful when Kubernetes manifests are organized in nested
# directories.
#
# The command checks rollout status for the identified resources
# that support rollout status.


# ---------------------------------------------------------------
# --revision
# ---------------------------------------------------------------
#
# Specifies the rollout revision to monitor.
#
# Default:
#   0
#
# Meaning:
#   0 = Latest rollout revision.
#   1 = Revision 1.
#   2 = Revision 2.
#   3 = Revision 3.
#
# Example:
kubectl rollout status deployment/nginx --revision=2
#
# Useful when you need to monitor one specific rollout.
#
# If a newer revision replaces the selected revision while it is
# being watched, kubectl aborts the status watch instead of following
# the newer revision.


# ---------------------------------------------------------------
# -l, --selector
# ---------------------------------------------------------------
#
# Filters resources using labels.
#
# Supported operators:
#   =       Equal to
#   ==      Equal to
#   !=      Not equal to
#   in      Value must be in a set
#   notin   Value must not be in a set
#
# Example:
kubectl rollout status deployment -l app=nginx
#
# Example with multiple conditions:
kubectl rollout status deployment \
  -l 'app=nginx,environment=production'
#
# Example using the in operator:
kubectl rollout status deployment \
  -l 'environment in (test,staging)'
#
# Multiple comma-separated conditions are combined using AND.
#
# IMPORTANT:
# A selector can match multiple resources.
# Check the command output to identify which resources are being
# monitored.


# ---------------------------------------------------------------
# --timeout
# ---------------------------------------------------------------
#
# Specifies how long to wait before ending the status watch.
#
# Examples:
kubectl rollout status deployment/nginx --timeout=30s

kubectl rollout status deployment/nginx --timeout=2m

kubectl rollout status deployment/nginx --timeout=10m

# Special value:
kubectl rollout status deployment/nginx --timeout=0
#
# Zero means wait indefinitely.
#
# If the timeout expires before the rollout completes, kubectl
# stops waiting and reports a timeout error.
#
# It does not automatically undo the rollout.


# ---------------------------------------------------------------
# -w, --watch
# Default: true
# ---------------------------------------------------------------
#
# Controls whether kubectl continuously watches rollout status.
#
# Default behavior:
kubectl rollout status deployment/nginx --watch=true
#
# kubectl keeps watching until the rollout finishes.
#
# Disable watching:
kubectl rollout status deployment/nginx --watch=false
#
# When false:
# - Checks status without waiting for completion.
# - Returns the currently available status.
#
# Useful for quick checks and automation scripts.


#####################################################################
# 9. PRACTICAL DEPLOYMENT WORKFLOW
#####################################################################

# Step 1: Check the Deployment:
kubectl get deployment nginx

# Step 2: Update the container image:
kubectl set image deployment/nginx nginx=nginx:1.27

# Step 3: Watch rollout progress:
kubectl rollout status deployment/nginx

# Step 4: Check the Deployment again:
kubectl get deployment nginx

# Step 5: Check the Pods:
kubectl get pods -l app=nginx

# Step 6: Inspect detailed Deployment information:
kubectl describe deployment nginx

# Step 7: Check application logs if something goes wrong:
kubectl logs deployment/nginx


#####################################################################
# 10. PRACTICAL SCRIPT EXAMPLE
#####################################################################

# Update an application and wait for the rollout to complete.
#
# If the rollout does not finish within 2 minutes, the script
# reports failure.

kubectl set image deployment/nginx nginx=nginx:1.27

if kubectl rollout status deployment/nginx --timeout=2m; then
    echo "Deployment rollout completed successfully."
else
    echo "Deployment rollout failed or timed out."
    exit 1
fi

# IMPORTANT:
# The script exits with status 1 if the status command fails.
# A timeout does not automatically roll back the Deployment.


#####################################################################
# 11. TROUBLESHOOTING A STUCK ROLLOUT
#####################################################################

# Check Deployment status:
kubectl get deployment nginx

# Inspect Deployment details and events:
kubectl describe deployment nginx

# Check Pods:
kubectl get pods -l app=nginx

# Check all Pods in the namespace:
kubectl get pods

# Check events:
kubectl get events --sort-by=.metadata.creationTimestamp

# Check logs from a Pod:
kubectl logs <pod-name>

# Follow logs:
kubectl logs -f <pod-name>

# Common reasons a rollout may not complete:
#
# 1. ImagePullBackOff:
#    Kubernetes cannot pull the container image.
#
# 2. CrashLoopBackOff:
#    The application container repeatedly crashes.
#
# 3. Pending:
#    Kubernetes cannot schedule the Pod.
#
# 4. Readiness probe failure:
#    The new Pod is running but is not considered ready.
#
# 5. Insufficient resources:
#    The cluster does not have enough CPU or memory.
#
# 6. Application startup problem:
#    The new application version is failing to start.


#####################################################################
# 12. ROLLOUT STATUS VS RELATED COMMANDS
#####################################################################

# Show rollout status:
kubectl rollout status deployment/nginx
#
# Monitors whether a rollout has completed.


# Show rollout history:
kubectl rollout history deployment/nginx
#
# Displays previous rollout revisions.


# Undo the latest rollout:
kubectl rollout undo deployment/nginx
#
# Reverts the Deployment to a previous revision when possible.


# Restart a Deployment:
kubectl rollout restart deployment/nginx
#
# Triggers a new rollout by updating the Pod template.


# Display Deployment details:
kubectl describe deployment nginx
#
# Shows configuration, status, replica information, and events.


#####################################################################
# 13. IMPORTANT NOTES
#####################################################################

# 1. By default, rollout status watches the latest rollout.
#
# 2. Use --watch=false when you do not want to wait.
#
# 3. Use --revision=N to monitor a specific revision.
#
# 4. If a newer rollout starts while watching the latest revision,
#    kubectl continues watching the latest revision.
#
# 5. If a newer rollout replaces the revision you explicitly pinned
#    with --revision, the command aborts.
#
# 6. --timeout controls how long kubectl waits. It does not cancel
#    or undo the actual Kubernetes rollout.
#
# 7. A successful rollout status does not necessarily mean the
#    application is functioning correctly from a user's perspective.
#    Application health checks and logs are also important.
#
# 8. Deployment, DaemonSet, and StatefulSet have different rollout
#    behavior. Their completion conditions are workload-specific.


#####################################################################
# 14. QUICK REFERENCE
#####################################################################

# Watch Deployment rollout:
kubectl rollout status deployment/nginx

# Check without waiting:
kubectl rollout status deployment/nginx --watch=false

# Watch a specific revision:
kubectl rollout status deployment/nginx --revision=2

# Wait up to 2 minutes:
kubectl rollout status deployment/nginx --timeout=2m

# Wait indefinitely:
kubectl rollout status deployment/nginx --timeout=0

# Check DaemonSet rollout:
kubectl rollout status daemonset/my-daemonset

# Check StatefulSet rollout:
kubectl rollout status statefulset/my-statefulset

# Check using a label selector:
kubectl rollout status deployment -l app=nginx

# Check using a manifest:
kubectl rollout status -f deployment.yaml

# Check using Kustomize:
kubectl rollout status -k ./kustomize/

# Get help:
kubectl rollout status --help


#####################################################################
# END OF KUBECTL ROLLOUT STATUS GUIDE
#####################################################################
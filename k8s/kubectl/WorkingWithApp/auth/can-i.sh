#!/bin/bash

# ============================================================
# kubectl auth can-i
# ============================================================
#
# PURPOSE:
#   Checks whether the current Kubernetes user is allowed to
#   perform a particular action on a resource.
#
#   This command checks permissions. It does NOT perform the
#   requested action.
#
#   For example:
#
#     kubectl auth can-i create pods
#
#   Checks whether you are allowed to create Pods.
#
#   Possible results:
#     yes = The action is allowed.
#     no  = The action is not allowed.
#
#
# ============================================================
# BASIC SYNTAX
# ============================================================
#
#   kubectl auth can-i VERB [TYPE | TYPE/NAME | NONRESOURCEURL]
#
# VERB:
#   The Kubernetes API action you want to check.
#
#   Common examples:
#     get       - Read a specific resource.
#     list      - List resources.
#     watch     - Watch for changes to resources.
#     create    - Create a resource.
#     update    - Update a resource.
#     patch     - Partially modify a resource.
#     delete    - Delete a resource.
#     deletecollection - Delete multiple resources.
#
#   These are logical Kubernetes API verbs.
#   They are not necessarily the same as Linux commands or
#   HTTP methods.
#
# TYPE:
#   The Kubernetes resource type.
#
#   Examples:
#     pods
#     deployments
#     services
#     secrets
#     jobs
#
#   Kubernetes resource shortcuts and API groups can be resolved.
#
#   Examples:
#     po                 = pods
#     deploy             = deployments
#     deployments.apps   = deployments in the apps API group
#
# TYPE/NAME:
#   Identifies one particular resource by its type and name.
#
#   Example:
#     jobs.batch/bar
#
#   Here:
#     jobs  = Resource type
#     batch = API group
#     bar   = Resource name
#
# NONRESOURCEURL:
#   A Kubernetes API URL path that starts with "/".
#
#   Examples:
#     /logs/
#     /healthz
#
#   Use this to check access to non-resource API endpoints
#   rather than normal Kubernetes objects.
#
#
# ============================================================
# EXAMPLE 1: CHECK WHETHER YOU CAN CREATE PODS
# ============================================================
#
#   kubectl auth can-i create pods
#
#   Checks whether your current identity can create Pods
#   in the current namespace.
#
#   Example output:
#
#     yes
#
#   Means:
#     You are allowed to create Pods in that namespace.
#
#   Important:
#     This only checks permission. It does not create a Pod.
#
#
# ============================================================
# EXAMPLE 2: CHECK PERMISSIONS IN ALL NAMESPACES
# ============================================================
#
#   kubectl auth can-i create pods --all-namespaces
#
#   Checks whether the specified action is allowed across
#   all namespaces.
#
#   Short form:
#     -A
#
#   Long form:
#     --all-namespaces
#
#   Example:
#
#     kubectl auth can-i list secrets -A
#
#   Checks whether you can list Secrets across all namespaces.
#
#   IMPORTANT:
#     This is a permission check across namespaces.
#     It does not mean that the command lists the Secrets.
#
#
# ============================================================
# EXAMPLE 3: CHECK WHETHER YOU CAN LIST DEPLOYMENTS
# ============================================================
#
#   kubectl auth can-i list deployments.apps
#
#   Checks whether you can list Deployments in the current
#   namespace.
#
#   Here:
#     list         = Action being checked.
#     deployments = Resource type.
#     apps         = Kubernetes API group.
#
#   Specifying the API group can help identify the exact
#   resource when multiple API groups contain similar names.
#
#
# ============================================================
# EXAMPLE 4: CHECK ANOTHER USER'S PERMISSIONS
# ============================================================
#
#   kubectl auth can-i list pods \
#     --as=system:serviceaccount:dev:foo \
#     -n prod
#
#   Checks whether the ServiceAccount "foo" from namespace
#   "dev" can list Pods in namespace "prod".
#
#   Breakdown:
#
#     list
#       The action being checked.
#
#     pods
#       The resource being checked.
#
#     --as=system:serviceaccount:dev:foo
#       Impersonates the ServiceAccount named "foo"
#       in namespace "dev".
#
#     -n prod
#       Checks access in namespace "prod".
#
#   IMPORTANT:
#     Your current identity must have permission to impersonate
#     the identity specified with --as.
#
#     --as is a global kubectl option, not an option specific
#     to the can-i command.
#
#   Another example:
#
#     kubectl auth can-i delete deployments \
#       --as=alice \
#       -n development
#
#   Checks whether the impersonated user "alice" can delete
#   Deployments in namespace "development".
#
#
# ============================================================
# EXAMPLE 5: CHECK ALL ACTIONS
# ============================================================
#
#   kubectl auth can-i '*' '*'
#
#   Checks whether your current identity can perform all
#   supported actions on all resource types in the current
#   namespace.
#
#   First '*':
#     Any API verb/action.
#
#   Second '*':
#     Any resource type.
#
#   IMPORTANT:
#     Put quotes around '*' so your shell does not expand it
#     as a filename wildcard.
#
#
# ============================================================
# EXAMPLE 6: CHECK PERMISSION ON A SPECIFIC RESOURCE
# ============================================================
#
#   kubectl auth can-i list jobs.batch/bar -n foo
#
#   Checks whether you can list the resource identified as:
#
#     Type:      jobs
#     API group: batch
#     Name:      bar
#     Namespace: foo
#
#   IMPORTANT:
#     The documented example uses the "list" verb with a
#     named resource. If you want to check permission to read
#     one particular Job, use "get":
#
#     kubectl auth can-i get jobs.batch/bar -n foo
#
#
# ============================================================
# EXAMPLE 7: CHECK ACCESS TO POD LOGS
# ============================================================
#
#   kubectl auth can-i get pods --subresource=log
#
#   Checks whether you can get the log subresource of Pods.
#
#   Breakdown:
#
#     get
#       The action being checked.
#
#     pods
#       The main resource.
#
#     --subresource=log
#       Specifies the log subresource.
#
#   A subresource is an additional API endpoint associated
#   with a Kubernetes resource.
#
#   Examples:
#     pods/log
#       Access to Pod logs.
#
#     deployments/scale
#       Access to the scaling subresource of Deployments.
#
#
# ============================================================
# EXAMPLE 8: CHECK ACCESS TO A NON-RESOURCE URL
# ============================================================
#
#   kubectl auth can-i get /logs/
#
#   Checks whether you can access the non-resource API URL:
#
#     /logs/
#
#   Here:
#     get    = API action.
#     /logs/ = Non-resource URL.
#
#   A non-resource URL starts with "/".
#
#   Other example:
#
#     kubectl auth can-i get /healthz
#
#   Checks access to the /healthz endpoint.
#
#
# ============================================================
# EXAMPLE 9: CHECK CERTIFICATE APPROVAL PERMISSION
# ============================================================
#
#   kubectl auth can-i approve certificates.k8s.io
#
#   Checks whether you are allowed to approve certificate
#   requests in the certificates.k8s.io API group.
#
#   Here:
#     approve            = API action.
#     certificates.k8s.io = API group.
#
#   Some Kubernetes resources have special actions beyond
#   common verbs such as get, list, create, and delete.
#
#
# ============================================================
# EXAMPLE 10: LIST ALL ALLOWED ACTIONS
# ============================================================
#
#   kubectl auth can-i --list --namespace=foo
#
#   Prints the actions that your current identity is allowed
#   to perform in namespace "foo".
#
#   This is useful when you want to inspect your permissions
#   instead of checking just one action.
#
#   Example:
#
#     kubectl auth can-i --list -n development
#
#   Lists allowed actions in the development namespace.
#
#
# ============================================================
# OPTIONS
# ============================================================
#
#
# ------------------------------------------------------------
# 1. -A, --all-namespaces
# ------------------------------------------------------------
#
#   Checks the specified action across all namespaces.
#
#   Short form:
#     -A
#
#   Long form:
#     --all-namespaces
#
#   Example:
#
#     kubectl auth can-i get pods --all-namespaces
#
#   Meaning:
#     Check whether you can get Pods across all namespaces.
#
#   Another example:
#
#     kubectl auth can-i create deployments -A
#
#   Meaning:
#     Check whether you can create Deployments across namespaces.
#
#   IMPORTANT:
#     This option is for namespace-scoped permission checks.
#
#
# ------------------------------------------------------------
# 2. -h, --help
# ------------------------------------------------------------
#
#   Displays help information for the can-i command.
#
#   Example:
#
#     kubectl auth can-i --help
#
#   Use this when you want to see the command's usage and options.
#
#
# ------------------------------------------------------------
# 3. --list
# ------------------------------------------------------------
#
#   Prints all allowed actions instead of checking only one
#   specified action.
#
#   Example:
#
#     kubectl auth can-i --list
#
#   Lists allowed actions in the current namespace.
#
#   Another example:
#
#     kubectl auth can-i --list -n production
#
#   Lists allowed actions in the production namespace.
#
#   IMPORTANT:
#     Use --list when you want a permission overview.
#     Do not provide a VERB and TYPE as if you were checking
#     just one action.
#
#
# ------------------------------------------------------------
# 4. --no-headers
# ------------------------------------------------------------
#
#   Prints allowed actions without column headers.
#
#   Example:
#
#     kubectl auth can-i --list --no-headers
#
#   Meaning:
#     Display the allowed-action list without its header row.
#
#   Why use this?
#     Useful when processing command output in scripts.
#
#   IMPORTANT:
#     This option is useful with --list output.
#
#
# ------------------------------------------------------------
# 5. -q, --quiet
# ------------------------------------------------------------
#
#   Suppresses normal output and returns only the command's
#   exit code.
#
#   Short form:
#     -q
#
#   Long form:
#     --quiet
#
#   Example:
#
#     kubectl auth can-i create pods -q
#
#   Meaning:
#     Do not print "yes" or "no".
#     Use the exit code to determine the result.
#
#   Why use this?
#     Useful in shell scripts where you want to make a decision.
#
#   Example shell workflow:
#
#     if kubectl auth can-i create pods -q; then
#       echo "You can create Pods."
#     else
#       echo "You cannot create Pods."
#     fi
#
#   The if statement checks the command's exit status.
#
#
# ------------------------------------------------------------
# 6. --subresource string
# ------------------------------------------------------------
#
#   Specifies a subresource associated with the main resource.
#
#   A subresource is an additional API endpoint belonging
#   to a Kubernetes resource.
#
#   Examples from the documentation:
#
#     pod/log
#       Pod log subresource.
#
#     deployment/scale
#       Deployment scale subresource.
#
#   Example:
#
#     kubectl auth can-i get pods --subresource=log
#
#   Checks permission to get Pod logs.
#
#   Another example:
#
#     kubectl auth can-i update deployments \
#       --subresource=scale
#
#   Checks permission to update the Deployment scale subresource.
#
#   IMPORTANT:
#     The subresource name identifies the additional API
#     operation you want to check.
#
#
# ============================================================
# GLOBAL OPTIONS USED IN THESE EXAMPLES
# ============================================================
#
#   Some examples use options that are not listed in the
#   can-i-specific options table.
#
#   These are global kubectl options.
#
#
# ------------------------------------------------------------
# -n, --namespace
# ------------------------------------------------------------
#
#   Selects the namespace in which to check the permission.
#
#   Example:
#
#     kubectl auth can-i get pods -n production
#
#   Checks Pod access in the production namespace.
#
#   If omitted, kubectl uses the current namespace from
#   your active context.
#
#
# ------------------------------------------------------------
# --as
# ------------------------------------------------------------
#
#   Runs the request as an impersonated user or identity.
#
#   Example:
#
#     kubectl auth can-i list pods --as=alice
#
#   Checks permissions for the impersonated identity "alice".
#
#   You must have permission to impersonate that identity.
#
#
# ============================================================
# PRACTICAL WORKFLOW: TROUBLESHOOT PERMISSIONS
# ============================================================
#
# STEP 1: Check whether you can list Pods.
#
#   kubectl auth can-i list pods
#
# STEP 2: Check a specific namespace.
#
#   kubectl auth can-i list pods -n production
#
# STEP 3: Check whether you can create Deployments.
#
#   kubectl auth can-i create deployments -n production
#
# STEP 4: List all allowed actions in that namespace.
#
#   kubectl auth can-i --list -n production
#
# STEP 5: Check permissions for a ServiceAccount.
#
#   kubectl auth can-i list pods \
#     --as=system:serviceaccount:dev:foo \
#     -n production
#
#
# ============================================================
# QUICK COMPARISON
# ============================================================
#
#   kubectl auth can-i get pods
#     Checks whether you can get Pods.
#
#   kubectl auth can-i list pods
#     Checks whether you can list Pods.
#
#   kubectl auth can-i create pods
#     Checks whether you can create Pods.
#
#   kubectl auth can-i delete pods
#     Checks whether you can delete Pods.
#
#   kubectl auth can-i --list
#     Lists all allowed actions.
#
#   kubectl auth can-i get pods -q
#     Checks permission without printing yes/no.
#     The result is available through the exit code.
#
#
# ============================================================
# IMPORTANT THINGS TO REMEMBER
# ============================================================
#
#   1. can-i checks permissions; it does not perform actions.
#
#   2. VERB is the action you want to check.
#
#   3. TYPE identifies the Kubernetes resource.
#
#   4. TYPE/NAME identifies a particular resource.
#
#   5. A NONRESOURCEURL starts with "/".
#
#   6. Use -n to check permissions in a specific namespace.
#
#   7. Use -A to check across all namespaces.
#
#   8. Use --as to check another identity's permissions.
#      You must be allowed to impersonate that identity.
#
#   9. Use --subresource to check access to a subresource,
#      such as Pod logs or Deployment scaling.
#
#  10. Use --list to display allowed actions.
#
#  11. Use -q when a script needs the exit code rather than
#      printed yes/no output.
#
# ============================================================
# END OF kubectl auth can-i GUIDE
# ============================================================
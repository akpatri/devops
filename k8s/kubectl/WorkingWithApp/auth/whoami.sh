#!/bin/bash

# ============================================================
# kubectl auth whoami
# ============================================================
#
# PURPOSE:
#   Displays information about the identity currently being
#   used by kubectl to communicate with the Kubernetes cluster.
#
#   It helps you understand:
#     - Who you are authenticated as.
#     - Which groups your identity belongs to.
#     - What additional attributes are associated with you.
#
#   This is especially useful when Kubernetes uses dynamic
#   authentication mechanisms such as:
#
#     - Token Webhook
#     - Authentication Proxy
#     - OIDC Provider
#
#   IMPORTANT:
#     This command is marked EXPERIMENTAL.
#     Its behavior or output may change in future Kubernetes
#     versions.
#
#
# ============================================================
# BASIC SYNTAX
# ============================================================
#
#   kubectl auth whoami
#
#   Displays the subject attributes of the identity currently
#   authenticated with Kubernetes.
#
#
# ============================================================
# EXAMPLE 1: DISPLAY YOUR SUBJECT ATTRIBUTES
# ============================================================
#
#   kubectl auth whoami
#
#   Displays information about your current authenticated
#   identity.
#
#   Example output may look like:
#
#     ATTRIBUTE   VALUE
#     Username    developer@example.com
#     Groups      [developers system:authenticated]
#
#   Meaning:
#
#     Username:
#       The identity Kubernetes recognizes.
#
#     Groups:
#       Groups associated with that identity.
#
#   NOTE:
#     The exact output depends on your cluster's authentication
#     configuration and the attributes returned by its
#     authentication system.
#
#
# ============================================================
# EXAMPLE 2: DISPLAY ATTRIBUTES IN JSON FORMAT
# ============================================================
#
#   kubectl auth whoami -o json
#
#   Displays your subject attributes in JSON format.
#
#   Example output may look like:
#
#     {
#       "kind": "SelfSubjectReview",
#       "apiVersion": "authentication.k8s.io/v1",
#       "status": {
#         "userInfo": {
#           "username": "developer@example.com",
#           "groups": [
#             "developers",
#             "system:authenticated"
#           ]
#         }
#       }
#     }
#
#   Meaning:
#     The identity information is returned in a structured
#     JSON format.
#
#   Why use JSON?
#     - Easy to process with scripts.
#     - Useful for automation.
#     - Easy to inspect individual fields.
#
#
# ============================================================
# UNDERSTANDING SUBJECT ATTRIBUTES
# ============================================================
#
#   A SUBJECT is the identity Kubernetes associates with
#   an authenticated request.
#
#   kubectl auth whoami helps you inspect that identity.
#
#
# ------------------------------------------------------------
# 1. Username
# ------------------------------------------------------------
#
#   Identifies the authenticated user or ServiceAccount.
#
#   Examples:
#
#     developer@example.com
#     alice
#     system:serviceaccount:development:backend
#
#   The actual username depends on your authentication setup.
#
#
# ------------------------------------------------------------
# 2. Groups
# ------------------------------------------------------------
#
#   Lists the groups associated with the authenticated identity.
#
#   Example:
#
#     groups:
#       - developers
#       - system:authenticated
#
#   Meaning:
#     The identity belongs to the developers group and the
#     system:authenticated group.
#
#   Why are groups important?
#     Kubernetes RBAC can grant permissions to groups.
#
#   For example:
#     A RoleBinding can grant permissions to the developers
#     group.
#
#
# ------------------------------------------------------------
# 3. Extra attributes
# ------------------------------------------------------------
#
#   Additional identity attributes supplied by the
#   authentication system.
#
#   These may be used by authentication or authorization
#   integrations.
#
#   Example of illustrative extra attributes:
#
#     extra:
#       department:
#         - engineering
#       team:
#         - platform
#
#   IMPORTANT:
#     The actual extra attributes depend on your cluster's
#     authentication provider.
#     They are not guaranteed to exist.
#
#
# ============================================================
# OPTIONS
# ============================================================
#
#
# ------------------------------------------------------------
# 1. --allow-missing-template-keys
#    Default: true
# ------------------------------------------------------------
#
#   Controls how templates handle missing fields or map keys.
#
#   If true:
#     Ignore errors caused by missing fields or map keys
#     when processing template output.
#
#   If false:
#     Do not ignore those missing-field or missing-key errors.
#
#   IMPORTANT:
#     This option only applies to:
#
#       - Go templates
#       - JSONPath output formats
#
#   It does not change your Kubernetes identity or permissions.
#
#   Example:
#
#     kubectl auth whoami \
#       -o go-template \
#       --allow-missing-template-keys=true
#
#
# ------------------------------------------------------------
# 2. -h, --help
# ------------------------------------------------------------
#
#   Displays help information for the whoami command.
#
#   Example:
#
#     kubectl auth whoami --help
#
#   Use this to view the command syntax and available options.
#
#
# ------------------------------------------------------------
# 3. -o, --output string
# ------------------------------------------------------------
#
#   Specifies the format used to display your identity
#   information.
#
#   Short form:
#     -o
#
#   Long form:
#     --output
#
#   Supported formats:
#
#     json
#     yaml
#     kyaml
#     name
#     go-template
#     go-template-file
#     template
#     templatefile
#     jsonpath
#     jsonpath-as-json
#     jsonpath-file
#
#
#   EXAMPLE 1: JSON FORMAT
#
#     kubectl auth whoami -o json
#
#   Displays identity information as JSON.
#
#
#   EXAMPLE 2: YAML FORMAT
#
#     kubectl auth whoami -o yaml
#
#   Displays identity information as YAML.
#
#
#   EXAMPLE 3: GO TEMPLATE
#
#     kubectl auth whoami -o=go-template \
#       --template='{{.status.userInfo.username}}'
#
#   Uses a Go template to display the username field.
#
#
#   EXAMPLE 4: JSONPATH
#
#     kubectl auth whoami \
#       -o=jsonpath='{.status.userInfo.username}'
#
#   Uses JSONPath to select the username field.
#
#   IMPORTANT:
#     Output formats control how information is displayed.
#     They do not change the authenticated identity.
#
#
# ------------------------------------------------------------
# 4. --show-managed-fields
# ------------------------------------------------------------
#
#   Controls whether managedFields are included when printing
#   objects in JSON or YAML format.
#
#   managedFields:
#     Kubernetes metadata that records information about
#     which managers manage particular fields.
#
#   Example:
#
#     kubectl auth whoami -o yaml \
#       --show-managed-fields
#
#   Meaning:
#     Include managedFields in YAML output when available.
#
#   IMPORTANT:
#     This is an output-related option.
#     It does not change your identity or access permissions.
#
#
# ------------------------------------------------------------
# 5. --template string
# ------------------------------------------------------------
#
#   Specifies a Go template string or the path to a template file.
#
#   Used with:
#
#     -o=go-template
#     -o=go-template-file
#
#
#   EXAMPLE 1: TEMPLATE STRING
#
#     kubectl auth whoami \
#       -o=go-template \
#       --template='{{.status.userInfo.username}}'
#
#   Displays only the username.
#
#
#   EXAMPLE 2: TEMPLATE FILE
#
#     kubectl auth whoami \
#       -o=go-template-file \
#       --template=whoami-template.txt
#
#   Reads the Go template from whoami-template.txt.
#
#   Why use templates?
#     You can display only the identity information you need
#     instead of printing the entire object.
#
#   IMPORTANT:
#     The template format uses Go templates.
#
#
# ============================================================
# PRACTICAL WORKFLOW
# ============================================================
#
# STEP 1: Check your current identity.
#
#   kubectl auth whoami
#
# STEP 2: Display the information in JSON format.
#
#   kubectl auth whoami -o json
#
# STEP 3: Display the information in YAML format.
#
#   kubectl auth whoami -o yaml
#
# STEP 4: Check your username using JSONPath.
#
#   kubectl auth whoami \
#     -o=jsonpath='{.status.userInfo.username}'
#
# STEP 5: Check which groups are associated with your identity.
#
#   kubectl auth whoami \
#     -o=jsonpath='{.status.userInfo.groups}'
#
#
# ============================================================
# WHEN IS kubectl auth whoami USEFUL?
# ============================================================
#
#   SCENARIO 1: OIDC authentication
#
#     Your organization uses an OIDC provider.
#     You want to confirm which username Kubernetes recognizes.
#
#     Run:
#       kubectl auth whoami
#
#
#   SCENARIO 2: Authentication proxy
#
#     Your cluster uses an authentication proxy.
#     You want to inspect the identity and groups passed
#     to Kubernetes.
#
#     Run:
#       kubectl auth whoami -o yaml
#
#
#   SCENARIO 3: RBAC troubleshooting
#
#     You receive a permission error.
#     You want to check which identity and groups Kubernetes
#     associates with your request.
#
#     Run:
#       kubectl auth whoami
#
#     Then check a specific permission:
#
#       kubectl auth can-i list pods
#
#
#   SCENARIO 4: ServiceAccount authentication
#
#     You are using a ServiceAccount token.
#     You want to confirm which ServiceAccount is authenticated.
#
#     Run:
#       kubectl auth whoami
#
#     A ServiceAccount username commonly looks like:
#
#       system:serviceaccount:NAMESPACE:NAME
#
#
# ============================================================
# QUICK COMPARISON
# ============================================================
#
#   kubectl auth whoami
#     Shows who you are and your subject attributes.
#
#   kubectl auth can-i
#     Checks whether your identity is allowed to perform
#     a particular action.
#
#   kubectl auth reconcile
#     Reconciles Kubernetes RBAC resources.
#
#   Example troubleshooting sequence:
#
#     kubectl auth whoami
#     kubectl auth can-i get pods
#     kubectl auth can-i create deployments
#
#
# ============================================================
# IMPORTANT THINGS TO REMEMBER
# ============================================================
#
#   1. whoami displays your current authenticated identity.
#
#   2. It can show username, groups, and extra attributes.
#
#   3. It is especially useful with dynamic authentication,
#      such as OIDC providers and authentication webhooks.
#
#   4. Use -o json or -o yaml for structured output.
#
#   5. Use --template or JSONPath to display selected fields.
#
#   6. --allow-missing-template-keys applies only to
#      Go template and JSONPath output formats.
#
#   7. --show-managed-fields controls managedFields in
#      JSON or YAML output.
#
#   8. This command is EXPERIMENTAL.
#
#   9. whoami tells you who Kubernetes recognizes.
#      It does not tell you which actions that identity
#      is allowed to perform. Use "kubectl auth can-i"
#      to check permissions.
#
# ============================================================
# END OF kubectl auth whoami GUIDE
# ============================================================
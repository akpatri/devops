#!/bin/bash

# ============================================================
# KUBECTL CERTIFICATE DENY
# ============================================================
#
# PURPOSE:
# Denies a Kubernetes CertificateSigningRequest (CSR).
#
# A CSR is a request from a user or system asking Kubernetes
# to issue a certificate.
#
# When an administrator denies a CSR, the certificate signing
# controller is instructed NOT to issue the certificate.
#
# IMPORTANT:
# Denying a CSR is a security-related action.
# Inspect the request before deciding whether to deny it.
#
# ============================================================
# 1. BASIC SYNTAX
# ============================================================
#
# kubectl certificate deny (-f FILENAME | NAME)
#
# You must identify the CSR using one of these:
#
#   NAME          Name of an existing CSR.
#   -f FILENAME   File, directory, or URL identifying the CSR.
#
# ============================================================
# 2. DENY A CSR BY NAME
# ============================================================
#
# Example from the documentation:
#
# Deny the CSR named csr-sqgzp:
#
kubectl certificate deny csr-sqgzp
#
# Kubernetes marks the CSR as denied.
# The certificate signing controller should not issue
# a certificate for that request.
#
# ============================================================
# 3. INSPECT CSRs BEFORE DENYING
# ============================================================
#
# List all CertificateSigningRequests:
#
kubectl get csr
#
# View details of a particular CSR:
#
kubectl describe csr csr-sqgzp
#
# View the CSR in YAML:
#
kubectl get csr csr-sqgzp -o yaml
#
# Check details such as:
#   - Requester identity.
#   - Requested groups.
#   - Requested usages.
#   - Signer name.
#   - Current approval or denial conditions.
#
# This helps you identify suspicious, unauthorized,
# or incorrectly submitted certificate requests.
#
# ============================================================
# 4. -f, --filename
# ============================================================
#
# Specifies a filename, directory, or URL identifying
# the CSR resource to update.
#
# Short form:
#   -f
#
# Long form:
#   --filename
#
# Example:
#
kubectl certificate deny -f csr.yaml
#
# You can also use:
#
kubectl certificate deny --filename=csr.yaml
#
# Useful when managing Kubernetes resources through YAML files.
#
# ============================================================
# 5. --force
# ============================================================
#
# Updates the CSR even if it is already denied.
#
# Example:
#
kubectl certificate deny csr-sqgzp --force
#
# Normally, you do not need this option when denying
# a CSR for the first time.
#
# Use it only when you understand why an already-denied
# CSR needs to be updated.
#
# ============================================================
# 6. -k, --kustomize
# ============================================================
#
# Processes a Kustomize directory.
#
# Example:
#
kubectl certificate deny -k ./certificate-config/
#
# Kustomize helps organize Kubernetes resource configurations.
#
# IMPORTANT:
# --kustomize cannot be used together with:
#   -f / --filename
#   -R / --recursive
#
# ============================================================
# 7. -R, --recursive
# ============================================================
#
# Processes the directory specified with -f recursively.
#
# This includes files inside nested subdirectories.
#
# Example:
#
kubectl certificate deny -f ./certificates/ -R
#
# Useful when related Kubernetes manifests are organized
# across multiple folders.
#
# IMPORTANT:
# This option is used with -f / --filename.
# It cannot be combined with -k / --kustomize.
#
# ============================================================
# 8. -o, --output
# ============================================================
#
# Controls the output format.
#
# Supported formats:
#
# json
#   Displays the resource as JSON.
#
# yaml
#   Displays the resource as YAML.
#
# kyaml
#   Displays the resource in Kubernetes YAML format.
#
# name
#   Displays the resource name and type.
#
# go-template
#   Uses a Go template string to format the output.
#
# go-template-file
#   Uses a Go template stored in a file.
#
# template
#   Uses a template to format the output.
#
# templatefile
#   Uses a template file to format the output.
#
# jsonpath
#   Extracts selected fields using JSONPath.
#
# jsonpath-as-json
#   Displays selected JSONPath results as JSON.
#
# jsonpath-file
#   Reads JSONPath instructions from a file.
#
# Examples:
#
# Display the denied CSR as YAML:
#
kubectl certificate deny csr-sqgzp -o yaml
#
# Display as JSON:
#
kubectl certificate deny csr-sqgzp -o json
#
# Display the resource name:
#
kubectl certificate deny csr-sqgzp -o name
#
# Extract the CSR name:
#
kubectl certificate deny csr-sqgzp \
  -o=jsonpath='{.metadata.name}'
#
# ============================================================
# 9. --template
# ============================================================
#
# Accepts a template string or path to a template file.
#
# Used with:
#   -o=go-template
#   -o=go-template-file
#
# Example:
#
kubectl certificate deny csr-sqgzp \
  -o=go-template \
  --template='{{.metadata.name}}{{"\n"}}'
#
# This prints the CSR name.
#
# Example using a template file:
#
kubectl certificate deny csr-sqgzp \
  -o=go-template-file \
  --template=./csr-template.txt
#
# ============================================================
# 10. --allow-missing-template-keys
# ============================================================
#
# Default: true
#
# If true, ignore errors when a field or map key is missing
# from the template.
#
# Applies only to:
#   - Go template output.
#   - JSONPath output.
#
# Example:
#
kubectl certificate deny csr-sqgzp \
  -o=go-template \
  --allow-missing-template-keys=true \
  --template='{{.metadata.name}}'
#
# Set it to false to make missing template fields produce
# an error:
#
kubectl certificate deny csr-sqgzp \
  -o=go-template \
  --allow-missing-template-keys=false \
  --template='{{.metadata.name}}'
#
# ============================================================
# 11. --show-managed-fields
# ============================================================
#
# If true, includes managedFields when displaying resources
# in JSON or YAML format.
#
# managedFields contains information about which manager
# manages particular fields of a Kubernetes resource.
#
# Example:
#
kubectl certificate deny csr-sqgzp \
  -o yaml \
  --show-managed-fields=true
#
# Useful for troubleshooting field ownership and management.
#
# ============================================================
# 12. -h, --help
# ============================================================
#
# Displays help information for the deny command.
#
kubectl certificate deny --help
#
# ============================================================
# 13. PRACTICAL WORKFLOW
# ============================================================
#
# Scenario:
# A user submits a certificate request, but the administrator
# discovers that the request is unauthorized.
#
# Step 1: List certificate signing requests:
#
kubectl get csr
#
# Step 2: Inspect the suspicious CSR:
#
kubectl describe csr csr-sqgzp
#
# Step 3: Review the requester and requested permissions.
#         Confirm that the request should not be approved.
#
# Step 4: Deny the CSR:
#
kubectl certificate deny csr-sqgzp
#
# Step 5: Check its status:
#
kubectl get csr csr-sqgzp
#
# Step 6: View the CSR details:
#
kubectl get csr csr-sqgzp -o yaml
#
# Check the status conditions for a Denied condition.
#
# ============================================================
# 14. APPROVE VS DENY
# ============================================================
#
# APPROVE:
#   kubectl certificate approve csr-sqgzp
#
#   Tells the signing controller that the request is approved.
#   A certificate may then be issued.
#
# DENY:
#   kubectl certificate deny csr-sqgzp
#
#   Tells the signing controller not to issue the certificate.
#
# Both commands operate on CertificateSigningRequest resources.
#
# ============================================================
# 15. QUICK REFERENCE
# ============================================================
#
# Deny a CSR by name:
#   kubectl certificate deny csr-sqgzp
#
# Deny using a YAML file:
#   kubectl certificate deny -f csr.yaml
#
# Force an update even if already denied:
#   kubectl certificate deny csr-sqgzp --force
#
# Use a Kustomize directory:
#   kubectl certificate deny -k ./certificate-config/
#
# Process a directory recursively:
#   kubectl certificate deny -f ./certificates/ -R
#
# Display output as YAML:
#   kubectl certificate deny csr-sqgzp -o yaml
#
# Display help:
#   kubectl certificate deny --help
#
# ============================================================
# IMPORTANT REMINDER
# ============================================================
#
# Denying a CSR prevents the signing controller from issuing
# a certificate for that request.
#
# Before denying, verify that the CSR is actually unauthorized
# or invalid. A legitimate requester may otherwise be blocked
# from obtaining a certificate.
#
# ============================================================
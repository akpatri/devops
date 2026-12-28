#!/bin/bash

# ============================================================
# KUBECTL CERTIFICATE APPROVE
# ============================================================
#
# PURPOSE:
# Approves a Kubernetes CertificateSigningRequest (CSR).
#
# A CSR is a request from a user or system asking Kubernetes
# to issue a certificate.
#
# When an administrator approves the CSR, a certificate
# signing controller can issue the requested certificate.
#
# IMPORTANT SECURITY WARNING:
# Approving a CSR is a security-sensitive action.
#
# A certificate may allow its owner to:
#   - Authenticate to the Kubernetes API.
#   - Access cluster resources.
#   - Authenticate using a requested username or identity.
#
# Always inspect the CSR before approving it.
#
# ============================================================
# 1. BASIC SYNTAX
# ============================================================
#
# kubectl certificate approve (-f FILENAME | NAME)
#
# You must identify the CSR using either:
#
#   NAME          The name of an existing CSR.
#   -f FILENAME   A file, directory, or URL identifying the CSR.
#
# The command approves the CSR. It does not itself create
# the certificate; a certificate signing controller handles
# certificate issuance.
#
# ============================================================
# 2. EXAMPLE: APPROVE A CSR BY NAME
# ============================================================
#
# Approve a CSR named csr-sqgzp:
#
kubectl certificate approve csr-sqgzp
#
# This tells Kubernetes that the CSR is approved.
#
# ============================================================
# 3. CHECK THE CSR BEFORE APPROVING
# ============================================================
#
# List all CertificateSigningRequests:
#
kubectl get csr
#
# View the details of a particular CSR:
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
#   - Requested certificate information.
#
# Do not approve a CSR just because someone asks you to.
# Confirm that the requester and requested permissions are trusted.
#
# ============================================================
# 4. APPROVE A CSR USING A FILE
# ============================================================
#
# -f and --filename specify a file, directory, or URL
# identifying the CSR resource.
#
# Example:
#
kubectl certificate approve -f csr.yaml
#
# You can also use the long form:
#
kubectl certificate approve --filename=csr.yaml
#
# This is useful when you manage Kubernetes resources
# using YAML manifests.
#
# ============================================================
# 5. --force
# ============================================================
#
# --force
#
# Updates the CSR even if it is already approved.
#
# Example:
#
kubectl certificate approve csr-sqgzp --force
#
# Normally, you do not need this option when approving
# a CSR for the first time.
#
# Use it only when you understand why an already-approved
# CSR needs to be updated.
#
# ============================================================
# 6. -k, --kustomize
# ============================================================
#
# -k DIRECTORY
# --kustomize=DIRECTORY
#
# Processes a Kustomize directory containing Kubernetes
# configuration and resource definitions.
#
# Example:
#
kubectl certificate approve -k ./certificate-config/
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
# -R
# --recursive
#
# Processes directories specified with -f recursively.
#
# This is useful when manifests are stored in nested folders.
#
# Example:
#
kubectl certificate approve -f ./certificates/ -R
#
# Kubernetes searches the directory and its subdirectories
# for resource files.
#
# IMPORTANT:
# This option is used with -f / --filename.
# It cannot be combined with -k / --kustomize.
#
# ============================================================
# 8. -o, --output
# ============================================================
#
# -o FORMAT
# --output=FORMAT
#
# Controls how the command displays the resulting resource.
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
# Display approved CSR as YAML:
#
kubectl certificate approve csr-sqgzp -o yaml
#
# Display as JSON:
#
kubectl certificate approve csr-sqgzp -o json
#
# Display the resource name:
#
kubectl certificate approve csr-sqgzp -o name
#
# Extract the CSR name:
#
kubectl certificate approve csr-sqgzp \
  -o=jsonpath='{.metadata.name}'
#
# ============================================================
# 9. --template
# ============================================================
#
# --template STRING
#
# Supplies a template string or template file.
#
# This option is used with:
#   -o=go-template
#   -o=go-template-file
#
# Example:
#
kubectl certificate approve csr-sqgzp \
  -o=go-template \
  --template='{{.metadata.name}}{{"\n"}}'
#
# This prints only the CSR name.
#
# You can also provide a template file:
#
kubectl certificate approve csr-sqgzp \
  -o=go-template-file \
  --template=./csr-template.txt
#
# ============================================================
# 10. --allow-missing-template-keys
# ============================================================
#
# Default: true
#
# If true, missing fields or map keys in a template do not
# cause template processing to fail.
#
# This applies only to:
#   - Go templates
#   - JSONPath output formats
#
# Example:
#
kubectl certificate approve csr-sqgzp \
  -o=go-template \
  --allow-missing-template-keys=true \
  --template='{{.metadata.name}}'
#
# Set it to false if you want missing template fields
# to produce an error:
#
kubectl certificate approve csr-sqgzp \
  -o=go-template \
  --allow-missing-template-keys=false \
  --template='{{.metadata.name}}'
#
# ============================================================
# 11. --show-managed-fields
# ============================================================
#
# If true, includes managedFields when displaying objects
# in JSON or YAML format.
#
# managedFields contains Kubernetes field-management
# information, including which manager manages fields.
#
# Example:
#
kubectl certificate approve csr-sqgzp \
  -o yaml \
  --show-managed-fields=true
#
# This is mainly useful when troubleshooting resource
# ownership and field-management behavior.
#
# ============================================================
# 12. -h, --help
# ============================================================
#
# Displays help information for the approve command.
#
kubectl certificate approve --help
#
# ============================================================
# 13. PRACTICAL WORKFLOW
# ============================================================
#
# Step 1: List pending CSRs:
#
kubectl get csr
#
# Step 2: Inspect the CSR:
#
kubectl describe csr csr-sqgzp
#
# Step 3: Review the requested identity and permissions.
#         Approve only if the request is trusted.
#
# Step 4: Approve the CSR:
#
kubectl certificate approve csr-sqgzp
#
# Step 5: Check its status:
#
kubectl get csr csr-sqgzp
#
# Step 6: Inspect the issued certificate:
#
kubectl get csr csr-sqgzp -o yaml
#
# Look for the certificate field in the CSR status.
# It may take some time for the signing controller to issue it.
#
# ============================================================
# 14. QUICK REFERENCE
# ============================================================
#
# Approve a CSR by name:
#   kubectl certificate approve csr-sqgzp
#
# Approve using a manifest:
#   kubectl certificate approve -f csr.yaml
#
# Force an update even if already approved:
#   kubectl certificate approve csr-sqgzp --force
#
# Use a Kustomize directory:
#   kubectl certificate approve -k ./certificate-config/
#
# Process a directory recursively:
#   kubectl certificate approve -f ./certificates/ -R
#
# Display output as YAML:
#   kubectl certificate approve csr-sqgzp -o yaml
#
# Display help:
#   kubectl certificate approve --help
#
# ============================================================
# IMPORTANT REMINDER
# ============================================================
#
# Approving a CSR is not a routine action to perform blindly.
# A signed certificate can grant significant access.
#
# Always verify:
#   1. Who requested the certificate?
#   2. Which identity is being requested?
#   3. Which groups and usages are requested?
#   4. Is the requester authorized to receive it?
#
# Approve only after checking that the request is legitimate.
#
# ============================================================
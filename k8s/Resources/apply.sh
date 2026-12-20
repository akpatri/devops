#!/bin/bash

set -e

echo "=================================="
echo " Kubernetes Resource Apply Tool"
echo "=================================="

# Ask for Kubernetes resource path
read -rp "Enter Kubernetes resource YAML path: " RESOURCE_FILE

if [[ ! -f "$RESOURCE_FILE" ]]; then
    echo "Error: Resource file not found!"
    exit 1
fi

# Ask for environment file path
read -rp "Enter environment (.env) file path: " ENV_FILE

if [[ ! -f "$ENV_FILE" ]]; then
    echo "Error: Environment file not found!"
    exit 1
fi

# Load environment variables
set -a
source "$ENV_FILE"
set +a

# Generate final Kubernetes YAML
GENERATED_FILE=$(mktemp --suffix=.yaml)

# Expand variables and their default values
eval "cat <<EOF
$(cat "$RESOURCE_FILE")
EOF" > "$GENERATED_FILE"

echo ""
echo "=================================="
echo " Generated Kubernetes Manifest"
echo "=================================="

cat "$GENERATED_FILE"

echo ""
read -rp "Apply this resource to Kubernetes? (y/n): " CONFIRM

if [[ "$CONFIRM" == "y" || "$CONFIRM" == "Y" ]]; then
    kubectl apply -f "$GENERATED_FILE"
    echo "Resource applied successfully!"
else
    echo "Operation cancelled."
fi

# Clean up
rm -f "$GENERATED_FILE"
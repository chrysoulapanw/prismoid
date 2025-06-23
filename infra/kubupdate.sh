#!/usr/bin/env bash

# Extract the region value from ../infra/var.tf
REGION=$(awk -F '"' '/variable "region"/ {getline; getline; print $2}' ./var.tf)

# Validate that region was found
if [ -z "$REGION" ]; then
  echo "Error: Could not extract region from ../infra/var.tf"
  exit 1
fi

aws eks --region "$REGION" update-kubeconfig --name my-cluster

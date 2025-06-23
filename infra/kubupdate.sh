#!/usr/bin/env bash

# Prompt for region
read -p "Enter AWS region (e.g., us-east-2): " REGION
if [ -z "$REGION" ]; then
  echo "Region is required. Exiting."
  exit 1
fi

aws eks --region "$REGION" update-kubeconfig --name my-cluster

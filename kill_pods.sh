#!/bin/bash

# Namespaces where you want to delete pods
namespaces=("app1" "app2")

for ns in "${namespaces[@]}"; do
  echo "Deleting all pods in namespace: $ns"

  # Get all pod names in the current namespace
  pods=$(kubectl get pods -n "$ns" --no-headers -o custom-columns=":metadata.name")

  # Check if any pods exist
  if [ -z "$pods" ]; then
    echo "No pods found in namespace $ns"
    continue
  fi

  # Loop and delete each pod
  for pod in $pods; do
    echo "Deleting pod: $pod"
    kubectl delete pod "$pod" -n "$ns"
  done
done

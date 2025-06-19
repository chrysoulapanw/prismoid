#!/bin/bash

# Colors
BOLD_GREEN='\033[1;32m'
RESET='\033[0m'

# Deploy the application
echo "Applying deployment.yaml..."
kubectl apply -f deployment.yaml

# Wait until the LoadBalancer has an external hostname
echo "Waiting for the LoadBalancer to get an external hostname..."

while true; do
  HOSTNAME=$(kubectl get svc app1-java-vuln-app-service -n app1 -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
  if [[ -n "$HOSTNAME" ]]; then
    break
  fi
  echo "Still waiting for LoadBalancer..."
  sleep 5
done

APP_URL="http://$HOSTNAME/app"

# Probe the application with curl until HTTP 200, 302, or 403 is returned
echo "Probing application endpoint with curl until it's ready (usually takes about 1-2 min)"

TIMER=0
while true; do
  HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "$APP_URL")
  if [[ "$HTTP_STATUS" == "200" || "$HTTP_STATUS" == "302" || "$HTTP_STATUS" == "403" ]]; then
    break
  fi
  echo "[$TIMER sec] Still waiting for app to become ready (HTTP $HTTP_STATUS)..."
  sleep 5
  ((TIMER+=5))
done

# Print the result
echo -e "\n\n\nApplication is now accessible behind this link:\n"
echo -e "${BOLD_GREEN}$APP_URL${RESET}\n\n\n"

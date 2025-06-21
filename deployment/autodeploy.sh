#!/bin/bash

# Colors
BOLD_GREEN='\033[1;32m'
RESET='\033[0m'

# Load API_URL from parent/infra/outputs/url.env
ENV_FILE="../infra/outputs/url.env"

if [ ! -f "$ENV_FILE" ]; then
  echo "❌ Missing file: $ENV_FILE"
  exit 1
fi

# Source the environment file
source "$ENV_FILE"

# Validate
if [[ -z "$API_URL" || ! "$API_URL" =~ ^https:// ]]; then
  echo "❌ Invalid or missing API_URL in $ENV_FILE"
  exit 1
fi

# Apply deployment.yaml with envsubst
echo "Applying deployment.yaml with API_URL=$API_URL..."
API_URL="$API_URL" envsubst < deployment.yaml | kubectl apply -f -

# Wait for LoadBalancer hostname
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

# Probe until it's ready
echo "Probing application endpoint with curl until it's ready..."
TIMER=0
while true; do
  HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "$APP_URL")
  if [[ "$HTTP_STATUS" == "200" || "$HTTP_STATUS" == "302" || "$HTTP_STATUS" == "403" ]]; then
    break
  fi
  echo "[$TIMER sec] Still waiting (HTTP $HTTP_STATUS)..."
  sleep 5
  ((TIMER+=5))
done

# Final output
echo -e "\n\n\nApplication is now accessible behind this link:\n"
echo -e "${BOLD_GREEN}$APP_URL${RESET}\n\n\n"

#!/bin/bash

# Target file
TARGET_FILE="./app/src/main/resources/templates/landing.html"

# Check if the file exists
if [ ! -f "$TARGET_FILE" ]; then
  echo "❌ File not found: $TARGET_FILE"
  exit 1
fi

# Extract the actual API URL from terraform output
API_URL=$(terraform output -raw api_gateway_url | grep -Eo '^https://[^ ]+')

# Validate extraction
if [[ -z "$API_URL" ]]; then
  echo "❌ Could not extract API URL from terraform output."
  exit 1
fi

# Replace placeholder in file
sed -i "s|REPLACE_WITH_YOUR_API|$API_URL|g" "$TARGET_FILE"

echo "✅ Updated API URL to: $API_URL"
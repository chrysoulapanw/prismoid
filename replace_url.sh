#!/bin/bash

# Target JS file
TARGET_FILE="./app/src/main/resources/templates/landing.html"

# Check if file exists
if [ ! -f "$TARGET_FILE" ]; then
  echo "❌ File not found: $TARGET_FILE"
  exit 1
fi

# Extract API base URL from Terraform output
API_BASE=$(terraform output -raw api_gateway_url | grep -Eo '^https://[^ ]+')

# Validate
if [[ -z "$API_BASE" ]]; then
  echo "❌ Failed to extract API base URL from terraform output."
  exit 1
fi

# Construct full line
NEW_LINE="const API_URL = \"$API_BASE/score\";"

# Replace the line that starts with const API_URL =
sed -i "s|^const API_URL = .*|$NEW_LINE|" "$TARGET_FILE"

echo "✅ Updated API_URL in $TARGET_FILE to:"
echo "$NEW_LINE"

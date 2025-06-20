#!/bin/bash

# Paths
TARGET_FILE="./app/src/main/resources/templates/landing.html"
URL_FILE="infra/outputs/url.env"

# Check if files exist
if [ ! -f "$TARGET_FILE" ]; then
  echo "❌ File not found: $TARGET_FILE"
  exit 1
fi

if [ ! -f "$URL_FILE" ]; then
  echo "❌ File not found: $URL_FILE"
  exit 1
fi

# Extract API URL from .env file
API_BASE=$(grep "^API_URL=" "$URL_FILE" | cut -d '=' -f2- | tr -d '\r\n')

# Validate
if [[ ! "$API_BASE" =~ ^https:// ]]; then
  echo "❌ Invalid API_URL value: $API_BASE"
  exit 1
fi

# Construct the replacement line with 4 leading spaces
NEW_LINE="    const API_URL = \"$API_BASE/score\";"

# Replace the matching line (regardless of current leading space)
sed -i "s|^[[:space:]]*const API_URL = .*|$NEW_LINE|" "$TARGET_FILE"

echo "✅ Updated API_URL in $TARGET_FILE to:"
echo "$NEW_LINE"

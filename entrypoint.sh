#!/bin/bash

echo "🔍 entrypoint.sh starting"
echo "API_URL=${API_URL}"

# Correct full path to landing.html
TARGET_FILE="$CATALINA_HOME/webapps/app/WEB-INF/classes/templates/landing.html"

if [[ -f "$TARGET_FILE" ]]; then
  echo "✅ Found landing.html at: $TARGET_FILE"
  echo "⚙️ Replacing API_URL..."
  sed -i 's|const API_URL *= *".*";|    const API_URL = "'"${API_URL}/score"'";|' "$TARGET_FILE"
else
  echo "❌ landing.html not found at expected path: $TARGET_FILE"
  find $CATALINA_HOME/webapps/app -name landing.html
fi

# Start Tomcat
echo "🚀 Starting Tomcat..."
exec catalina.sh run

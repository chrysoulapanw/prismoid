#!/bin/bash

# Replace the placeholder in landing.html with the environment variable
#sed -i "s|^[[:space:]]*const API_URL = .*|    const API_URL = \"${API_URL}/score\";|" /usr/local/tomcat/webapps/app/WEB-INF/classes/templates/landing.html

# Start Tomcat
#./usr/local/tomcat/bin/catalina.sh run


#!/bin/bash

echo "🔍 entrypoint.sh starting"
echo "API_URL=${API_URL}"

# Wait for landing.html to appear (max 30s)
MAX_WAIT=30
TIMER=0
while true; do
  TARGET_FILE=$(find $CATALINA_HOME/webapps -name landing.html | head -n1)
  if [[ -f "$TARGET_FILE" ]]; then
    break
  fi
  if (( TIMER >= MAX_WAIT )); then
    echo "❌ Timed out waiting for landing.html to appear"
    break
  fi
  echo "⏳ Waiting for landing.html to be unpacked..."
  sleep 1
  ((TIMER++))
done

if [[ -f "$TARGET_FILE" ]]; then
  echo "✅ Found landing.html at: $TARGET_FILE"
  echo "⚙️ Replacing API_URL..."
  sed -i 's|const API_URL *= *".*";|    const API_URL = "'"${API_URL}/score"'";|' "$TARGET_FILE"
else
  echo "⚠️ Skipping API_URL injection (landing.html not found)"
fi

# Start Tomcat
echo "🚀 Starting Tomcat..."
exec catalina.sh run

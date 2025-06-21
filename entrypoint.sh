#!/bin/bash

# Replace the placeholder in landing.html with the environment variable
sed -i "s|^[[:space:]]*const API_URL = .*|    const API_URL = \"${API_URL}/score\";|" /usr/local/tomcat/webapps/ROOT/app/src/main/resources/templates/landing.html

# Start Tomcat
exec catalina.sh run

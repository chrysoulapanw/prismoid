#!/bin/bash

# Replace the placeholder in landing.html with the environment variable
sed -i "s|^[[:space:]]*const API_URL = .*|    const API_URL = \"${API_URL}/score\";|" /usr/local/tomcat/webapps/app/WEB-INF/classes/templates/landing.html

# Start Tomcat
exec /usr/local/tomcat/bin/catalina.sh run

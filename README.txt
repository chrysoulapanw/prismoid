Pre-requisite: No Default VPC exists. You can delete deafult VPC in us-east-2 before running this demo.
This code also assumes usage of us-east-2 (Ohio) region of AWS.

1. Deploy infrastructure

cd infra
terraform init
terraform apply

2. Update kubeconfig on local machine

./kubupdate.sh

2. Deploy Prisma Defender

3. Run CI/CD Pipeline to build container and push to ECR

4. Deploy application, while adjusting ECR address as per your environment and account ID.

cd deployment
kubectl apply -f deployment.yaml

5. Export host name (this will add your application exposed LB address as HOST in your local machine). Exploitation uses $HOST, hence this is required.

export HOST=$(kubectl get svc app1-java-vuln-app-service -n app1 -o jsonpath='{.status.loadBalancer.ingress[*].hostname}')
export HOST2=$(kubectl get svc app2-java-vuln-app-service -n app2 -o jsonpath='{.status.loadBalancer.ingress[*].hostname}')

6. Go to app on a browser with appending service endpoint (Load Balancer Address) with  /app

7. Exploit web app

./exploit.sh

8. Act upon malicious intend

./create_vm.sh

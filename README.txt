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

5. Go to app on a browser with appending service endpoint (Load Balancer Address) with  /app

6. Exploit web app

./exploit.sh

7. Act upon malicious intend

./create_vm.sh to Create Rogue VM
./admin-takeover.sh to overtake cloud account by creating new admin user

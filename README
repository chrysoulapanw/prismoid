# 🛡️ Cloud Security Demo: EKS + CDR + Vulnerable App

This demo sets up a simulated cloud environment in AWS to demonstrate detection and response capabilities using a custom vulnerable web application and simulated attacker behavior.

---

## 📍 Overview

This demo includes:

- AWS EKS cluster provisioned with Terraform  
- CI/CD pipeline to build and push a vulnerable container image to ECR  
- CDR (Cloud Detection & Response) can be used as an option 
- A deliberately exploitable web app  
- Simulated attacker scripts

> **Region:** `us-east-2 (Ohio)`  
> **Important:** The **default VPC must be deleted** in this region before beginning.
> ** To delte default VPC use delete_default_vpc.sh

---

## ⚙️ Deployment & Execution Instructions

```bash
# 1. Deploy Infrastructure
cd infra
terraform init
terraform apply

# 2. Update kubeconfig on local machine
./kubupdate.sh

# 3. Deploy CDR Agent
# Use your Cortex Cloud CDR deployment instructions

# 4. Run ./replace_url.sh to provide proper API GW link to application (const API_URL = "REPLACE_WITH_YOUR_API/score" line in ./app/src/main/resources/templates/landing.html). Commit the code to GitHub.

# 5. Run CI/CD Pipeline on Github Actions to build container image (make sure that you have configured Github Secrets and you have configured your ECR container registry based on your AWS account ID)

# 6. Deploy the Application (update registry/repository%image in deployment.yaml first)
cd deployment
./autodeploy.sh
# Then open the link (keep in mind that it may take up to 1 min, while DNS address is propagated and URL is accessible)

# 7. Exploit the Web App
./exploit.sh

# 8. Simulate Malicious Intent
./create_vm.sh
./admin-takeover.sh

# 9. If you want to rerun exploitationa and acting on malicious activities do the following:

Delete created EC2 (if you used ./create_vm.sh) and Key Pair for EC2
Delete IAM used (if you used ./admin_takover.sh)
./kill_pod.sh - this will re-create container without influencing exposed Load Balancer URL. You will have fresh container to exploit it again.

# 10. Clean up 

Delete created EC2 (if you used ./create_vm.sh) and Key Pair for EC2
Delete IAM used (if you used ./admin_takover.sh)
cd deployment
kubectl delete -f deployment.yaml
cd ..
cd infra
terraform destroy
delete pem files from current directory
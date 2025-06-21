# 🛡️ Cloud Security Demo: EKS + CDR + Vulnerable App

  

This demo sets up a simulated cloud environment in AWS to demonstrate detection and response capabilities using a custom vulnerable web application and simulated attacker behavior.

  
---
 

## 📍 Overview

  
This demo includes:

- AWS EKS cluster provisioned with Terraform
- CI/CD pipeline to build and push a vulnerable container image to ECR
- CDR (Cloud Detection & Response) can be used as an option to protect against attack
- A deliberately exploitable web app
- Simulated attacker scripts
---  
 
### 🔧 Architecture Summary

- **EKS Cluster** runs container with vulnerable frontend app - Arkanoid game 
- **API Gateway** receives score data for the player from the app after game is over
 - **API Gateway** URL is dynamic and allocated during "terraform apply". API_URL is dynamically fed to deployment.yaml, which is feeding it to container image during deployment (as entripoint)
- **Lambda Function** processes the request based on API GW trigger and stores it in **DynamoDB**. When game is over Lambda fuction reads the top 3 scorers from Dynamo DB and represents in game score card.
- **ECR Registry** stores container image that is being build via CI/CD pipeline in Github Actions. Container images is then deployed in EMS Cluster.  
- **S3 Buckets** simulate C2 infrastructure as malicious scripts are stored there.
- **GitHub Actions** build the container image and push it to **ECR**
---  
### 🔧 Important Pre-requisites

  - **Ensure that all scripts are executable**: 
```bash
chmod +x [script name]
Example: chmod +x delete_default_vpc.sh 
```

  - **This demo uses Region (sorry it is hardcoded)**:  `us-east-2 (Ohio)`
  - **Important: The default VPC must be deleted in this region before beginning**
 -  **To delete default VPC automatically use script**
```bash
./delete_default_vpc.sh
```
---  

## ⚙️ Deployment & Execution Instructions

---  

## 1. Deploy Infrastructure

  
```bash
cd  infra
terraform  init
terraform  apply
```

## 2. Update kubeconfig on local machine

```bash
./kubupdate.sh
```

## 3. Deploy CDR Agent
- Use your CDR product deployment instructions

  

## 4. Run CI/CD Pipeline on Github Actions to build container image (make sure that you have configured Github Secrets and you have configured your ECR container registry based on your AWS account ID)

          aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
          aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}


## 5. Deploy the Application (update registry/repository/image in deployment.yaml before running the script)

    spec:
      containers:
        - name: app1-java-vuln-app
          image: XXXXXXXXXXXXXX.dkr.ecr.us-east-2.amazonaws.com/my-ecr:funapp-latest
          imagePullPolicy: Always
          ports:
            - containerPort: 8080

```bash
cd  deployment
./autodeploy.sh
```

## Then open the link that you will see in your terminal where you are running deployment script (keep in mind that it may take up to 2 min, while DNS address is propagated and URL is accessible)

  

## 6. Exploit the Web App

```bash
./exploit.sh
```

  

## 7. Simulate Malicious Intent

```bash

./create_vm.sh
./admin-takeover.sh

```

## 8. If you want to rerun exploitation and acting on malicious activities do the following:

  
- Delete created EC2 (if you used ./create_vm.sh) and Key Pair for EC2
- Delete IAM used (if you used ./admin_takover.sh)
- Use ./kill_pod.sh - this will re-create container without influencing exposed Load Balancer URL. You will have fresh container to exploit it again.

  

## 9. Clean up

- Delete created EC2 (if you used ./create_vm.sh) and Key Pair for EC2
- Delete IAM used (if you used ./admin_takover.sh)
```bash
cd deployment
kubectl delete -f deployment.yaml
cd ..
cd infra
terraform destroy
```
- Delete pem files from current directory
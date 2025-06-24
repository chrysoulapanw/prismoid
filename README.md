
## 🛡️ Cloud Security Demo: EKS + CDR + Vulnerable App

This demo sets up a simulated cloud environment in AWS to demonstrate detection and response capabilities using a custom vulnerable web application and simulated attacker behavior.

---

### 📍 Overview

  

This demo includes:


- Infratructure (EKS Cluster, API GW, ECR, Lambda Function, Dynamo DB and S3 Bucket) provisioned with Terraform
- CI/CD pipeline to build and push a vulnerable container image to ECR
- A deliberately exploitable web app that is deployed as a container on EKS Cluster
- Application deployment scripts
- Simulated attacker scripts
- CDR (Cloud Detection & Response) can be used as an option to protect against attack

---

### 🔧 Architecture Summary

  

-  **EKS Cluster** runs container with vulnerable frontend app - Arkanoid game
-  **API Gateway** receives score data for the player from the app after game is over
-  **API Gateway** URL is dynamic and allocated during "terraform apply". API_URL is dynamically fed to deployment.yaml, which is feeding it to container image during deployment (as entripoint)
-  **Lambda Function** processes the request based on API GW trigger and stores it in **DynamoDB**. When game is over Lambda fuction reads the top 3 scorers from Dynamo DB and represents in game score card.
-  **ECR Registry** stores container image that is being build via CI/CD pipeline in Github Actions. Container images is then deployed in EMS Cluster.
-  **S3 Buckets** simulate C2 infrastructure as malicious scripts are stored there.
-  **GitHub Actions** build the container image and push it to **ECR**

---

### 🧱 Application Architecture Overview

### 🎮 **1. Frontend (Static JS/HTML App)**

-   A classic **JavaScript-based game UI** (e.g., Arkanoid), rendered from `landing.html`. 
-   The game includes:
    -   A username prompt
    -   Game logic
    -   Score submission via `API_URL/score`
-   API URL is injected at container runtime via environment variable replacement in the HTML using `sed`.
- ---
### 🌐 **2. Backend API (Score Submission Endpoint)**

-   Hosted separately (not part of this container).
-   Exposed via **AWS API Gateway** (e.g., `https://<id>.execute-api.us-east-2.amazonaws.com/score`)
-   Receives POST requests with JSON payload: `{ user: string, score: number }`
-   Backed by a **Lambda function**  which is writing input to **DynamoDB or similar** triggered by API GW data processing
---
### 🐳 **3. Containerization & Build**

-   **Multi-stage Docker build:**
    -   **Stage 1:** Uses `maven:3.8.4-jdk-11` to build a WAR from Java source in `/app`
    -   **Stage 2:** Based on `tomcat:9.0-slim`, where:
        -   The WAR is unpacked manually to `/usr/local/tomcat/webapps/app`
        -   `entrypoint.sh` is used to inject `API_URL` at runtime
-   **Tomcat** serves the unpacked app

---
### ☸️ **4. Kubernetes Deployment**

-   Deployed into the `app1` namespace
-   Kubernetes manifest includes:
    -   **Deployment** with the container
        -   The `API_URL` is passed in as an environment variable from a parameter file (`url.env`)
        -   `entrypoint.sh` runs before Tomcat starts, dynamically replacing the URL in the static HTML
    -   **LoadBalancer Service**
        -   Exposes port `80` externally
        -   Proxies traffic to container port `8080`
        -   Waits for an external hostname to become available
---

### 📦 **5. Deployment Automation**

-   A custom `autodeploy.sh` script does the following:
    -   Reads `API_URL` from `infra/outputs/url.env`
    -   Injects it into `deployment.yaml` using `envsubst`
    -   Applies the manifest with `kubectl`
    -   Waits for Load Balancer DNS
    -   Probes the app until it returns HTTP 200/302/403
    -   Finally prints the accessible game URL
---
### 🔁 Runtime Flow

1.  User opens browser and accesses the game via Load Balancer
2.  Game starts and gets `API_URL` dynamically injected into JS
3.  Game submits score to `API_URL/score` (served by API Gateway)
4.  Lambda Function processes API and stores score in DynamoDB
5. After game ends Lambda Function returns Top 3 scorers from Dynamo DB

---

### 🔧 Important Pre-requisites


-  **Ensure that all scripts are executable**:

```bash
chmod  +x [script name]
Example:  chmod  +x  delete_default_vpc.sh
```

### ⚙️ Deployment & Execution Instructions

---

### 1. Deploy Infrastructure

- Update AWS region that you are planning to use in /infra/var.tf file
- Notice! **Select the region that supports T2 instances** (as infrastructure uses T2 in this demo): i.e. US: us‑east‑1, us‑east‑2, us‑west‑1, us‑west‑2, us‑gov‑west‑1, us‑gov‑east‑1, ca‑central‑1, ca‑west‑1, eu‑west‑1, eu‑west‑2, eu‑central‑1, eu‑west‑3, eu‑south‑1.
-  **Delete default VPC in your selected AWS region**: To do that run the script below. It will take your Selected AWS Region from var.tf and delete Default VPC there. This script shall be executed from the root directory.


```bash
./delete_default_vpc.sh
```

- Deploy the infrastructure using Terraform

```bash
cd  infra
terraform  init
terraform  apply
```

### 2. Update kubeconfig on local machine

```bash
./kubupdate.sh
```

### 3. Deploy CDR Agent
- Use your CDR product deployment instructions

### 4. Run CI/CD Pipeline on Github Actions to build container image
  
- You need to create repository secrets and add AWS key, AWS Secret key and Selected AWS Region there (same region that you configured in /infra/var.tf)
- Create AWS Key and AWS Secret Key in AWS Console - IAM and save keys 
- Go to Repository Settings->Secrets and Variables->Action and add the following

```bash
AWS_ACCESS_KEY_ID
AWS_SECRET_ACCESS_KEY
AWS_REGION
```

### 5. Deploy the Application 
  
- Modify the following part of /deployment/deployment.yaml file with your Account ID and Selected AWS Region (same region that you configured in /infra/var.tf)

```bash

spec:
  containers:
   - name: app1-java-vuln-app
     image: <Account-ID>.dkr.ecr.<Selected AWS Region>.amazonaws.com/my-ecr:funapp-latest
      imagePullPolicy: Always
  ports:
  - containerPort: 8080
```

  

```bash
cd  deployment
./autodeploy.sh
```

- Then open the link that you will see in your terminal where you are running deployment script (keep in mind that it may take up to 2 min, while DNS address is propagated and URL is accessible)

### 6. Exploit the Web App

- ./exploit.sh will exploit the application and create remote shell
- ./remote_exec.sh can be used to excute remote shell commands 

```bash
./exploit.sh
./remote_exec.sh whoami
```
### 7. Simulate Malicious Intent

- Run malicious intent scripts
- ./create_vm.sh will create EC2 instance that hacker can use for his malicious activities
- ./admin-takover.sh will create additional aministrator on AWS account

```bash
./create_vm.sh
./admin-takeover.sh
```

- create_vm.sh creates EC2 instance that attacker can further use for malicious intent
- As additional step, it is also possible to copy miner.sh script to EC2 instance created by execution of create_vm.sh to imulate attacker doin cryptomining on EC2
- admin-takover.sh creates new admin user on account (username can be also modified pre-Terraform in var.tf)


### 8. If you want to rerun exploitation and acting on malicious activities do the following:
- Delete created EC2 (if you used ./create_vm.sh) and Key Pair for EC2
- Delete IAM used (if you used ./admin_takover.sh)
- Use ./kill_pod.sh - this will re-create container without influencing exposed Load Balancer URL. You will have fresh container to exploit it again.
  
### 9. Clean up (IMPORTANT TO DO IT TO AVOID COSTS)

- Delete created EC2 (if you used ./create_vm.sh) and Key Pair for EC2 (**MUST BE DONE OTHERWISE terraform destroy WILL FAIL**)
- Delete IAM user (if you used ./admin_takover.sh) (**MUST BE DONE OTHERWISE you expose your environment**)
- Delete pem files from root directory
- Clean up the infrastructure by deleting application deployment from EKS Cluster and destroying infrastructure

```bash
cd  deployment
kubectl  delete  -f  deployment.yaml
cd  ..
cd  infra
terraform  destroy
```

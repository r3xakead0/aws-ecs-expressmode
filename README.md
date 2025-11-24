# AWS ECS Express Mode Demo

From container image to HTTPS endpoint in one step with ECS Express Mode.

## Overview

This project demonstrates how to deploy a **simple web application** to AWS ECS using **ECR** (Elastic Container Registry) and **ECS Express Mode** for quick and simplified deployment. 

## Prerequisites

- Docker installed
- AWS CLI configured with credentials that have permissions for ECR and ECS  
- AWS account with ECR and ECS permissions

## Project structure

```text
aws-ecs-expressmode/
├── Dockerfile
├── app/
│   ├── package.json
│   └── server.js
└── .gitignore
```

## Step 1: Get Your AWS Account ID

```bash
aws sts get-caller-identity --query Account --output text
```

## Step 2: Create ECR Repository

```bash
aws ecr create-repository --repository-name aws-ecr-expressmode --region <your-region>
```

Replace `<your-region>` with your AWS region (e.g., `us-east-1`, `us-west-2`)

## Step 3: Authenticate Docker to ECR

```bash
aws ecr get-login-password --region <your-region> \
  | docker login --username AWS --password-stdin <your-account-id>.dkr.ecr.<your-region>.amazonaws.com
```

Replace:
- `<your-region>` with your AWS region
- `<your-account-id>` with your AWS account ID from Step 1

## Step 4: Build Docker Image

```bash
docker build --platform=linux/amd64 -t aws-ecr-expressmode .
```

> Why --platform=linux/amd64? 
> This ensures compatibility with ECS/Fargate tasks that run on x86_64 architecture.

## Step 5: Tag the Image

```bash
docker tag aws-ecr-expressmode:latest <your-account-id>.dkr.ecr.<your-region>.amazonaws.com/ecs-ecr-demo-2025:latest
```

## Step 6: Push to ECR

```bash
docker push <your-account-id>.dkr.ecr.<your-region>.amazonaws.com/aws-ecr-expressmode:latest
```

## Step 7: Deploy with ECS Express Mode

### Option A: Using the Console

1. Go to AWS ECS Console
2. Select "Express Mode"
4. Choose your ECR image: `aws-ecr-expressmode5:latest`
5. Configure
   - Container port: 3000
   - Health check path: /health
   - Optionally: auto scaling, env vars, networking, logging
6. Click "Create"

ECS Express Mode will automatically:
- Create VPC and networking
- Set up security groups
- Configures load balancer with target groups , listeners & rules .
- Deploy your container
- Provide a public endpoint

### Option B: Using AWS CLI

```bash
aws ecs create-express-gateway-service \
  --image "<your-account-id>.dkr.ecr.<region>.amazonaws.com/aws-ecr-expressmode:latest" \
  --execution-role-arn arn:aws:iam::<your-account-id>:role/ecsTaskExecutionRole \
  --infrastructure-role-arn arn:aws:iam::<your-account-id>:role/ecsInfrastructureRoleForExpressServices \
  --container-port 3000 \
  --health-check-path "/health" \
  --monitor-resources

```

> This command creates the Express Mode service with the health check path that points to your health endpoint.

## Local Testing

Test the container locally before pushing:

```bash
docker run -p 8080:3000 aws-ecr-expressmode
```

Then check:

```bash
curl http://localhost:8080
```



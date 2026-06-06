# One-Month DevOps Prep Plan

## Week 1: Local Foundations

- Run the app with Docker Compose.
- Explain each service and network connection.
- Add API tests and break/fix one dependency.
- Learn Docker image layers, ports, volumes, and health checks.

## Week 2: AWS Infrastructure

- Provision VPC, subnets, ALB, EC2 ASG, RDS, Redis, and S3 with Terraform.
- Connect through SSM Session Manager.
- Explain why EC2 and RDS live in private subnets.
- Draw the route table and security group flow.

## Week 3: CI/CD and Security

- Configure GitHub Actions OIDC to AWS.
- Build and push images to ECR.
- Deploy via ASG instance refresh.
- Move secrets into SSM Parameter Store or Secrets Manager.
- Add least-privilege IAM policies.

## Week 4: Operations

- Create CloudWatch dashboards and alarms.
- Simulate API failure and recover.
- Roll back a bad image.
- Restore RDS from snapshot.
- Load test the ALB and watch ASG scaling.
- Practice explaining the architecture in five minutes.


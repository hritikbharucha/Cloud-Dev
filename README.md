# AWS DevOps Platform Project

Production-style cloud project for practicing AWS, EC2, Terraform, Docker, CI/CD, observability, and incident response.

## What This Builds

An internal job-processing platform:

- API service accepts file-processing jobs.
- Worker consumes jobs from Redis.
- PostgreSQL stores job metadata.
- S3 stores uploaded artifacts in AWS mode.
- EC2 instances run Docker containers behind an Application Load Balancer.
- Terraform provisions AWS infrastructure.
- GitHub Actions builds, pushes, and deploys images.

## Architecture

```text
Developer
  |
GitHub Actions
  |
ECR
  |
Route 53 / optional
  |
Application Load Balancer
  |
EC2 Auto Scaling Group in private subnets
  |
Docker Compose: api + worker
  |        |        |
 RDS    Redis      S3
  |
CloudWatch Logs, Metrics, Alarms
```

## Repository Layout

```text
apps/api/                 FastAPI API service
apps/worker/              Python background worker
infra/terraform/          AWS infrastructure
.github/workflows/        CI/CD pipeline
docs/                     runbooks and learning plan
docker-compose.yml        local development stack
```

## Local Quickstart

```bash
cd aws-devops-platform
docker compose up --build
```

Or:

```bash
make up
```

Then open:

- API: http://localhost:8000/docs
- Frontend placeholder: http://localhost:8080

Create a job:

```bash
curl -X POST http://localhost:8000/jobs \
  -H "Content-Type: application/json" \
  -d '{"filename":"demo.txt","operation":"checksum"}'
```

List jobs:

```bash
curl http://localhost:8000/jobs
```

## AWS Deployment Path

1. Create an AWS account or use a sandbox account.
2. Create a GitHub OIDC role or use short-lived AWS credentials.
3. Create Terraform backend resources:
   - S3 bucket for state
   - DynamoDB table for locks
4. Configure `infra/terraform/envs/dev/terraform.tfvars`.
5. Run Terraform.
6. Push Docker images to ECR.
7. Deploy through GitHub Actions.

See [docs/one-month-plan.md](docs/one-month-plan.md) and [docs/runbook.md](docs/runbook.md).

## Skills You Will Practice

- VPCs, subnets, NAT, route tables
- EC2 launch templates and Auto Scaling Groups
- ALB health checks and target groups
- IAM roles and least privilege
- SSM Session Manager instead of SSH
- Docker and ECR
- RDS, ElastiCache, and S3
- Terraform modules and remote state
- GitHub Actions CI/CD
- CloudWatch logs, metrics, and alarms
- Rollbacks, scaling, and incident response

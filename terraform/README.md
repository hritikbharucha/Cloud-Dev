# Terraform

This Terraform config provisions a learning-friendly AWS EC2 deployment:

- VPC with public and private subnets
- NAT Gateway
- Application Load Balancer
- EC2 Auto Scaling Group
- ECR repositories
- RDS PostgreSQL
- ElastiCache Redis
- S3 artifact bucket
- IAM instance profile
- CloudWatch alarms
- SSM parameters

## Usage

Create backend resources first, then edit `envs/dev/backend.tf` and `envs/dev/terraform.tfvars`.

```bash
cd infra/terraform/envs/dev
terraform init
terraform plan
terraform apply
```

Do not commit real `*.tfvars` files.


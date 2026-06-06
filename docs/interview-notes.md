# Interview Notes

## How To Explain This Project

"I built a small job-processing platform on AWS. The app is containerized and runs on EC2 instances in an Auto Scaling Group behind an ALB. Terraform provisions the VPC, private subnets, security groups, RDS, Redis, S3, IAM roles, CloudWatch alarms, and ECR repositories. GitHub Actions builds images, pushes to ECR, and triggers an ASG instance refresh for deployment. I use SSM instead of SSH and store runtime configuration in SSM Parameter Store."

## Talking Points

- Public subnets host only ingress components like ALB and NAT.
- App instances, RDS, and Redis are private.
- Security groups allow ALB to app, app to database, app to Redis.
- EC2 role pulls images from ECR and reads parameters from SSM.
- GitHub Actions uses OIDC instead of long-lived access keys.
- ASG instance refresh gives a simple EC2 deployment primitive.
- CloudWatch alarms detect unhealthy targets, high CPU, and database pressure.


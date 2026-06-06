# Operations Runbook

## Check Service Health

```bash
curl https://YOUR_DOMAIN/health
```

Expected result:

```json
{"status":"ok"}
```

## Use SSM To Inspect An Instance

```bash
aws ssm start-session --target INSTANCE_ID
```

Useful commands on the instance:

```bash
docker ps
docker logs platform-api
docker logs platform-worker
```

## Roll Back A Deployment

1. Find the previous image tag in ECR or GitHub Actions.
2. Update the SSM parameter `/devops-platform/dev/image_tag`.
3. Start an ASG instance refresh.

```bash
aws autoscaling start-instance-refresh \
  --auto-scaling-group-name devops-platform-dev
```

## Restore RDS From Snapshot

1. Pick the latest healthy snapshot.
2. Restore to a new DB instance.
3. Update the database secret or SSM parameter.
4. Restart app instances with an ASG refresh.

## Common Failure Modes

- ALB returns 503: target group has no healthy instances.
- API starts but jobs never complete: worker cannot connect to Redis or DB.
- EC2 cannot pull image: instance role lacks ECR permissions.
- Private subnet cannot reach ECR: NAT Gateway or VPC endpoints are missing.
- GitHub Actions cannot deploy: OIDC trust policy or role permissions are wrong.


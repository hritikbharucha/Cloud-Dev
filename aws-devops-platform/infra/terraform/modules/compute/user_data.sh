#!/bin/bash
set -euxo pipefail

dnf update -y
dnf install -y docker awscli
systemctl enable --now docker

cat >/etc/systemd/system/platform.service <<'EOF'
[Unit]
Description=DevOps Platform containers
After=docker.service
Requires=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/local/bin/start-platform.sh
ExecStop=/usr/bin/docker rm -f platform-api platform-worker

[Install]
WantedBy=multi-user.target
EOF

cat >/usr/local/bin/start-platform.sh <<'EOF'
#!/bin/bash
set -euxo pipefail

AWS_REGION="${aws_region}"
IMAGE_TAG=$(aws ssm get-parameter --name "${image_tag_parameter}" --query "Parameter.Value" --output text --region "$${AWS_REGION}")
DATABASE_URL=$(aws ssm get-parameter --name "${database_url_parameter}" --with-decryption --query "Parameter.Value" --output text --region "$${AWS_REGION}")
REDIS_URL=$(aws ssm get-parameter --name "${redis_url_parameter}" --query "Parameter.Value" --output text --region "$${AWS_REGION}")

aws ecr get-login-password --region "$${AWS_REGION}" | docker login --username AWS --password-stdin "$(echo "${api_repository_url}" | cut -d/ -f1)"

docker rm -f platform-api platform-worker || true
docker pull "${api_repository_url}:$${IMAGE_TAG}"
docker pull "${worker_repository_url}:$${IMAGE_TAG}"

docker run -d --name platform-api \
  --restart unless-stopped \
  -p 8000:8000 \
  -e DATABASE_URL="$${DATABASE_URL}" \
  -e REDIS_URL="$${REDIS_URL}" \
  -e AWS_REGION="$${AWS_REGION}" \
  -e S3_BUCKET="${s3_bucket}" \
  "${api_repository_url}:$${IMAGE_TAG}"

docker run -d --name platform-worker \
  --restart unless-stopped \
  -e DATABASE_URL="$${DATABASE_URL}" \
  -e REDIS_URL="$${REDIS_URL}" \
  -e AWS_REGION="$${AWS_REGION}" \
  -e S3_BUCKET="${s3_bucket}" \
  "${worker_repository_url}:$${IMAGE_TAG}"
EOF

chmod +x /usr/local/bin/start-platform.sh
systemctl enable --now platform.service

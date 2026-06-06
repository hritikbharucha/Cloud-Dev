output "database_url_parameter" {
  value = aws_ssm_parameter.database_url.name
}

output "redis_url_parameter" {
  value = aws_ssm_parameter.redis_url.name
}

output "artifact_bucket_name" {
  value = aws_s3_bucket.artifacts.bucket
}


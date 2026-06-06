output "alb_dns_name" {
  value = module.compute.alb_dns_name
}

output "artifact_bucket" {
  value = module.data.artifact_bucket_name
}

output "api_repository_url" {
  value = module.compute.api_repository_url
}

output "worker_repository_url" {
  value = module.compute.worker_repository_url
}


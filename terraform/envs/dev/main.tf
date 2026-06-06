terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "network" {
  source = "../../modules/network"

  name               = local.name
  vpc_cidr           = var.vpc_cidr
  public_subnets     = var.public_subnets
  private_subnets    = var.private_subnets
  availability_zones = var.availability_zones
}

module "data" {
  source = "../../modules/data"

  name                = local.name
  vpc_id              = module.network.vpc_id
  private_subnet_ids  = module.network.private_subnet_ids
  private_subnet_cidrs = var.private_subnets
  db_username         = var.db_username
  db_password         = var.db_password
  artifact_bucket     = var.artifact_bucket
}

module "compute" {
  source = "../../modules/compute"

  name                   = local.name
  aws_region             = var.aws_region
  vpc_id                 = module.network.vpc_id
  public_subnet_ids      = module.network.public_subnet_ids
  private_subnet_ids     = module.network.private_subnet_ids
  instance_type          = var.instance_type
  desired_capacity       = var.desired_capacity
  min_size               = var.min_size
  max_size               = var.max_size
  database_url_parameter = module.data.database_url_parameter
  redis_url_parameter    = module.data.redis_url_parameter
  s3_bucket              = module.data.artifact_bucket_name
}

module "observability" {
  source = "../../modules/observability"

  name             = local.name
  asg_name         = module.compute.asg_name
  target_group_arn = module.compute.target_group_arn
  target_group_arn_suffix = module.compute.target_group_arn_suffix
  alb_arn_suffix   = module.compute.alb_arn_suffix
}

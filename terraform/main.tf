terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region
}

module "networking" {
  source = "./modules/networking"

  vpc_cidr         = "10.0.0.0/22"
  igw_name         = "vikunja-igw"
  ngw_name         = "vikunja-ngw"
  route_cidr_block = "0.0.0.0/0"
  route_table_name = "vikunja-rt"
}

resource "aws_route53_zone" "main" {
  name = var.alb_alias
}

module "acm" {
  source = "./modules/acm"

  alb_alias       = var.alb_alias
  route53_zone_id = aws_route53_zone.main.zone_id
}

module "security" {
  source = "./modules/security"

  vpc_id             = module.networking.vpc_id
  alb_sg_name        = "alb_sg"
  alb_sg_description = "Allow inbound HTTPS from anywhere and outbound HTTPS traffic to anywhere and outbound traffic to the application"

  ecs_task_sg_name        = "ecs_task_sg"
  ecs_task_sg_description = "Allow inbound traffic to the application from the alb_sg security group and allow all outbound traffic"

  alb_https_ingress_cidr_ipv4 = "0.0.0.0/0"
  alb_https_egress_cidr       = "0.0.0.0/0"
  container_port              = var.container_port
  application_protocol        = "tcp"

  efs_sg_name        = "efs_sg"
  efs_sg_description = "Allow inbound NFS traffic from the ECS tasks"
}

module "load-balancing" {
  source = "./modules/load-balancing"

  vpc_id                         = module.networking.vpc_id
  target_group_port              = var.container_port
  security_groups                = [module.security.alb_sg_id]
  subnets                        = module.networking.public_subnet_ids
  acm_certificate_validation_arn = module.acm.acm_certificate_validation_arn
}

resource "aws_route53_record" "alb_alias" {
  zone_id = aws_route53_zone.main.zone_id
  name    = var.alb_alias
  type    = "A"

  alias {
    name                   = module.load-balancing.alb_dns_name
    zone_id                = module.load-balancing.alb_zone_id
    evaluate_target_health = var.evaluate_target_health
  }
}

resource "aws_ecr_repository" "main" {
  name = var.ecr_repository_name
}

resource "aws_ecr_registry_scanning_configuration" "main" {
  scan_type = var.scan_type

  rule {
    scan_frequency = var.scan_frequency
    repository_filter {
      filter      = aws_ecr_repository.main.name
      filter_type = "WILDCARD"
    }
  }
}

module "efs" {
  source = "./modules/efs"

  efs_sg_id          = module.security.efs_sg_id
  private_subnet_ids = module.networking.private_subnets_ids
  nonroot_user_gid   = 65532
  nonroot_user_uid   = 65532
}

module "ecs" {
  source = "./modules/ecs"

  efs_file_system_arn       = module.efs.efs_file_system_arn
  efs_file_system_id        = module.efs.efs_file_system_id
  efs_access_point_files_id = module.efs.efs_access_point_files_id
  efs_access_point_db_id    = module.efs.efs_access_point_db_id
  ecr_repository_url        = aws_ecr_repository.main.repository_url
  image_tag                 = "latest"
  container_port            = var.container_port
  target_group_arn          = module.load-balancing.target_group_arn
  private_subnet_ids        = module.networking.private_subnets_ids
  ecs_task_sg_id            = module.security.ecs_task_sg_id
}
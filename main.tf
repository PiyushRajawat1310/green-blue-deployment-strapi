terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

locals {
  common_tags = {
    Project     = var.app_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

module "network" {
  source = "./modules/network"

  vpc_cidr            = var.vpc_cidr
  public_subnet_count = var.public_subnet_count
  private_subnet_count = var.private_subnet_count
}

module "ecs_blue_green" {
  source = "./modules/ecs_blue_green"

  app_name           = var.app_name
  environment        = var.environment
  vpc_id             = module.network.vpc_id
  private_subnets    = module.network.private_subnets
  public_subnets     = module.network.public_subnets
  container_port     = 1337
  health_check_path  = var.health_check_path
  aws_region         = var.aws_region

  tags = local.common_tags
}

module "codedeploy" {
  source = "./modules/codedeploy"

  app_name                 = var.app_name
  environment              = var.environment
  ecs_cluster_name         = module.ecs_blue_green.ecs_cluster_name
  ecs_service_name         = module.ecs_blue_green.ecs_service_name
  alb_listener_arn         = module.ecs_blue_green.alb_listener_arn
  blue_target_group_arn    = module.ecs_blue_green.blue_target_group_arn
  green_target_group_arn   = module.ecs_blue_green.green_target_group_arn
  deployment_config_name   = var.deployment_config_name

  tags = local.common_tags
}

resource "aws_ecr_repository" "strapi" {
  name                 = var.ecr_repository_name
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = merge(local.common_tags, {
    Name = "${var.app_name}-${var.environment}-ecr"
  })
}


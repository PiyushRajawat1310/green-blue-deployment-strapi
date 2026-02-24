variable "aws_region" {
  description = "AWS region to deploy resources into."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC that will be created."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_count" {
  description = "Number of public subnets to create for the ALB."
  type        = number
  default     = 2
}

variable "private_subnet_count" {
  description = "Number of private subnets to create for ECS tasks."
  type        = number
  default     = 2
}

variable "ecr_repository_name" {
  description = "Name of the ECR repository to create for Strapi images."
  type        = string
  default     = "strapi"
}

variable "app_name" {
  description = "Base name for the Strapi application."
  type        = string
  default     = "strapi"
}

variable "environment" {
  description = "Deployment environment name (e.g., dev, staging, prod)."
  type        = string
  default     = "prod"
}

variable "health_check_path" {
  description = "Health check path for the ALB target groups."
  type        = string
  default     = "/_health"
}

variable "deployment_config_name" {
  description = "CodeDeploy deployment configuration name."
  type        = string
  default     = "CodeDeployDefault.ECSCanary10Percent5Minutes"
}


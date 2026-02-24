variable "app_name" {
  type        = string
  description = "Application name used for resource naming."
}

variable "environment" {
  type        = string
  description = "Environment name (e.g., dev, staging, prod)."
}

variable "vpc_id" {
  type        = string
  description = "VPC ID for ALB and ECS target groups."
}

variable "public_subnets" {
  type        = list(string)
  description = "Public subnet IDs for ALB."
}

variable "private_subnets" {
  type        = list(string)
  description = "Private subnet IDs for ECS tasks."
}

variable "container_port" {
  type        = number
  description = "Container port Strapi listens on."
}

variable "health_check_path" {
  type        = string
  description = "Health check path for ALB target groups."
}

variable "aws_region" {
  type        = string
  description = "AWS region (used for logging, if needed)."
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to created resources."
  default     = {}
}


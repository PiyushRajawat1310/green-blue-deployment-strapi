variable "app_name" {
  type        = string
  description = "Application name used for CodeDeploy."
}

variable "environment" {
  type        = string
  description = "Environment name (e.g., dev, staging, prod)."
}

variable "ecs_cluster_name" {
  type        = string
  description = "ECS cluster name hosting the service."
}

variable "ecs_service_name" {
  type        = string
  description = "ECS service name for blue/green deployments."
}

variable "alb_listener_arn" {
  type        = string
  description = "ARN of the ALB listener used for production traffic."
}

variable "blue_target_group_arn" {
  type        = string
  description = "ARN of the blue target group."
}

variable "green_target_group_arn" {
  type        = string
  description = "ARN of the green target group."
}

variable "deployment_config_name" {
  type        = string
  description = "CodeDeploy deployment configuration name."
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to created resources."
  default     = {}
}


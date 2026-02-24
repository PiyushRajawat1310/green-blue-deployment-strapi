output "alb_dns_name" {
  description = "DNS name of the application load balancer."
  value       = module.ecs_blue_green.alb_dns_name
}

output "ecs_cluster_name" {
  description = "Name of the ECS cluster."
  value       = module.ecs_blue_green.ecs_cluster_name
}

output "ecs_service_name" {
  description = "Name of the ECS service."
  value       = module.ecs_blue_green.ecs_service_name
}

output "codedeploy_app_name" {
  description = "Name of the CodeDeploy application."
  value       = module.codedeploy.codedeploy_app_name
}

output "ecs_task_execution_role_arn" {
  description = "ARN of the ECS task execution role."
  value       = module.ecs_blue_green.ecs_task_execution_role_arn
}

output "ecs_task_role_arn" {
  description = "ARN of the ECS task role."
  value       = module.ecs_blue_green.ecs_task_role_arn
}

output "ecr_repository_url" {
  description = "ECR repository URL for pushing Strapi images."
  value       = aws_ecr_repository.strapi.repository_url
}

output "ecr_repository_name" {
  description = "ECR repository name."
  value       = aws_ecr_repository.strapi.name
}




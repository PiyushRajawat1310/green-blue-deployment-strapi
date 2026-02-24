output "ecs_cluster_name" {
  value       = aws_ecs_cluster.this.name
  description = "Name of the ECS cluster."
}

output "ecs_service_name" {
  value       = aws_ecs_service.strapi.name
  description = "Name of the ECS service."
}

output "alb_dns_name" {
  value       = aws_lb.this.dns_name
  description = "DNS name of the ALB."
}

output "alb_listener_arn" {
  value       = aws_lb_listener.http.arn
  description = "ARN of the HTTP listener."
}

output "blue_target_group_arn" {
  value       = aws_lb_target_group.blue.arn
  description = "ARN of the blue target group."
}

output "green_target_group_arn" {
  value       = aws_lb_target_group.green.arn
  description = "ARN of the green target group."
}

output "ecs_task_execution_role_arn" {
  value       = aws_iam_role.ecs_task_execution.arn
  description = "ARN of the ECS task execution role."
}

output "ecs_task_role_arn" {
  value       = aws_iam_role.ecs_task.arn
  description = "ARN of the ECS task role."
}



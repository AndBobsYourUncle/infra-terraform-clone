output "service_name" {
  description = "Name of the ECS service"
  value       = aws_ecs_service.main.name
}

output "service_arn" {
  description = "ARN of the ECS service"
  value       = aws_ecs_service.main.id
}

output "task_definition_arn" {
  description = "ARN of the task definition"
  value       = aws_ecs_task_definition.main.arn
}

output "security_group_id" {
  description = "Security group ID for the service"
  value       = var.ecs_security_group_id
}

output "service_discovery_service_arn" {
  description = "ARN of the service discovery service"
  value       = var.enable_service_discovery ? aws_service_discovery_service.main[0].arn : null
}

output "target_group_arn" {
  description = "ARN of the target group (if created)"
  value       = length(aws_lb_target_group.main) > 0 ? aws_lb_target_group.main[0].arn : var.alb_target_group_arn
}
variable "service_name" {
  description = "Name of the ECS service"
  type        = string
}

variable "cluster_name" {
  description = "Name of the ECS cluster"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where the service will run"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for the service"
  type        = list(string)
}

variable "alb_target_group_arn" {
  description = "ALB target group ARN (optional for services that don't need ALB)"
  type        = string
  default     = ""
}

variable "alb_security_group_id" {
  description = "ALB security group ID"
  type        = string
}

variable "ecs_security_group_id" {
  description = "Shared ECS services security group ID"
  type        = string
}

variable "service_discovery_namespace_id" {
  description = "Service discovery namespace ID"
  type        = string
}

variable "task_execution_role_arn" {
  description = "Task execution role ARN"
  type        = string
}

variable "task_role_arn" {
  description = "Task role ARN"
  type        = string
}


variable "desired_count" {
  description = "Desired number of tasks"
  type        = number
  default     = 1
}

variable "container_definitions" {
  description = "Container definitions for the task"
  type        = any
}

variable "cpu" {
  description = "CPU units for the task (256, 512, 1024, etc)"
  type        = number
  default     = 256
}

variable "memory" {
  description = "Memory for the task (512, 1024, 2048, etc)"
  type        = number
  default     = 512
}

variable "container_port" {
  description = "Port that the container exposes (for ALB integration)"
  type        = number
  default     = 8080
}

variable "health_check_path" {
  description = "Health check path for ALB target group"
  type        = string
  default     = "/health"
}

variable "health_check_port" {
  description = "Health check port for ALB target group (defaults to container_port)"
  type        = number
  default     = null
}

variable "enable_service_discovery" {
  description = "Enable service discovery registration"
  type        = bool
  default     = true
}

variable "service_discovery_container_name" {
  description = "Container name to register with service discovery (defaults to service_name)"
  type        = string
  default     = ""
}



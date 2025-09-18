variable "role_name" {
  description = "Name of the IAM role for GitHub Actions deployment"
  type        = string
}

variable "github_org" {
  description = "GitHub organization name"
  type        = string
}

variable "github_repo" {
  description = "GitHub repository name"
  type        = string
}

variable "ecr_repository_arn" {
  description = "ARN of the ECR repository this role can access"
  type        = string
}

variable "create_oidc_provider" {
  description = "Whether to create the GitHub OIDC provider (set to false if it already exists)"
  type        = bool
  default     = true
}

variable "enable_ecs_permissions" {
  description = "Whether to enable ECS deployment permissions"
  type        = bool
  default     = false
}

variable "cluster_name" {
  description = "ECS cluster name for scoped permissions"
  type        = string
  default     = ""
}

variable "service_name" {
  description = "ECS service name for scoped permissions"
  type        = string
  default     = ""
}

variable "task_execution_role_arn" {
  description = "ARN of the ECS task execution role"
  type        = string
  default     = ""
}

variable "task_role_arn" {
  description = "ARN of the ECS task role"
  type        = string
  default     = ""
}
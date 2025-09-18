output "role_arn" {
  description = "ARN of the GitHub Actions deployment role"
  value       = aws_iam_role.github_deploy.arn
}

output "role_name" {
  description = "Name of the GitHub Actions deployment role"
  value       = aws_iam_role.github_deploy.name
}

output "oidc_provider_arn" {
  description = "ARN of the GitHub OIDC provider"
  value       = local.oidc_provider_arn
}

output "ecr_policy_arn" {
  description = "ARN of the ECR access policy"
  value       = aws_iam_policy.ecr_access.arn
}
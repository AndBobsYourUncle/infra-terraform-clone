output "atlantis_user_name" {
  description = "Name of the Atlantis IAM user"
  value       = aws_iam_user.atlantis.name
}

output "atlantis_user_arn" {
  description = "ARN of the Atlantis IAM user"
  value       = aws_iam_user.atlantis.arn
}

output "aws_account_id" {
  description = "Current AWS account ID"
  value       = data.aws_caller_identity.current.account_id
}
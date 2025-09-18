# Include the root terragrunt configuration
include "root" {
  path = find_in_parent_folders()
}

# Create IAM resources directly (no module needed for simple IAM)
terraform {
  source = "."
}

# No dependencies needed for IAM role creation
inputs = {
  environment = "production"
}

# Generate the IAM resources
generate "iam" {
  path      = "main.tf"
  if_exists = "overwrite"
  contents  = <<EOF
# xDS Control Plane specific task role
resource "aws_iam_role" "xds_task_role" {
  name = "production-xds-control-plane-task-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "production-xds-control-plane-task-role"
    Environment = "production"
    Service     = "xds-control-plane"
  }
}

# Policy for xDS control plane to access SSM parameters
resource "aws_iam_role_policy" "xds_task_role_ssm" {
  name = "production-xds-control-plane-ssm"
  role = aws_iam_role.xds_task_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ssm:GetParameter",
          "ssm:GetParameters"
        ]
        Resource = [
          "arn:aws:ssm:*:*:parameter/production/envoy/*"
        ]
      }
    ]
  })
}

# Output the role ARN for other configurations to use
output "task_role_arn" {
  description = "ARN of the xDS control plane task role"
  value       = aws_iam_role.xds_task_role.arn
}

output "task_role_name" {
  description = "Name of the xDS control plane task role"
  value       = aws_iam_role.xds_task_role.name
}
EOF
}
# Data source to check if GitHub OIDC provider already exists
data "aws_iam_openid_connect_provider" "github" {
  count = var.create_oidc_provider ? 0 : 1
  url   = "https://token.actions.githubusercontent.com"
}

# GitHub OIDC Identity Provider (only create if it doesn't exist)
resource "aws_iam_openid_connect_provider" "github" {
  count = var.create_oidc_provider ? 1 : 0
  url   = "https://token.actions.githubusercontent.com"

  client_id_list = ["sts.amazonaws.com"]

  thumbprint_list = [
    "6938fd4d98bab03faadb97b34396831e3780aea1",
    "1c58a3a8518e8759bf075b76b750d4f2df264fcd"
  ]

  tags = {
    Name        = "GitHub Actions OIDC Provider"
    Environment = var.environment
  }
}

# Local value to get the OIDC provider ARN (either existing or newly created)
locals {
  oidc_provider_arn = var.create_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : data.aws_iam_openid_connect_provider.github[0].arn
}

# IAM role for GitHub Actions deployment
resource "aws_iam_role" "github_deploy" {
  name = var.role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = local.oidc_provider_arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }
          StringLike = {
            "token.actions.githubusercontent.com:sub" = "repo:${var.github_org}/${var.github_repo}:*"
          }
        }
      }
    ]
  })

  tags = {
    Name        = var.role_name
    Environment = var.environment
    Repository  = "${var.github_org}/${var.github_repo}"
  }
}

# ECR permissions for the deployment role
resource "aws_iam_policy" "ecr_access" {
  name        = "${var.role_name}-ecr-access"
  description = "ECR access for ${var.github_repo} deployment"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ecr:GetAuthorizationToken"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:PutImage",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload"
        ]
        Resource = var.ecr_repository_arn
      }
    ]
  })
}

# Attach ECR policy to deployment role
resource "aws_iam_role_policy_attachment" "ecr_access" {
  role       = aws_iam_role.github_deploy.name
  policy_arn = aws_iam_policy.ecr_access.arn
}

# Get current AWS account ID
data "aws_caller_identity" "current" {}

# Additional policies for ECS deployment (when we add ECS later)
resource "aws_iam_policy" "ecs_deploy" {
  count       = var.enable_ecs_permissions ? 1 : 0
  name        = "${var.role_name}-ecs-deploy"
  description = "ECS deployment permissions for ${var.github_repo}"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ecs:DescribeServices",
          "ecs:DescribeTasks"
        ]
        Resource = [
          "arn:aws:ecs:*:${data.aws_caller_identity.current.account_id}:service/${var.cluster_name}/${var.service_name}",
          "arn:aws:ecs:*:${data.aws_caller_identity.current.account_id}:task-definition/${var.service_name}:*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "ecs:DescribeTaskDefinition"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "ecs:UpdateService"
        ]
        Resource = "arn:aws:ecs:*:${data.aws_caller_identity.current.account_id}:service/${var.cluster_name}/${var.service_name}"
      },
      {
        Effect = "Allow"
        Action = [
          "ecs:RegisterTaskDefinition"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "iam:PassRole"
        ]
        Resource = compact([
          var.task_execution_role_arn,
          var.task_role_arn
        ])
      }
    ]
  })
}

# Attach ECS policy to deployment role (if enabled)
resource "aws_iam_role_policy_attachment" "ecs_deploy" {
  count      = var.enable_ecs_permissions ? 1 : 0
  role       = aws_iam_role.github_deploy.name
  policy_arn = aws_iam_policy.ecs_deploy[0].arn
}
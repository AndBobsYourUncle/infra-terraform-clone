# Get current AWS account ID
data "aws_caller_identity" "current" {}

# Note: The github-infra-terraform role trust policy was updated manually in AWS Console
# to trust both GitHub OIDC and the Atlantis user. This avoids complex Terraform role management.

# IAM user for Atlantis with minimal permissions
resource "aws_iam_user" "atlantis" {
  name = "atlantis-assume-role"

  tags = {
    Name        = "Atlantis Role Assumption User"
    Purpose     = "Minimal user for Atlantis to assume github-infra-terraform role"
    Environment = var.environment
  }
}

# Policy allowing assume role + minimal S3 for state access (using S3 native locking)
resource "aws_iam_policy" "atlantis_assume_role" {
  name        = "atlantis-assume-role-policy"
  description = "Allows Atlantis to assume the github-infra-terraform role and access Terraform state with S3 native locking"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = "sts:AssumeRole"
        Resource = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/github-infra-terraform"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::terraform-state-andbobsyouruncle-infra-terraform",
          "arn:aws:s3:::terraform-state-andbobsyouruncle-infra-terraform/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "iam:GetUser",
          "iam:GetPolicy",
          "iam:GetPolicyVersion",
          "iam:GetUserPolicy",
          "iam:ListAttachedUserPolicies",
          "iam:ListAccessKeys",
          "iam:TagUser",
          "iam:UntagUser"
        ]
        Resource = [
          "arn:aws:iam::${data.aws_caller_identity.current.account_id}:user/atlantis-assume-role",
          "arn:aws:iam::${data.aws_caller_identity.current.account_id}:policy/atlantis-assume-role-policy"
        ]
      }
    ]
  })
}

# Attach policy to user
resource "aws_iam_user_policy_attachment" "atlantis_assume_role" {
  user       = aws_iam_user.atlantis.name
  policy_arn = aws_iam_policy.atlantis_assume_role.arn
}

# Note: Access key managed manually in AWS console for security
# This avoids storing sensitive credentials in Terraform state
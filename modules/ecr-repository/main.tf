# ECR Repository for container images
resource "aws_ecr_repository" "repo" {
  name                 = var.repository_name
  image_tag_mutability = var.image_tag_mutability

  image_scanning_configuration {
    scan_on_push = var.scan_on_push
  }

  tags = {
    Name        = var.repository_name
    Environment = var.environment
    Application = var.application_name
  }
}

# ECR Repository Policy for cross-account access if needed
resource "aws_ecr_repository_policy" "repo_policy" {
  count      = var.repository_policy != "" ? 1 : 0
  repository = aws_ecr_repository.repo.name
  policy     = var.repository_policy
}

# ECR Lifecycle Policy to manage image retention
resource "aws_ecr_lifecycle_policy" "repo_lifecycle" {
  count      = var.lifecycle_policy != "" ? 1 : 0
  repository = aws_ecr_repository.repo.name
  policy     = var.lifecycle_policy
}
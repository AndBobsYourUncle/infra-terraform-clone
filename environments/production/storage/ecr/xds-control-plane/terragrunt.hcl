# Include the root terragrunt configuration
include "root" {
  path = find_in_parent_folders()
}

# Reference the ECR repository module
terraform {
  source = "../../../../../modules/ecr-repository"
}

# Input variables for the xDS Control Plane ECR repository
inputs = {
  repository_name = "xds-control-plane"
  application_name = "xds-control-plane"
  environment     = "production"

  # Lifecycle policy to keep recent images
  lifecycle_policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last 10 images"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = ["latest"]
          countType     = "imageCountMoreThan"
          countNumber   = 10
        }
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 2
        description  = "Keep images for 30 days"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 30
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}
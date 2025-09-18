# Include the root terragrunt configuration
include "root" {
  path = find_in_parent_folders()
}

# Reference the ECR repository module
terraform {
  source = "../../../../../modules/ecr-repository"
}

# Input variables for the nickpage-tech app ECR repository
inputs = {
  repository_name     = "nickpage-tech"
  application_name    = "nickpage-tech"
  environment         = "production"
  image_tag_mutability = "MUTABLE"
  scan_on_push        = true

  # Basic lifecycle policy to keep last 10 images
  lifecycle_policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last 10 images"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = ["v"]
          countType     = "imageCountMoreThan"
          countNumber   = 10
        }
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 2
        description  = "Delete untagged images older than 1 day"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 1
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}
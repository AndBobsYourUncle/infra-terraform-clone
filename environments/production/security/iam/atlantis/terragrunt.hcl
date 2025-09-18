# Include the root terragrunt configuration
include "root" {
  path = find_in_parent_folders()
}

# Reference the infrastructure module
terraform {
  source = "../../../../../modules/infrastructure"
}

# Input variables for this environment
inputs = {
  environment = "production"
  aws_region  = "us-east-1"
}
# Include the root terragrunt configuration
include "root" {
  path = find_in_parent_folders()
}

# Reference the networking module
terraform {
  source = "../../../../modules/networking"
}

# Input variables for the production VPC
inputs = {
  environment = "production"
  vpc_cidr    = "10.0.0.0/16"
  az_count    = 2  # Start with 2 AZs, can expand later
}
# Include the root terragrunt configuration
include "root" {
  path = find_in_parent_folders()
}

# Dependencies - this needs the VPC to exist first
dependency "networking" {
  config_path = "../../networking/vpc"
}

# Reference the ECS cluster module
terraform {
  source = "../../../../modules/ecs-cluster"
}

# Input variables for the production ECS cluster
inputs = {
  vpc_id                   = dependency.networking.outputs.vpc_id
  environment              = "production"
  enable_container_insights = true
  log_retention_days       = 7  # Keep costs low, increase for production workloads
}
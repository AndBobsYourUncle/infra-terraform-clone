# Include the root terragrunt configuration
include "root" {
  path = find_in_parent_folders()
}

# Dependencies - this needs the VPC and networking to exist first
dependency "networking" {
  config_path = "../../networking/vpc"
}

dependency "certificate" {
  config_path = "../../security/ssl-certificate/nickpage-tech"
}

# Reference the ALB module
terraform {
  source = "../../../../modules/alb"
}

# Input variables for the production ALB
inputs = {
  vpc_id                    = dependency.networking.outputs.vpc_id
  public_subnet_ids         = dependency.networking.outputs.public_subnet_ids
  alb_security_group_id     = dependency.networking.outputs.alb_security_group_id
  environment               = "production"

  # SSL certificate from ACM
  certificate_arn           = dependency.certificate.outputs.certificate_arn

  # ALB settings
  enable_deletion_protection = false  # Set to true for production protection

  # Health check settings for default target group (envoy-front)
  health_check_path = "/ready"
  health_check_port = 9901
}
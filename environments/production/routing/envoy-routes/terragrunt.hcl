# Include the root terragrunt configuration
include "root" {
  path = find_in_parent_folders()
}

# Reference the envoy-routes module
terraform {
  source = "../../../../modules/envoy-routes"
}

# Input variables for Envoy routing configuration
inputs = {
  environment = "production"

  # Combined YAML configuration file
  raw_config_yaml = file("${get_terragrunt_dir()}/configs/config.yaml")

  # Optional: Lambda function ARN for triggering config reload
  # config_reload_function_arn = ""
}
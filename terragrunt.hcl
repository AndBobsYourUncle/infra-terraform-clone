# Root terragrunt configuration
# This file configures shared settings for all environments

# Generate backend configuration to match original setup
generate "backend" {
  path = "backend.tf"
  if_exists = "overwrite_terragrunt"
  contents = <<EOF
terraform {
  backend "s3" {
    bucket       = "terraform-state-andbobsyouruncle-infra-terraform"
    key          = "${path_relative_to_include()}/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }
}
EOF
}

# Generate provider configuration
generate "provider" {
  path = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents = <<EOF
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  # Only assume role when running from Atlantis (not from GitHub Actions which is already in the role)
  dynamic "assume_role" {
    for_each = var.atlantis_assume_role_arn != "" ? [1] : []
    content {
      role_arn = var.atlantis_assume_role_arn
    }
  }
}
EOF
}

# Generate common variables
generate "common_variables" {
  path = "common_variables.tf"
  if_exists = "overwrite_terragrunt"
  contents = <<EOF
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "atlantis_assume_role_arn" {
  description = "ARN of role for Atlantis to assume (empty for GitHub Actions)"
  type        = string
  default     = ""
}

variable "environment" {
  description = "Environment name"
  type        = string
}
EOF
}
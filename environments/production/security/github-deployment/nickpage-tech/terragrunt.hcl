# Include the root terragrunt configuration
include "root" {
  path = find_in_parent_folders()
}

# Dependencies - this needs the ECR repository to exist first
dependency "ecr" {
  config_path = "../../../storage/ecr/nickpage-tech"
}

dependency "ecs_cluster" {
  config_path = "../../../platform/ecs-cluster"
}

dependency "nickpage_tech_service" {
  config_path = "../../../applications/nickpage-tech"
}

# Reference the GitHub deployment module
terraform {
  source = "../../../../../modules/github-deployment"
}

# Input variables for the nickpage-tech GitHub deployment setup
inputs = {
  role_name           = "github-nickpage-tech-deploy"
  github_org          = "AndBobsYourUncle"
  github_repo         = "nickpage-tech"
  ecr_repository_arn  = dependency.ecr.outputs.repository_arn
  environment         = "production"
  create_oidc_provider = false  # OIDC provider already exists
  enable_ecs_permissions = true   # Enable ECS deployment permissions

  # ECS configuration for scoped permissions (imported from dependencies)
  cluster_name = dependency.ecs_cluster.outputs.cluster_name
  service_name = dependency.nickpage_tech_service.outputs.service_name
  task_execution_role_arn = dependency.ecs_cluster.outputs.task_execution_role_arn
  task_role_arn = dependency.ecs_cluster.outputs.task_role_arn
}
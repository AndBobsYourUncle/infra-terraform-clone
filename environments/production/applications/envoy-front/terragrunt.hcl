# Include the root terragrunt configuration
include "root" {
  path = find_in_parent_folders()
}

# Dependencies
dependency "networking" {
  config_path = "../../networking/vpc"
}

dependency "platform_ecs" {
  config_path = "../../platform/ecs-cluster"
}

dependency "platform_alb" {
  config_path = "../../platform/alb"
}

dependency "ecr_envoy_front" {
  config_path = "../../storage/ecr/envoy-front"
}

# Reference the ECS service module
terraform {
  source = "../../../../modules/ecs-service"
}

# Input variables for the Envoy front proxy service
inputs = {
  service_name    = "envoy-front"
  cluster_name    = dependency.platform_ecs.outputs.cluster_name
  vpc_id          = dependency.networking.outputs.vpc_id
  private_subnet_ids = dependency.networking.outputs.private_subnet_ids
  alb_security_group_id = dependency.networking.outputs.alb_security_group_id
  ecs_security_group_id = dependency.networking.outputs.ecs_services_security_group_id
  service_discovery_namespace_id = dependency.platform_ecs.outputs.service_discovery_namespace_id
  task_execution_role_arn = dependency.platform_ecs.outputs.task_execution_role_arn
  task_role_arn = dependency.platform_ecs.outputs.task_role_arn
  environment = "production"

  # Use ALB's default target group
  alb_target_group_arn = dependency.platform_alb.outputs.default_target_group_arn

  # Service configuration
  desired_count = 1
  cpu = 256
  memory = 512
  container_port = 8080
  health_check_port = 9901
  health_check_path = "/ready"

  # Container definition
  container_definitions = [
    {
      name = "envoy-front"
      image = "${dependency.ecr_envoy_front.outputs.repository_url}:latest"
      essential = true

      portMappings = [
        {
          containerPort = 8080
          protocol = "tcp"
        },
        {
          containerPort = 9901
          protocol = "tcp"
        }
      ]

      healthCheck = {
        command = ["CMD-SHELL", "timeout 5s bash -c ':> /dev/tcp/127.0.0.1/8080' || exit 1"]
        interval = 30
        timeout = 5
        retries = 3
        startPeriod = 60
      }

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group" = dependency.platform_ecs.outputs.log_group_name
          "awslogs-region" = "us-east-1"
          "awslogs-stream-prefix" = "envoy-front"
        }
      }

    }
  ]
}
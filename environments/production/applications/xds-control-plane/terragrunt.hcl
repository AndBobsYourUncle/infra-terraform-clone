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

dependency "xds_iam" {
  config_path = "../../security/iam/xds-control-plane"
}

dependency "ecr_xds_control_plane" {
  config_path = "../../storage/ecr/xds-control-plane"
}

# Reference the ECS service module
terraform {
  source = "../../../../modules/ecs-service"
}

# Input variables for the xDS Control Plane service
# Deploy updated xDS with combined YAML config support
inputs = {
  service_name    = "xds-control-plane"
  cluster_name    = dependency.platform_ecs.outputs.cluster_name
  vpc_id          = dependency.networking.outputs.vpc_id
  private_subnet_ids = dependency.networking.outputs.private_subnet_ids
  alb_security_group_id = dependency.networking.outputs.alb_security_group_id
  ecs_security_group_id = dependency.networking.outputs.ecs_services_security_group_id
  service_discovery_namespace_id = dependency.platform_ecs.outputs.service_discovery_namespace_id
  task_execution_role_arn = dependency.platform_ecs.outputs.task_execution_role_arn
  task_role_arn = dependency.xds_iam.outputs.task_role_arn
  environment = "production"

  # No ALB integration (internal service)
  alb_target_group_arn = ""

  # Service configuration
  desired_count = 1  # Single instance for now
  cpu = 256
  memory = 512
  container_port = 18000  # xDS gRPC port
  health_check_path = "/ready"  # We'll add a health endpoint

  # Container definition
  container_definitions = [
    {
      name = "xds-control-plane"
      image = "${dependency.ecr_xds_control_plane.outputs.repository_url}:latest"
      essential = true

      portMappings = [
        {
          containerPort = 18000  # xDS gRPC
          protocol = "tcp"
        },
        {
          containerPort = 8080   # HTTP API (future use)
          protocol = "tcp"
        }
      ]

      environment = [
        {
          name = "ENVIRONMENT"
          value = "production"
        },
        {
          name = "XDS_PORT"
          value = "18000"
        },
        {
          name = "AWS_REGION"
          value = "us-east-1"
        }
      ]

      healthCheck = {
        command = ["CMD-SHELL", "ss -ln | grep :18000 || netstat -ln | grep :18000 || exit 1"]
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
          "awslogs-stream-prefix" = "xds-control-plane"
        }
      }
    }
  ]
}


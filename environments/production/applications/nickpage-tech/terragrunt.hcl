# Include the root terragrunt configuration
include "root" {
  path = find_in_parent_folders()
}

# Updated with base-id fixes

# Dependencies
dependency "networking" {
  config_path = "../../networking/vpc"
}

dependency "platform_ecs" {
  config_path = "../../platform/ecs-cluster"
}

dependency "ecr_nickpage_tech" {
  config_path = "../../storage/ecr/nickpage-tech"
}

dependency "ecr_envoy_ingress" {
  config_path = "../../storage/ecr/envoy-ingress"
}

dependency "ecr_envoy_egress" {
  config_path = "../../storage/ecr/envoy-egress"
}

# Reference the ECS service module
terraform {
  source = "../../../../modules/ecs-service"
}

# Input variables for the Next.js app with Envoy sidecar
inputs = {
  service_name    = "nickpage-tech"
  cluster_name    = dependency.platform_ecs.outputs.cluster_name
  vpc_id          = dependency.networking.outputs.vpc_id
  private_subnet_ids = dependency.networking.outputs.private_subnet_ids
  alb_security_group_id = dependency.networking.outputs.alb_security_group_id
  ecs_security_group_id = dependency.networking.outputs.ecs_services_security_group_id
  service_discovery_namespace_id = dependency.platform_ecs.outputs.service_discovery_namespace_id
  task_execution_role_arn = dependency.platform_ecs.outputs.task_execution_role_arn
  task_role_arn = dependency.platform_ecs.outputs.task_role_arn
  environment = "production"

  # No ALB integration (traffic comes through envoy-front)
  alb_target_group_arn = ""

  # Service discovery should register envoy-ingress container
  service_discovery_container_name = "envoy-ingress"

  # Service configuration
  desired_count = 1
  cpu = 256       # Minimum Fargate configuration
  memory = 512    # Minimum Fargate configuration
  container_port = 8000  # Envoy ingress port
  health_check_path = "/"

  # 3-container task definition (ingress + app + egress)
  container_definitions = [
    {
      name = "envoy-ingress"
      image = "${dependency.ecr_envoy_ingress.outputs.repository_url}:latest"
      essential = true
      cpu = 64      # Minimal for cached traffic
      memory = 128  # Minimal memory needs


      portMappings = [
        {
          containerPort = 8000
          protocol = "tcp"
        },
        {
          containerPort = 9901
          protocol = "tcp"
        }
      ]

      healthCheck = {
        command = ["CMD-SHELL", "timeout 5s bash -c ':> /dev/tcp/127.0.0.1/9901' || exit 1"]
        interval = 30
        timeout = 5
        retries = 3
        startPeriod = 30
      }

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group" = dependency.platform_ecs.outputs.log_group_name
          "awslogs-region" = "us-east-1"
          "awslogs-stream-prefix" = "envoy-ingress"
        }
      }

    },
    {
      name = "nickpage-tech-app"
      image = "${dependency.ecr_nickpage_tech.outputs.repository_url}:latest"
      essential = true
      cpu = 128
      memory = 256

      portMappings = []

      environment = [
        {
          name = "NODE_ENV"
          value = "production"
        },
        {
          name = "PORT"
          value = "3000"
        },
        {
          name = "HOST"
          value = "127.0.0.1"
        },
        {
          name = "HOSTNAME"
          value = "127.0.0.1"
        },
        {
          name = "HTTP_PROXY"
          value = "http://localhost:8001"
        },
        {
          name = "HTTPS_PROXY"
          value = "http://localhost:8001"
        }
      ]

      healthCheck = {
        command = ["CMD", "wget", "-q", "--spider", "--timeout=5", "http://127.0.0.1:3000"]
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
          "awslogs-stream-prefix" = "nickpage-tech-app"
        }
      }

    },
    {
      name = "envoy-egress"
      image = "${dependency.ecr_envoy_egress.outputs.repository_url}:latest"
      essential = true
      cpu = 64      # Minimal CPU needs
      memory = 128  # Minimal memory for connection pools

      portMappings = [
        {
          containerPort = 8001
          protocol = "tcp"
        },
        {
          containerPort = 9903
          protocol = "tcp"
        }
      ]

      healthCheck = {
        command = ["CMD-SHELL", "timeout 5s bash -c ':> /dev/tcp/127.0.0.1/9903' || exit 1"]
        interval = 30
        timeout = 5
        retries = 3
        startPeriod = 30
      }

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group" = dependency.platform_ecs.outputs.log_group_name
          "awslogs-region" = "us-east-1"
          "awslogs-stream-prefix" = "envoy-egress"
        }
      }

    }
  ]
}
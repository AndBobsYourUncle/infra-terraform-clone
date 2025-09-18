# Store combined YAML configuration directly in SSM Parameter Store
resource "aws_ssm_parameter" "envoy_config_yaml" {
  name  = "/${var.environment}/envoy/config/yaml"
  type  = "String"
  value = var.raw_config_yaml

  description = "Combined Envoy YAML configuration for ${var.environment} environment"

  tags = {
    Environment = var.environment
    ManagedBy   = "terraform"
    Service     = "envoy-routes"
  }
}

resource "aws_ssm_parameter" "envoy_routes_version" {
  name  = "/${var.environment}/envoy/routes/version"
  type  = "String"
  value = formatdate("YYYY-MM-DD'T'hh:mm:ssZ", timestamp())

  description = "Version timestamp for Envoy routes configuration"

  tags = {
    Environment = var.environment
    ManagedBy   = "terraform"
    Service     = "envoy-routes"
  }
}

# Optional: Trigger config reload if Lambda function ARN is provided
resource "aws_lambda_invocation" "reload_envoy_config" {
  count = var.config_reload_function_arn != "" ? 1 : 0

  function_name = var.config_reload_function_arn

  input = jsonencode({
    config_parameter = aws_ssm_parameter.envoy_config_yaml.name
    version_parameter = aws_ssm_parameter.envoy_routes_version.name
    environment = var.environment
    timestamp = aws_ssm_parameter.envoy_routes_version.value
  })

  depends_on = [
    aws_ssm_parameter.envoy_config_yaml,
    aws_ssm_parameter.envoy_routes_version
  ]

  # Trigger reload on any config change
  triggers = {
    config_hash = sha256(var.raw_config_yaml)
  }
}
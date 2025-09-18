output "config_parameter_name" {
  description = "Name of the SSM parameter storing the combined Envoy YAML configuration"
  value       = aws_ssm_parameter.envoy_config_yaml.name
}

output "config_parameter_arn" {
  description = "ARN of the SSM parameter storing the combined Envoy YAML configuration"
  value       = aws_ssm_parameter.envoy_config_yaml.arn
}

output "version_parameter_name" {
  description = "Name of the SSM parameter storing the configuration version"
  value       = aws_ssm_parameter.envoy_routes_version.name
}
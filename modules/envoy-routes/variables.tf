# Note: environment variable is provided by terragrunt common_variables.tf

variable "raw_config_yaml" {
  description = "Raw YAML string for combined Envoy configuration (routes and clusters)"
  type        = string
}

variable "config_reload_function_arn" {
  description = "ARN of Lambda function to trigger config reload"
  type        = string
  default     = ""
}
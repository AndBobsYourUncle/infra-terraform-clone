variable "domain_name" {
  description = "Primary domain name for the certificate"
  type        = string
}

variable "subject_alternative_names" {
  description = "List of additional domain names for the certificate (optional)"
  type        = list(string)
  default     = []
}


variable "route53_zone_id" {
  description = "Route53 hosted zone ID for DNS validation (leave empty for manual validation)"
  type        = string
  default     = ""
}
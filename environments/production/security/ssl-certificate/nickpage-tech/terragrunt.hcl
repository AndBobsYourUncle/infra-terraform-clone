# Include the root terragrunt configuration
include "root" {
  path = find_in_parent_folders()
}

# Reference the ACM certificate module
terraform {
  source = "../../../../../modules/acm-certificate"
}

# Input variables for the production SSL certificate
inputs = {
  environment = "production"

  # Domain name for the certificate
  domain_name = "nickpage.tech"

  # Wildcard support for future subdomains
  subject_alternative_names = [
    "*.nickpage.tech"
  ]

  # Optional: If you have a Route53 hosted zone, add the zone ID here for automatic DNS validation
  # Leave empty for manual DNS validation (you'll need to add DNS records manually)
  route53_zone_id = ""
}
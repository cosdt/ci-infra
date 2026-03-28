variable "github_app_id" {
  description = "GitHub App ID"
  type        = string
  default     = "2847493"
}

variable "secret_name" {
  description = "Secrets Manager secret name holding GitHub App credentials"
  type        = string
  default     = "ci_secret-orSIF4"
}

variable "upstream_repo" {
  description = "GitHub upstream repository in owner/repo format"
  type        = string
  default     = "cosdt/UpStream"
}

variable "whitelist_url" {
  description = "GitHub URL to the relay whitelist YAML"
  type        = string
  default     = "https://github.com/cosdt/UpStream/blob/main/whitelist.yaml"
}

variable "whitelist_ttl" {
  description = "Whitelist cache TTL in Redis (seconds)"
  type        = number
  default     = 3600
}

variable "environment" {
  description = "Environment name for resource tagging and naming"
  type        = string
  default     = "crcr-prod"
}

variable "vpc_cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zone_suffixes" {
  description = "Availability zone letter suffixes"
  type        = list(string)
  default     = ["a", "b"]
}

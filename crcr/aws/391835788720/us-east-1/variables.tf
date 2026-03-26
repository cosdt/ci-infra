variable "github_app_id" {
  description = "GitHub App ID"
  type        = string
  default     = "2847493"
}

variable "secret_name" {
  description = "Secrets Manager secret name holding GitHub App and Redis credentials"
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

variable "redis_replication_group_id" {
  description = "ElastiCache replication group ID; used to look up the Redis endpoint"
  type        = string
  default     = ""
}

variable "redis_endpoint" {
  description = "Redis endpoint override; takes precedence over redis_replication_group_id"
  type        = string
  default     = ""
}

variable "redis_login" {
  description = "Redis credentials in username:password format"
  type        = string
  default     = ""
}

# VPC: Lambda must run inside the same VPC as Redis to reach it.
# Provide the name of any existing Lambda already in that VPC;
# its subnet and security group config will be reused.
variable "vpc_lambda_name" {
  description = "Existing Lambda name whose VPC config (subnets + security groups) will be reused"
  type        = string
  default     = ""
}

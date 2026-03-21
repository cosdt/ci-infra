variable "github_app_id" {
  description = "GitHub App ID used by both Lambda functions"
  type        = string
  default     = "2847493"
}

variable "secret_store_name" {
  description = "Secrets Manager secret name holding webhook, GitHub App, Redis, and ClickHouse credentials"
  type        = string
  default     = "ci_secret-orSIF4"
}

variable "upstream_repo" {
  description = "GitHub upstream repository in owner/repo format"
  type        = string
  default     = "cosdt/UpStream"
}

variable "whitelist_url" {
  description = "GitHub blob URL to the relay whitelist YAML"
  type        = string
  default     = "https://github.com/cosdt/UpStream/blob/main/whitelist.yaml"
}

variable "whitelist_ttl_seconds" {
  description = "Whitelist cache TTL in Redis"
  type        = number
  default     = 3600
}

variable "in_progress_workflow_ttl_seconds" {
  description = "TTL for in-progress workflow and pending-close records"
  type        = number
  default     = 10800
}

variable "redis_endpoint" {
  description = "Redis endpoint hostname override for the relay Lambdas. Leave empty to auto-discover or fall back to REDIS_URL from Secrets Manager."
  type        = string
  default     = ""
}

variable "redis_login" {
  description = "Optional Redis login override in username:password format paired with redis_endpoint"
  type        = string
  default     = ""
}

variable "shared_redis_replication_group_id" {
  description = "Optional shared ElastiCache replication group ID to query for REDIS_ENDPOINT"
  type        = string
  default     = ""
}

variable "lambda_subnet_ids" {
  description = "Optional subnet IDs override for running the relay Lambdas inside a VPC so they can reach private Redis"
  type        = list(string)
  default     = []
}

variable "lambda_security_group_ids" {
  description = "Optional security group IDs override for the relay Lambdas when lambda_subnet_ids is set"
  type        = list(string)
  default     = []
}

variable "shared_network_lambda_name" {
  description = "Optional existing Lambda function name whose VPC config should be reused when lambda_subnet_ids and lambda_security_group_ids are not set"
  type        = string
  default     = ""
}

variable "clickhouse_url" {
  description = "ClickHouse HTTP endpoint for CI result ingestion"
  type        = string
}

variable "clickhouse_user" {
  description = "ClickHouse user for the result Lambda"
  type        = string
  default     = "admin"
}

variable "clickhouse_database" {
  description = "ClickHouse database for the result Lambda"
  type        = string
  default     = "default"
}

variable "log_level" {
  description = "Lambda logging level"
  type        = string
  default     = "INFO"
}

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

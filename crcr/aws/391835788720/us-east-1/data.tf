# Look up Redis endpoint from ElastiCache when redis_replication_group_id is provided.
data "aws_elasticache_replication_group" "redis" {
  count = var.redis_replication_group_id != "" ? 1 : 0

  replication_group_id = var.redis_replication_group_id
}

# Borrow subnet and security group config from an existing Lambda in the same VPC as Redis.
data "aws_lambda_function" "vpc_source" {
  count = var.vpc_lambda_name != "" ? 1 : 0

  function_name = var.vpc_lambda_name
}

locals {
  secret_store_arn = "arn:aws:secretsmanager:${local.aws_region}:${local.aws_account_id}:secret:${var.secret_name}"

  # redis_endpoint takes precedence; fall back to auto-discovered address.
  resolved_redis_endpoint = var.redis_endpoint != "" ? var.redis_endpoint : (
    var.redis_replication_group_id != "" ? data.aws_elasticache_replication_group.redis[0].primary_endpoint_address : ""
  )
  resolved_redis_login = var.redis_login

  # VPC config is derived from vpc_source; empty lists mean Lambda runs outside VPC.
  lambda_subnet_ids         = var.vpc_lambda_name != "" ? data.aws_lambda_function.vpc_source[0].vpc_config[0].subnet_ids : []
  lambda_security_group_ids = var.vpc_lambda_name != "" ? data.aws_lambda_function.vpc_source[0].vpc_config[0].security_group_ids : []
  use_lambda_vpc            = var.vpc_lambda_name != ""
}

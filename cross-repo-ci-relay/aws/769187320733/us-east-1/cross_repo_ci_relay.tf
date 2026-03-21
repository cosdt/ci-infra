data "aws_elasticache_replication_group" "shared_redis" {
  count = var.shared_redis_replication_group_id != "" ? 1 : 0

  replication_group_id = var.shared_redis_replication_group_id
}

data "aws_lambda_function" "shared_network" {
  count = var.shared_network_lambda_name != "" ? 1 : 0

  function_name = var.shared_network_lambda_name
}

locals {
  secret_store_arn = "arn:aws:secretsmanager:${local.aws_region}:${local.aws_account_id}:secret:${var.secret_store_name}"
  resolved_redis_endpoint = var.redis_endpoint != "" ? var.redis_endpoint : (
    var.shared_redis_replication_group_id != "" ? data.aws_elasticache_replication_group.shared_redis[0].primary_endpoint_address : ""
  )
  resolved_redis_login = var.redis_login
  resolved_lambda_subnet_ids = length(var.lambda_subnet_ids) > 0 ? var.lambda_subnet_ids : (
    var.shared_network_lambda_name != "" ? data.aws_lambda_function.shared_network[0].vpc_config[0].subnet_ids : []
  )
  resolved_lambda_security_group_ids = length(var.lambda_security_group_ids) > 0 ? var.lambda_security_group_ids : (
    var.shared_network_lambda_name != "" ? data.aws_lambda_function.shared_network[0].vpc_config[0].security_group_ids : []
  )
  use_lambda_vpc = length(local.resolved_lambda_subnet_ids) > 0 && length(local.resolved_lambda_security_group_ids) > 0

  webhook_zip = abspath("../../../assets/cross_repo_ci_webhook/deployment.zip")
  result_zip  = abspath("../../../assets/cross_repo_ci_result/deployment.zip")
}

resource "aws_iam_role" "cross_repo_ci_relay" {
  name = "cross-repo-ci-relay-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "cross_repo_ci_relay_basic_exec" {
  role       = aws_iam_role.cross_repo_ci_relay.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "cross_repo_ci_relay_vpc_exec" {
  count      = local.use_lambda_vpc ? 1 : 0
  role       = aws_iam_role.cross_repo_ci_relay.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

resource "aws_iam_role_policy" "cross_repo_ci_relay_secrets" {
  name = "cross-repo-ci-relay-secrets-access"
  role = aws_iam_role.cross_repo_ci_relay.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["secretsmanager:GetSecretValue"]
      Resource = [local.secret_store_arn]
    }]
  })
}

resource "aws_lambda_function" "cross_repo_ci_webhook" {
  function_name = "cross_repo_ci_webhook"
  role          = aws_iam_role.cross_repo_ci_relay.arn

  runtime          = "python3.10"
  handler          = "lambda_function.lambda_handler"
  filename         = local.webhook_zip
  source_code_hash = filebase64sha256(local.webhook_zip)

  timeout     = 30
  memory_size = 512

  environment {
    variables = {
      GITHUB_APP_ID                    = var.github_app_id
      REDIS_ENDPOINT                   = local.resolved_redis_endpoint
      REDIS_LOGIN                      = local.resolved_redis_login
      SECRET_STORE_ARN                 = local.secret_store_arn
      UPSTREAM_REPO                    = var.upstream_repo
      WHITELIST_URL                    = var.whitelist_url
      WHITELIST_TTL_SECONDS            = tostring(var.whitelist_ttl_seconds)
      IN_PROGRESS_WORKFLOW_TTL_SECONDS = tostring(var.in_progress_workflow_ttl_seconds)
      LOG_LEVEL                        = var.log_level
    }
  }

  dynamic "vpc_config" {
    for_each = local.use_lambda_vpc ? [1] : []
    content {
      security_group_ids = local.resolved_lambda_security_group_ids
      subnet_ids         = local.resolved_lambda_subnet_ids
    }
  }
}

resource "aws_lambda_function_url" "cross_repo_ci_webhook" {
  function_name      = aws_lambda_function.cross_repo_ci_webhook.function_name
  authorization_type = "NONE"
}

resource "aws_lambda_permission" "cross_repo_ci_webhook_public" {
  statement_id           = "FunctionUrlAllowPublic"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.cross_repo_ci_webhook.function_name
  principal              = "*"
  function_url_auth_type = "NONE"
}

resource "aws_lambda_function" "cross_repo_ci_result" {
  function_name = "cross_repo_ci_result"
  role          = aws_iam_role.cross_repo_ci_relay.arn

  runtime          = "python3.10"
  handler          = "lambda_function.lambda_handler"
  filename         = local.result_zip
  source_code_hash = filebase64sha256(local.result_zip)

  timeout     = 30
  memory_size = 512

  environment {
    variables = {
      GITHUB_APP_ID                    = var.github_app_id
      REDIS_ENDPOINT                   = local.resolved_redis_endpoint
      REDIS_LOGIN                      = local.resolved_redis_login
      SECRET_STORE_ARN                 = local.secret_store_arn
      UPSTREAM_REPO                    = var.upstream_repo
      WHITELIST_URL                    = var.whitelist_url
      CLICKHOUSE_URL                   = var.clickhouse_url
      CLICKHOUSE_USER                  = var.clickhouse_user
      CLICKHOUSE_DATABASE              = var.clickhouse_database
      WHITELIST_TTL_SECONDS            = tostring(var.whitelist_ttl_seconds)
      IN_PROGRESS_WORKFLOW_TTL_SECONDS = tostring(var.in_progress_workflow_ttl_seconds)
      LOG_LEVEL                        = var.log_level
    }
  }

  dynamic "vpc_config" {
    for_each = local.use_lambda_vpc ? [1] : []
    content {
      security_group_ids = local.resolved_lambda_security_group_ids
      subnet_ids         = local.resolved_lambda_subnet_ids
    }
  }
}

resource "aws_lambda_function_url" "cross_repo_ci_result" {
  function_name      = aws_lambda_function.cross_repo_ci_result.function_name
  authorization_type = "NONE"
}

resource "aws_lambda_permission" "cross_repo_ci_result_public" {
  statement_id           = "FunctionUrlAllowPublic"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.cross_repo_ci_result.function_name
  principal              = "*"
  function_url_auth_type = "NONE"
}

output "cross_repo_ci_webhook_function_url" {
  value       = aws_lambda_function_url.cross_repo_ci_webhook.function_url
  description = "GitHub App webhook URL; configure the GitHub App webhook as <url>/github/webhook"
}

output "cross_repo_ci_result_function_url" {
  value       = aws_lambda_function_url.cross_repo_ci_result.function_url
  description = "CI result ingestion URL; post results to <url>/ci/result"
}

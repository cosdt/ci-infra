locals {
  webhook_zip = abspath("../../../assets/lambdas-download/cross-repo-ci-webhook.zip")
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
      GITHUB_APP_ID         = var.github_app_id
      REDIS_ENDPOINT        = local.resolved_redis_endpoint
      REDIS_LOGIN           = local.resolved_redis_login
      SECRET_STORE_ARN      = local.secret_store_arn
      UPSTREAM_REPO         = var.upstream_repo
      WHITELIST_URL         = var.whitelist_url
      WHITELIST_TTL_SECONDS = tostring(var.whitelist_ttl)
    }
  }

  dynamic "vpc_config" {
    for_each = local.use_lambda_vpc ? [1] : []
    content {
      security_group_ids = local.lambda_security_group_ids
      subnet_ids         = local.lambda_subnet_ids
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

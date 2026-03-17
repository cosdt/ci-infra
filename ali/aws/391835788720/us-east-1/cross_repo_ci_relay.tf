# cross_repo_ci_relay — two Lambda functions
#
# Prerequisites before `terraform apply`:
#   1. Build and copy both zips:
#        cd test-infra/aws/lambda/cross_repo_ci_relay
#        make prepare
#        cp webhook/deployment.zip <ci-infra>/ali/assets/cross_repo_ci_webhook/deployment.zip
#        cp result/deployment.zip  <ci-infra>/ali/assets/cross_repo_ci_result/deployment.zip
#
#   2. Create one JSON secret in AWS Secrets Manager and pass its ARN via
#      SECRET_STORE_ARN. The secret must contain these keys:
#        GITHUB_WEBHOOK_SECRET
#        GITHUB_APP_PRIVATE_KEY
#        CLICKHOUSE_PASSWORD
#        REDIS_URL

locals {
  secret_store_arn = "arn:aws:secretsmanager:ap-southeast-1:769187320733:secret:ci_secret-orSIF4"

  webhook_zip = abspath("../../../assets/cross_repo_ci_webhook/deployment.zip")
  result_zip  = abspath("../../../assets/cross_repo_ci_result/deployment.zip")
}

# ─── Shared IAM role ────────────────────────────────────────────────────────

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

resource "aws_iam_role_policy" "cross_repo_ci_relay_secrets" {
  name = "cross-repo-ci-relay-secrets-access"
  role = aws_iam_role.cross_repo_ci_relay.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = ["secretsmanager:GetSecretValue"]
      Resource = [local.secret_store_arn]
    }]
  })
}

# ─── Webhook Lambda ─────────────────────────────────────────────────────────

resource "aws_lambda_function" "cross_repo_ci_webhook" {
  function_name = "cross_repo_ci_webhook"
  role          = aws_iam_role.cross_repo_ci_relay.arn

  runtime  = "python3.10"
  handler  = "lambda_function.lambda_handler"
  filename = local.webhook_zip
  source_code_hash = filebase64sha256(local.webhook_zip)

  timeout     = 30
  memory_size = 512

  environment {
    variables = {
      GITHUB_APP_ID         = "2847493"
      SECRET_STORE_ARN      = local.secret_store_arn
      UPSTREAM_REPO         = "cosdt/UpStream"
      WHITELIST_PATH        = "https://github.com/cosdt/UpStream/blob/main/whitelist.yaml"
      WHITELIST_TTL_SECONDS = "3600"
      LOG_LEVEL             = "INFO"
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

# ─── Result Lambda ──────────────────────────────────────────────────────────

resource "aws_lambda_function" "cross_repo_ci_result" {
  function_name = "cross_repo_ci_result"
  role          = aws_iam_role.cross_repo_ci_relay.arn

  runtime  = "python3.10"
  handler  = "lambda_function.lambda_handler"
  filename = local.result_zip
  source_code_hash = filebase64sha256(local.result_zip)

  timeout     = 30
  memory_size = 512

  environment {
    variables = {
      GITHUB_APP_ID         = "2847493"
      SECRET_STORE_ARN      = local.secret_store_arn
      UPSTREAM_REPO         = "cosdt/UpStream"
      WHITELIST_PATH        = "https://github.com/cosdt/UpStream/blob/main/whitelist.yaml"
      CLICKHOUSE_USER       = "admin"
      CLICKHOUSE_DATABASE   = "default"
      WHITELIST_TTL_SECONDS = "3600"
      LOG_LEVEL             = "INFO"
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

# ─── Outputs ────────────────────────────────────────────────────────────────

output "cross_repo_ci_webhook_function_url" {
  value       = aws_lambda_function_url.cross_repo_ci_webhook.function_url
  description = "GitHub App webhook URL — configure as: <url>/github/webhook"
}

output "cross_repo_ci_result_function_url" {
  value       = aws_lambda_function_url.cross_repo_ci_result.function_url
  description = "CI result ingestion URL — POST to: <url>/ci/result"
}

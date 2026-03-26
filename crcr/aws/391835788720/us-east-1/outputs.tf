output "cross_repo_ci_webhook_function_url" {
  value       = aws_lambda_function_url.cross_repo_ci_webhook.function_url
  description = "GitHub App webhook URL; configure the GitHub App webhook as <url>/github/webhook"
}

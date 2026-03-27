output "cross_repo_ci_webhook_function_url" {
  value       = aws_lambda_function_url.cross_repo_ci_webhook.function_url
  description = "GitHub App webhook URL; configure the GitHub App webhook as <url>/github/webhook"
}

output "vpc_id" {
  value       = module.crcr_vpc.vpc_id
  description = "VPC ID"
}

output "redis_endpoint" {
  value       = aws_elasticache_replication_group.redis.primary_endpoint_address
  description = "Redis primary endpoint"
}

output "nat_gateway_public_ip" {
  value       = module.crcr_vpc.nat_gateway_public_ip
  description = "NAT gateway public IP"
}

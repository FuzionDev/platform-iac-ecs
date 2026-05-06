output "vpc_id" {
  description = "VPC ID."
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs."
  value       = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs."
  value       = module.network.private_subnet_ids
}

output "cluster_name" {
  description = "ECS cluster name."
  value       = module.cluster.cluster_name
}

output "alb_dns_name" {
  description = "Application Load Balancer DNS name."
  value       = module.alb.dns_name
}

output "alb_zone_id" {
  description = "Application Load Balancer hosted zone ID."
  value       = module.alb.zone_id
}

output "route53_record" {
  description = "Route53 record name when enabled."
  value       = module.dns.record_fqdn
}

output "ecr_repository_urls" {
  description = "ECR repository URLs keyed by service name."
  value       = module.ecr.repository_urls
}

output "service_names" {
  description = "ECS service names keyed by logical service name."
  value       = module.services.service_names
}

output "managed_service_secret_arns" {
  description = "Managed Secrets Manager ARNs keyed as service/secret."
  value       = module.managed_secrets.secret_arns
  sensitive   = true
}

output "database_endpoint" {
  description = "RDS endpoint when the optional database is enabled."
  value       = module.database.endpoint
}

output "database_credentials_secret_arn" {
  description = "Secrets Manager ARN containing generated database credentials."
  value       = module.database.credentials_secret_arn
  sensitive   = true
}

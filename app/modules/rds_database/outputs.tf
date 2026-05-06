output "endpoint" {
  description = "RDS endpoint when enabled."
  value       = try(aws_db_instance.this[0].endpoint, null)
}

output "credentials_secret_arn" {
  description = "Secrets Manager ARN containing generated database credentials."
  value       = try(aws_secretsmanager_secret.database[0].arn, null)
  sensitive   = true
}

output "security_group_id" {
  description = "Database security group ID when enabled."
  value       = try(aws_security_group.database[0].id, null)
}

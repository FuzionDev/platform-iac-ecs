output "secret_arns" {
  description = "Managed Secrets Manager ARNs keyed as service/secret."
  value       = { for key, secret in aws_secretsmanager_secret.service : key => secret.arn }
}

output "container_secrets" {
  description = "Container secret definitions for managed service secrets."
  value = {
    for service_name, service in var.services :
    service_name => [
      for secret_name in service.managed_secret_names : {
        name      = secret_name
        valueFrom = aws_secretsmanager_secret.service["${service_name}/${secret_name}"].arn
      }
    ]
  }
}

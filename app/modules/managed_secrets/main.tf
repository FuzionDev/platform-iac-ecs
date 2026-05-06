locals {
  service_managed_secrets = {
    for item in flatten([
      for service_name, service in var.services : [
        for secret_name in service.managed_secret_names : {
          key          = "${service_name}/${secret_name}"
          service_name = service_name
          secret_name  = secret_name
        }
      ]
    ]) : item.key => item
  }
}

resource "aws_secretsmanager_secret" "service" {
  for_each = local.service_managed_secrets

  name        = "${var.name_prefix}/${each.value.service_name}/${each.value.secret_name}"
  description = "Managed secret ${each.value.secret_name} for ${each.value.service_name}"

  tags = merge(var.tags, {
    Name    = "${var.name_prefix}-${each.value.service_name}-${each.value.secret_name}"
    Service = each.value.service_name
  })
}

locals {
  ecr_services = {
    for name, service in var.services :
    name => service
    if service.create_ecr_repository
  }

  repository_names = {
    for name, service in local.ecr_services :
    name => coalesce(service.repository_name, "${var.name_prefix}-${name}")
  }
}

resource "aws_ecr_repository" "service" {
  for_each = local.ecr_services

  name                 = local.repository_names[each.key]
  image_tag_mutability = "MUTABLE"
  force_delete         = var.ecr_force_delete

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = merge(var.tags, {
    Name    = local.repository_names[each.key]
    Service = each.key
  })
}

locals {
  name_prefix = "${var.name}-${var.environment}"
  common_tags = merge(var.tags, {
    Environment = var.environment
    ManagedBy   = "terraspace"
    Project     = var.name
  })

  external_container_secrets = {
    for service_name, service in var.services :
    service_name => [
      for env_name in sort(keys(service.secrets)) : {
        name      = env_name
        valueFrom = service.secrets[env_name]
      }
    ]
  }

  container_secrets = {
    for service_name, service in var.services :
    service_name => concat(
      local.external_container_secrets[service_name],
      module.managed_secrets.container_secrets[service_name]
    )
  }

  external_secret_arns = flatten([
    for service in values(var.services) : values(service.secrets)
  ])

  all_secret_arns = concat(local.external_secret_arns, values(module.managed_secrets.secret_arns))

  service_image_uris = {
    for service_name, service in var.services :
    service_name => service.image_uri != null ? service.image_uri : "${module.ecr.repository_urls[service_name]}:${service.image_tag}"
  }

  default_target_group_arn = var.default_service_name == null ? null : module.target_groups.target_group_arns[var.default_service_name]
}

module "network" {
  source = "../../modules/network"

  name_prefix          = local.name_prefix
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  enable_nat_gateway   = var.enable_nat_gateway
  single_nat_gateway   = var.single_nat_gateway
  tags                 = local.common_tags
}

module "managed_secrets" {
  source = "../../modules/managed_secrets"

  name_prefix = local.name_prefix
  services    = var.services
  tags        = local.common_tags
}

module "ecr" {
  source = "../../modules/ecr_repositories"

  name_prefix      = local.name_prefix
  services         = var.services
  ecr_force_delete = var.ecr_force_delete
  tags             = local.common_tags
}

module "cluster" {
  source = "../../modules/ecs_cluster"

  name_prefix               = local.name_prefix
  enable_container_insights = var.enable_container_insights
  tags                      = local.common_tags
}

module "logs" {
  source = "../../modules/log_groups"

  name_prefix        = local.name_prefix
  services           = var.services
  log_retention_days = var.log_retention_days
  tags               = local.common_tags
}

module "iam" {
  source = "../../modules/ecs_iam"

  name_prefix = local.name_prefix
  services    = var.services
  secret_arns = local.all_secret_arns
  tags        = local.common_tags
}

module "target_groups" {
  source = "../../modules/target_groups"

  name_prefix = local.name_prefix
  services    = var.services
  vpc_id      = module.network.vpc_id
  tags        = local.common_tags
}

module "alb" {
  source = "../../modules/alb"

  name_prefix               = local.name_prefix
  vpc_id                    = module.network.vpc_id
  public_subnet_ids         = module.network.public_subnet_ids
  certificate_arn           = var.certificate_arn
  http_redirect_to_https    = var.http_redirect_to_https
  default_target_group_arn  = local.default_target_group_arn
  default_fixed_status_code = "404"
  default_fixed_message     = "No default service configured"
  tags                      = local.common_tags
}

module "services" {
  source = "../../modules/ecs_services"

  name_prefix                = local.name_prefix
  aws_region                 = var.aws_region
  services                   = var.services
  service_image_uris         = local.service_image_uris
  container_secrets          = local.container_secrets
  log_group_names            = module.logs.log_group_names
  cluster_id                 = module.cluster.cluster_id
  execution_role_arn         = module.iam.execution_role_arn
  task_role_arns             = module.iam.task_role_arns
  target_group_arns          = module.target_groups.target_group_arns
  http_listener_arn          = module.alb.http_listener_arn
  https_listener_arn         = module.alb.https_listener_arn
  create_http_listener_rules = !(var.certificate_arn != null && var.http_redirect_to_https)
  vpc_id                     = module.network.vpc_id
  alb_security_group_id      = module.alb.security_group_id
  public_subnet_ids          = module.network.public_subnet_ids
  private_subnet_ids         = module.network.private_subnet_ids
  tags                       = local.common_tags
}

module "database" {
  source = "../../modules/rds_database"

  name_prefix               = local.name_prefix
  database                  = var.database
  private_subnet_ids        = module.network.private_subnet_ids
  service_security_group_id = module.services.service_security_group_id
  vpc_id                    = module.network.vpc_id
  tags                      = local.common_tags
}

module "dns" {
  source = "../../modules/route53_alias"

  route53       = var.route53
  alias_name    = module.alb.dns_name
  alias_zone_id = module.alb.zone_id
}

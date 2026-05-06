variable "aws_region" {
  description = "AWS region for this deployment."
  type        = string
}

variable "name" {
  description = "Application or platform name."
  type        = string
}

variable "environment" {
  description = "Environment name such as dev, staging, or prod."
  type        = string
}

variable "tags" {
  description = "Tags applied to supported resources."
  type        = map(string)
  default     = {}
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "availability_zones" {
  description = "Availability zones to use. Leave empty to select from the region."
  type        = list(string)
  default     = []
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets."
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets."
  type        = list(string)
}

variable "enable_nat_gateway" {
  description = "Whether private subnets should route outbound traffic through NAT."
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "Whether to use a single shared NAT gateway."
  type        = bool
  default     = true
}

variable "services" {
  description = "Container services to deploy behind the shared ALB."
  type = map(object({
    container_port                     = number
    image_uri                          = optional(string)
    image_tag                          = optional(string, "latest")
    create_ecr_repository              = optional(bool, true)
    repository_name                    = optional(string)
    cpu                                = optional(number, 256)
    memory                             = optional(number, 512)
    desired_count                      = optional(number, 1)
    assign_public_ip                   = optional(bool, false)
    health_check_path                  = optional(string, "/")
    path_patterns                      = optional(list(string), [])
    host_headers                       = optional(list(string), [])
    listener_priority                  = optional(number)
    environment                        = optional(map(string), {})
    secrets                            = optional(map(string), {})
    managed_secret_names               = optional(list(string), [])
    command                            = optional(list(string))
    entry_point                        = optional(list(string))
    essential                          = optional(bool, true)
    enable_execute_command             = optional(bool, true)
    deployment_minimum_healthy_percent = optional(number, 50)
    deployment_maximum_percent         = optional(number, 200)
    task_policy_json                   = optional(string)
  }))
}

variable "default_service_name" {
  description = "Optional service name used as the ALB default action."
  type        = string
  default     = null
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS. Leave null to create only HTTP."
  type        = string
  default     = null
}

variable "http_redirect_to_https" {
  description = "Whether HTTP should redirect to HTTPS when a certificate is configured."
  type        = bool
  default     = true
}

variable "route53" {
  description = "Optional Route53 alias record for the ALB."
  type = object({
    enabled                = bool
    hosted_zone_id         = optional(string)
    record_name            = optional(string)
    evaluate_target_health = optional(bool, true)
  })
  default = {
    enabled = false
  }
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days."
  type        = number
  default     = 30
}

variable "enable_container_insights" {
  description = "Whether to enable ECS container insights."
  type        = bool
  default     = true
}

variable "ecr_force_delete" {
  description = "Whether ECR repositories can be deleted even when they contain images."
  type        = bool
  default     = false
}

variable "database" {
  description = "Optional RDS database shared by services."
  type = object({
    enabled                 = bool
    engine                  = optional(string, "postgres")
    engine_version          = optional(string)
    db_name                 = optional(string, "app")
    username                = optional(string, "app")
    instance_class          = optional(string, "db.t4g.micro")
    allocated_storage       = optional(number, 20)
    max_allocated_storage   = optional(number, 100)
    port                    = optional(number, 5432)
    multi_az                = optional(bool, false)
    publicly_accessible     = optional(bool, false)
    deletion_protection     = optional(bool, false)
    skip_final_snapshot     = optional(bool, true)
    backup_retention_period = optional(number, 7)
  })
  default = {
    enabled = false
  }
}

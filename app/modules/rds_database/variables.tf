variable "name_prefix" {
  description = "Prefix used for database resource names."
  type        = string
}

variable "database" {
  description = "Database configuration."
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
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for the DB subnet group."
  type        = list(string)
}

variable "service_security_group_id" {
  description = "Security group allowed to reach the database."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID."
  type        = string
}

variable "tags" {
  description = "Tags applied to supported resources."
  type        = map(string)
  default     = {}
}

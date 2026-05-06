variable "name_prefix" {
  description = "Prefix used for Secrets Manager secret names."
  type        = string
}

variable "services" {
  description = "Service map from the ECS stack."
  type        = any
}

variable "tags" {
  description = "Tags applied to supported resources."
  type        = map(string)
  default     = {}
}

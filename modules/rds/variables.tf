variable "env" {
  type = string
}
variable "vpc_id" {
  type = string
}
variable "subnet_ids" {
  type = list(string)
}
variable "enabled" {
  description = "Whether to create the RDS database or cross-region read replica."
  type        = bool
  default     = false
}
variable "identifier" {
  type = string
}
variable "instance_class" {
  type = string
}
variable "engine_version" {
  type     = string
  default  = null
  nullable = true
}
variable "database_name" {
  type    = string
  default = "application"
}
variable "master_username" {
  type    = string
  default = "dbadmin"
}
variable "allocated_storage" {
  type    = number
  default = 100
}
variable "max_allocated_storage" {
  type    = number
  default = 500
}
variable "backup_retention_period" {
  type    = number
  default = 7
}
variable "multi_az" {
  type    = bool
  default = true
}
variable "deletion_protection" {
  type    = bool
  default = true
}
variable "performance_insights_enabled" {
  type    = bool
  default = true
}
variable "replication_source_db_arn" {
  description = "Source DB identifier or ARN for a cross-region read replica. Null creates a primary DB."
  type        = string
  default     = null
  nullable    = true
}
variable "kms_key_id" {
  description = "Optional KMS key ARN/ID in this region. Required for some encrypted cross-region replica configurations."
  type        = string
  default     = null
  nullable    = true
}
variable "allowed_security_group_ids" {
  description = "Security groups allowed to connect to PostgreSQL. No ingress is opened when empty."
  type        = list(string)
  default     = []
}
variable "tags" {
  type    = map(string)
  default = {}
}

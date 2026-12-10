variable "aws_account_id" {
  description = "12-digit AWS account ID expected for this environment. Also used as an account guard."
  type        = string
  validation {
    condition     = can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "aws_account_id must contain exactly 12 digits."
  }
}

variable "aws_region" {
  description = "AWS region in which this environment is deployed."
  type        = string
}

variable "vpc_cidr" {
  type = string
}
variable "availability_zone_count" {
  type    = number
  default = 2
}
variable "enable_nat_gateway" {
  type    = bool
  default = true
}
variable "nat_gateway_per_az" {
  type    = bool
  default = false
}
variable "enable_vpc_flow_logs" {
  type    = bool
  default = true
}
variable "cluster_version" {
  type    = string
  default = "1.37"
}
variable "node_instance_types" {
  type    = list(string)
  default = ["t3.medium"]
}
variable "node_min_size" {
  type    = number
  default = 1
}
variable "node_desired_size" {
  type    = number
  default = 1
}
variable "node_max_size" {
  type    = number
  default = 2
}
variable "node_disk_size" {
  type    = number
  default = 50
}
variable "cluster_endpoint_public_access" {
  type    = bool
  default = false
}
variable "cluster_endpoint_public_access_cidrs" {
  type    = list(string)
  default = []
  validation {
    condition     = !var.cluster_endpoint_public_access || length(var.cluster_endpoint_public_access_cidrs) > 0
    error_message = "When public EKS endpoint access is enabled, provide one or more trusted CIDR blocks."
  }
}
variable "enable_eks" {
  type    = bool
  default = true
}
variable "enable_rds" {
  type    = bool
  default = false
}
variable "rds_identifier" {
  type = string
}
variable "rds_instance_class" {
  type    = string
  default = "db.t4g.medium"
}
variable "rds_engine_version" {
  type     = string
  default  = null
  nullable = true
}
variable "rds_database_name" {
  type    = string
  default = "application"
}
variable "rds_master_username" {
  type    = string
  default = "dbadmin"
}
variable "rds_allocated_storage" {
  type    = number
  default = 100
}
variable "rds_max_allocated_storage" {
  type    = number
  default = 500
}
variable "rds_backup_retention_period" {
  type    = number
  default = 7
}
variable "rds_multi_az" {
  type    = bool
  default = true
}
variable "rds_deletion_protection" {
  type    = bool
  default = true
}
variable "rds_performance_insights_enabled" {
  type    = bool
  default = true
}
variable "rds_replication_source_db_arn" {
  type     = string
  default  = null
  nullable = true
}
variable "rds_kms_key_id" {
  type     = string
  default  = null
  nullable = true
}
variable "rds_allowed_security_group_ids" {
  type    = list(string)
  default = []
}
variable "enable_security" {
  type    = bool
  default = true
}
variable "enable_guardduty" {
  type    = bool
  default = true
}
variable "enable_aws_config" {
  type    = bool
  default = true
}
variable "enable_observability" {
  type    = bool
  default = true
}
variable "enable_container_insights_alarm" {
  type    = bool
  default = false
}
variable "alarm_actions" {
  type    = list(string)
  default = []
}
variable "tags" {
  type    = map(string)
  default = {}
}

variable "zone_id" {
  description = "Route53 hosted zone ID for the application domain."
  type        = string

  validation {
    condition     = length(trimspace(var.zone_id)) > 0
    error_message = "zone_id must not be empty."
  }
}

variable "record_name" {
  description = "DNS record name used for primary and secondary failover."
  type        = string
}

variable "primary_record_value" {
  description = "DNS target of the primary production endpoint."
  type        = string
}

variable "secondary_record_value" {
  description = "DNS target of the secondary DR endpoint."
  type        = string
}

variable "primary_health_check_fqdn" {
  description = "Fully qualified domain name monitored by Route53 health checks."
  type        = string
}

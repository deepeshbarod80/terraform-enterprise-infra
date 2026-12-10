variable "env" {
  description = "Short environment identifier used in resource names."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "cluster_name" {
  description = "EKS cluster name used for subnet discovery tags."
  type        = string
}

variable "availability_zone_count" {
  description = "Number of Availability Zones and subnet pairs to create."
  type        = number
  default     = 3

  validation {
    condition     = var.availability_zone_count >= 2 && var.availability_zone_count <= 3
    error_message = "availability_zone_count must be 2 or 3."
  }
}

variable "enable_nat_gateway" {
  description = "Whether private subnets receive outbound IPv4 through NAT."
  type        = bool
  default     = true
}

variable "nat_gateway_per_az" {
  description = "Create one NAT Gateway per AZ. If false, create one shared NAT Gateway."
  type        = bool
  default     = true
}

variable "enable_vpc_flow_logs" {
  description = "Send VPC Flow Logs to CloudWatch Logs."
  type        = bool
  default     = true
}

variable "flow_log_retention_days" {
  description = "CloudWatch retention for VPC Flow Logs."
  type        = number
  default     = 90
}

variable "tags" {
  description = "Tags applied to resources."
  type        = map(string)
  default     = {}
}

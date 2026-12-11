variable "env" {
  type = string
}
variable "tags" {
  type    = map(string)
  default = {}
}

variable "log_retention_days" {
  type    = number
  default = 30
}

variable "enable_container_insights_alarm" {
  type    = bool
  default = true
}

variable "alarm_actions" {
  type    = list(string)
  default = []
}

variable "cluster_name" {
  type = string
}

variable "alarm_threshold" {
  type    = number
  default = 80
}

# --- New: flow log + encryption inputs ---
variable "kms_key_arn" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "enable_vpc_flow_logs" {
  type    = bool
  default = true
}

variable "flow_log_retention_days" {
  type    = number
  default = 30
}

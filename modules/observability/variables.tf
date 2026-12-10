variable "env" {
  type = string
}
variable "cluster_name" {
  type = string
}
variable "enable_container_insights_alarm" {
  type    = bool
  default = false
}
variable "alarm_threshold" {
  type    = number
  default = 80
}
variable "alarm_actions" {
  description = "Optional SNS topic ARNs or other CloudWatch alarm action ARNs."
  type        = list(string)
  default     = []
}
variable "log_retention_days" {
  type    = number
  default = 30
}
variable "tags" {
  type    = map(string)
  default = {}
}

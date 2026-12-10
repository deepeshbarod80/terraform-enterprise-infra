variable "env" {
  type = string
}
variable "account_id" {
  type = string
}
variable "region" {
  type = string
}
variable "enable_guardduty" {
  type    = bool
  default = true
}
variable "enable_aws_config" {
  type    = bool
  default = true
}
variable "tags" {
  type    = map(string)
  default = {}
}

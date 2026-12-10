variable "zone_id" {
  type = string
}
variable "record_name" {
  type = string
}
variable "record_type" {
  type    = string
  default = "CNAME"
  validation {
    condition     = contains(["A", "AAAA", "CNAME"], var.record_type)
    error_message = "record_type must be A, AAAA, or CNAME."
  }
}
variable "ttl" {
  type    = number
  default = 60
}
variable "primary_record_value" {
  type = string
}
variable "secondary_record_value" {
  type = string
}
variable "primary_health_check_fqdn" {
  type = string
}
variable "primary_health_check_path" {
  type    = string
  default = "/health"
}
variable "primary_health_check_port" {
  type    = number
  default = 443
}
variable "primary_health_check_type" {
  type    = string
  default = "HTTPS"
  validation {
    condition     = contains(["HTTP", "HTTPS", "HTTP_STR_MATCH", "HTTPS_STR_MATCH"], var.primary_health_check_type)
    error_message = "Unsupported Route 53 health check type."
  }
}
variable "tags" {
  type    = map(string)
  default = {}
}

variable "env" { type = string }
variable "tags" { type = map(string) }
variable "description" {
  type    = string
  default = "Customer managed KMS key for encryption at rest"
}

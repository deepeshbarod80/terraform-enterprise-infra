variable "aws_region" {
  description = "Region where the Terraform state bucket is created."
  type        = string
  default     = "us-east-1"
}
variable "state_bucket_name" {
  description = "Globally unique S3 bucket name dedicated to Terraform state."
  type        = string
}

variable "tags" {
  type    = map(string)
  default = { ManagedBy = "Terraform", Purpose = "Terraform state" }
}

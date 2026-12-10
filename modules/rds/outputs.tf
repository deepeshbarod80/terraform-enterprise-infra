output "db_instance_arn" {
  description = "ARN of the primary DB or read replica."
  value       = try(aws_db_instance.primary[0].arn, aws_db_instance.replica[0].arn, null)
}

output "db_instance_id" {
  description = "Identifier of the primary DB or read replica."
  value       = try(aws_db_instance.primary[0].id, aws_db_instance.replica[0].id, null)
}

output "security_group_id" {
  description = "RDS security group ID."
  value       = try(aws_security_group.this[0].id, null)
}

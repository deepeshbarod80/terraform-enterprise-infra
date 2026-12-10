output "vpc_id" {
  description = "VPC identifier."
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "Public subnet identifiers."
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Private subnet identifiers."
  value       = aws_subnet.private[*].id
}

output "flow_log_group_name" {
  description = "VPC Flow Logs CloudWatch log group name, when enabled."
  value       = try(aws_cloudwatch_log_group.flow_logs[0].name, null)
}

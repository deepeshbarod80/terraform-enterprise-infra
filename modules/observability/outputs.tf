output "application_log_group_name" {
  value       = aws_cloudwatch_log_group.application.name
  description = "Application log group name."
}

output "node_cpu_alarm_arn" {
  value       = try(aws_cloudwatch_metric_alarm.node_cpu_high[0].arn, null)
  description = "Node CPU alarm ARN, when enabled."
}

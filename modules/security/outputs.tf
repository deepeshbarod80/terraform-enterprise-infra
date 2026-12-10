output "guardduty_detector_id" {
  value       = try(aws_guardduty_detector.this[0].id, null)
  description = "GuardDuty detector identifier, when enabled."
}

output "config_bucket_name" {
  value       = try(aws_s3_bucket.config[0].bucket, null)
  description = "AWS Config delivery bucket, when enabled."
}

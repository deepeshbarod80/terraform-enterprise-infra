output "vpc_id" {
  value       = module.network.vpc_id
  description = "VPC identifier."
}

output "public_subnet_ids" {
  value       = module.network.public_subnet_ids
  description = "Public subnet identifiers."
}

output "private_subnet_ids" {
  value       = module.network.private_subnet_ids
  description = "Private subnet identifiers."
}

output "eks_cluster_name" {
  value       = try(module.eks[0].cluster_name, null)
  description = "EKS cluster name, when EKS is enabled."
}

output "eks_cluster_endpoint" {
  value       = try(module.eks[0].cluster_endpoint, null)
  description = "EKS API endpoint, when EKS is enabled."
}

output "rds_instance_arn" {
  value       = try(module.rds[0].db_instance_arn, null)
  description = "RDS instance or replica ARN, when RDS is enabled."
}

output "rds_instance_id" {
  value       = try(module.rds[0].db_instance_id, null)
  description = "RDS instance or replica identifier, when RDS is enabled."
}

output "rds_security_group_id" {
  value       = try(module.rds[0].security_group_id, null)
  description = "RDS security group ID, when RDS is enabled."
}

output "aws_config_bucket_name" {
  value       = try(module.security[0].config_bucket_name, null)
  description = "AWS Config bucket, when AWS Config is enabled."
}

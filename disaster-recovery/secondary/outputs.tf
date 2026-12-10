output "vpc_id" {
  value = module.platform.vpc_id
}
output "public_subnet_ids" {
  value = module.platform.public_subnet_ids
}
output "private_subnet_ids" {
  value = module.platform.private_subnet_ids
}
output "eks_cluster_name" {
  value = module.platform.eks_cluster_name
}
output "eks_cluster_endpoint" {
  value = module.platform.eks_cluster_endpoint
}
output "rds_instance_arn" {
  value = module.platform.rds_instance_arn
}
output "rds_instance_id" {
  value = module.platform.rds_instance_id
}
output "rds_security_group_id" {
  value = module.platform.rds_security_group_id
}
output "aws_config_bucket_name" {
  value = module.platform.aws_config_bucket_name
}

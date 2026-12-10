module "platform" {
  source = "../../root-modules/platform"

  env                                  = "production-dr"
  vpc_cidr                             = var.vpc_cidr
  availability_zone_count              = var.availability_zone_count
  enable_nat_gateway                   = var.enable_nat_gateway
  nat_gateway_per_az                   = var.nat_gateway_per_az
  enable_vpc_flow_logs                 = var.enable_vpc_flow_logs
  cluster_version                      = var.cluster_version
  node_instance_types                  = var.node_instance_types
  node_min_size                        = var.node_min_size
  node_desired_size                    = var.node_desired_size
  node_max_size                        = var.node_max_size
  node_disk_size                       = var.node_disk_size
  cluster_endpoint_public_access       = var.cluster_endpoint_public_access
  cluster_endpoint_public_access_cidrs = var.cluster_endpoint_public_access_cidrs
  enable_eks                           = var.enable_eks
  enable_rds                           = var.enable_rds
  rds_identifier                       = var.rds_identifier
  rds_instance_class                   = var.rds_instance_class
  rds_engine_version                   = var.rds_engine_version
  rds_database_name                    = var.rds_database_name
  rds_master_username                  = var.rds_master_username
  rds_allocated_storage                = var.rds_allocated_storage
  rds_max_allocated_storage            = var.rds_max_allocated_storage
  rds_backup_retention_period          = var.rds_backup_retention_period
  rds_multi_az                         = var.rds_multi_az
  rds_deletion_protection              = var.rds_deletion_protection
  rds_performance_insights_enabled     = var.rds_performance_insights_enabled
  rds_replication_source_db_arn        = var.rds_replication_source_db_arn
  rds_kms_key_id                       = var.rds_kms_key_id
  rds_allowed_security_group_ids       = var.rds_allowed_security_group_ids
  enable_security                      = var.enable_security
  enable_guardduty                     = var.enable_guardduty
  enable_aws_config                    = var.enable_aws_config
  enable_observability                 = var.enable_observability
  enable_container_insights_alarm      = var.enable_container_insights_alarm
  alarm_actions                        = var.alarm_actions
  tags                                 = var.tags
}

module "route53_failover" {
  source = "../../modules/route53-failover"

  zone_id                   = var.zone_id
  record_name               = var.record_name
  primary_record_value      = var.primary_record_value
  secondary_record_value    = var.secondary_record_value
  primary_health_check_fqdn = var.primary_health_check_fqdn
}
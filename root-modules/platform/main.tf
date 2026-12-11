data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

module "network" {
  source = "../../modules/network"

  env                     = var.env
  vpc_cidr                = var.vpc_cidr
  cluster_name            = "${var.env}-eks"
  availability_zone_count = var.availability_zone_count
  enable_nat_gateway      = var.enable_nat_gateway
  nat_gateway_per_az      = var.nat_gateway_per_az
  tags                    = var.tags
}

module "eks" {
  count  = var.enable_eks ? 1 : 0
  source = "../../modules/eks"

  env                                  = var.env
  cluster_version                      = var.cluster_version
  vpc_id                               = module.network.vpc_id
  subnet_ids                           = module.network.private_subnet_ids
  node_instance_types                  = var.node_instance_types
  node_min_size                        = var.node_min_size
  node_desired_size                    = var.node_desired_size
  node_max_size                        = var.node_max_size
  node_disk_size                       = var.node_disk_size
  cluster_endpoint_public_access       = var.cluster_endpoint_public_access
  cluster_endpoint_public_access_cidrs = var.cluster_endpoint_public_access_cidrs
  tags                                 = var.tags
}

module "rds" {
  count  = var.enable_rds ? 1 : 0
  source = "../../modules/rds"

  env                          = var.env
  vpc_id                       = module.network.vpc_id
  subnet_ids                   = module.network.private_subnet_ids
  enabled                      = true
  identifier                   = var.rds_identifier
  instance_class               = var.rds_instance_class
  engine_version               = var.rds_engine_version
  database_name                = var.rds_database_name
  master_username              = var.rds_master_username
  allocated_storage            = var.rds_allocated_storage
  max_allocated_storage        = var.rds_max_allocated_storage
  backup_retention_period      = var.rds_backup_retention_period
  multi_az                     = var.rds_replication_source_db_arn == null ? var.rds_multi_az : false
  deletion_protection          = var.rds_deletion_protection
  performance_insights_enabled = var.rds_performance_insights_enabled
  replication_source_db_arn    = var.rds_replication_source_db_arn
  kms_key_id                   = var.rds_kms_key_id != null ? var.rds_kms_key_id : module.kms.key_arn
  allowed_security_group_ids   = var.enable_eks ? [module.eks[0].node_security_group_id] : var.rds_allowed_security_group_ids
  tags                         = var.tags
}

module "security" {
  count  = var.enable_security ? 1 : 0
  source = "../../modules/security"

  env               = var.env
  account_id        = data.aws_caller_identity.current.account_id
  region            = data.aws_region.current.region
  enable_guardduty  = var.enable_guardduty
  enable_aws_config = var.enable_aws_config
  tags              = var.tags
}

module "observability" {
  count  = var.enable_observability ? 1 : 0
  source = "../../modules/observability"

  env                             = var.env
  cluster_name                    = "${var.env}-eks"
  enable_container_insights_alarm = var.enable_container_insights_alarm
  alarm_actions                   = var.alarm_actions
  tags                            = var.tags

  # --- New inputs for flow logs ---
  kms_key_arn             = module.kms.key_arn
  vpc_id                  = module.network.vpc_id
  enable_vpc_flow_logs    = var.enable_vpc_flow_logs
  flow_log_retention_days = var.flow_log_retention_days
}

module "kms" {
  source = "../../modules/kms"
  env    = var.env
  tags   = var.tags
}
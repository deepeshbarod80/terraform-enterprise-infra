resource "aws_db_subnet_group" "this" {
  count = var.enabled ? 1 : 0

  name       = "${var.env}-db-subnets"
  subnet_ids = var.subnet_ids
  tags       = merge(var.tags, { Name = "${var.env}-db-subnets" })
}

resource "aws_security_group" "this" {
  count = var.enabled ? 1 : 0

  name        = "${var.env}-rds"
  description = "PostgreSQL access from explicitly approved security groups."
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = toset(var.allowed_security_group_ids)
    content {
      description     = "PostgreSQL from approved client security group"
      from_port       = 5432
      to_port         = 5432
      protocol        = "tcp"
      security_groups = [ingress.value]
    }
  }

  # egress {
  #   from_port   = 0
  #   to_port     = 0
  #   protocol    = "-1"
  #   cidr_blocks = ["0.0.0.0/0"]
  # }

  tags = merge(var.tags, { Name = "${var.env}-rds" })
}

resource "aws_db_instance" "primary" {
  count = var.enabled && var.replication_source_db_arn == null ? 1 : 0

  identifier                  = var.identifier
  engine                      = "postgres"
  engine_version              = var.engine_version
  instance_class              = var.instance_class
  db_name                     = var.database_name
  username                    = var.master_username
  manage_master_user_password = true

  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = "gp3"
  storage_encrypted     = true
  kms_key_id            = var.kms_key_id

  db_subnet_group_name   = aws_db_subnet_group.this[0].name
  vpc_security_group_ids = [aws_security_group.this[0].id]
  port                   = 5432
  publicly_accessible    = false
  multi_az               = var.multi_az

  backup_retention_period     = var.backup_retention_period
  copy_tags_to_snapshot       = true
  deletion_protection         = var.deletion_protection
  skip_final_snapshot         = false
  final_snapshot_identifier   = "${var.identifier}-final-${random_id.final_snapshot.hex}"
  auto_minor_version_upgrade  = true
  allow_major_version_upgrade = false
  apply_immediately           = false

  performance_insights_enabled    = var.performance_insights_enabled
  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]

  # Enhanced monitoring
  monitoring_interval = 60
  monitoring_role_arn = aws_iam_role.rds_monitoring.arn

  # Enabled IAM authentication for RDS PostgreSQL
  iam_database_authentication_enabled = true

  tags = var.tags
}

resource "aws_db_instance" "replica" {
  #checkov:skip=CKV_AWS_157:Read replicas are single-AZ by AWS design; the DR promotion path is documented in the runbook (promote to Multi-AZ primary during failover)
  count = var.replication_source_db_arn != null ? 1 : 0

  identifier             = var.identifier
  replicate_source_db    = var.replication_source_db_arn
  instance_class         = var.instance_class
  db_subnet_group_name   = aws_db_subnet_group.this[0].name
  vpc_security_group_ids = [aws_security_group.this[0].id]
  publicly_accessible    = false
  storage_encrypted      = true
  kms_key_id             = var.kms_key_id

  auto_minor_version_upgrade      = true
  deletion_protection             = var.deletion_protection
  skip_final_snapshot             = true
  copy_tags_to_snapshot           = true
  performance_insights_enabled    = var.performance_insights_enabled
  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]
  monitoring_interval             = 60
  monitoring_role_arn             = aws_iam_role.rds_monitoring.arn
  backup_retention_period         = var.backup_retention_period

  tags = var.tags
}

resource "random_id" "final_snapshot" {
  byte_length = 4
}

resource "aws_iam_role" "rds_monitoring" {
  name = "${var.env}-rds-monitoring-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "monitoring.rds.amazonaws.com" }
    }]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "rds_monitoring" {
  role       = aws_iam_role.rds_monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

resource "aws_db_parameter_group" "primary" {
  name   = "${var.env}-postgres-primary-pg"
  family = "postgres16"

  parameter {
    name  = "log_statement"
    value = "all"
  }

  parameter {
    name  = "log_min_duration_statement"
    value = "0"
  }

  tags = var.tags
}

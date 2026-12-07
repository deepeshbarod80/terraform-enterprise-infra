#!/bin/bash

# Create Directory Structure
mkdir -p modules/network
mkdir -p modules/eks
mkdir -p modules/rds
mkdir -p modules/security
mkdir -p root-modules/warm-standby-dr/envs

# ---------------------------------------------------------
# 1. MODULE: NETWORK
# ---------------------------------------------------------
cat << 'EOF' > modules/network/variables.tf
variable "env" { type = string }
variable "vpc_cidr" { type = string }
variable "tags" { type = map(string) }
EOF

cat << 'EOF' > modules/network/main.tf
resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = merge(var.tags, { Name = "${var.env}-vpc" })
}

resource "aws_subnet" "public" {
  count             = 2
  vpc_id            = aws_vpc.this.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index)
  map_public_ip_on_launch = true
  tags = merge(var.tags, { Name = "${var.env}-public-${count.index}" })
}

resource "aws_subnet" "private" {
  count             = 2
  vpc_id            = aws_vpc.this.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index + 10)
  tags = merge(var.tags, { Name = "${var.env}-private-${count.index}" })
}

# NAT Gateways for EKS Private Subnets
resource "aws_eip" "nat" { count = 2, domain = "vpc" }
resource "aws_nat_gateway" "this" {
  count         = 2
  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[count.index].id
}

# VPC Flow Logs (Matches your resume)
resource "aws_flow_log" "this" {
  vpc_id          = aws_vpc.this.id
  traffic_type    = "ALL"
  log_destination = aws_cloudwatch_log_group.flow_log.arn
}
resource "aws_cloudwatch_log_group" "flow_log" {
  name = "${var.env}-vpc-flow-logs"
}
EOF

cat << 'EOF' > modules/network/outputs.tf
output "vpc_id" { value = aws_vpc.this.id }
output "private_subnet_ids" { value = aws_subnet.private[*].id }
EOF

# ---------------------------------------------------------
# 2. MODULE: EKS
# ---------------------------------------------------------
cat << 'EOF' > modules/eks/variables.tf
variable "env" { type = string }
variable "vpc_id" { type = string }
variable "subnet_ids" { type = list(string) }
variable "node_instance_type" { type = string }
variable "node_min_size" { type = number }
variable "node_max_size" { type = number }
variable "tags" { type = map(string) }
EOF

cat << 'EOF' > modules/eks/main.tf
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = "${var.env}-eks"
  cluster_version = "1.30"
  vpc_id          = var.vpc_id
  subnet_ids      = var.subnet_ids

  eks_managed_node_groups = {
    default = {
      instance_types = [var.node_instance_type]
      min_size       = var.node_min_size
      max_size       = var.node_max_size
      desired_size   = var.node_min_size
    }
  }

  tags = var.tags
}
EOF

cat << 'EOF' > modules/eks/outputs.tf
output "cluster_name" { value = module.eks.cluster_name }
EOF

# ---------------------------------------------------------
# 3. MODULE: RDS
# ---------------------------------------------------------
cat << 'EOF' > modules/rds/variables.tf
variable "env" { type = string }
variable "instance_class" { type = string }
variable "tags" { type = map(string) }
EOF

cat << 'EOF' > modules/rds/main.tf
# Note: Placeholder for DB Subnet Group and actual RDS creation
resource "aws_db_subnet_group" "this" {
  name       = "${var.env}-db-subnet-group"
  tags       = var.tags
}
EOF

# ---------------------------------------------------------
# 4. MODULE: SECURITY (GuardDuty/SecurityHub)
# ---------------------------------------------------------
cat << 'EOF' > modules/security/variables.tf
variable "env" { type = string }
variable "tags" { type = map(string) }
EOF

cat << 'EOF' > modules/security/main.tf
resource "aws_guardduty_detector" "this" {
  enable = true
  tags   = var.tags
}
EOF

# ---------------------------------------------------------
# 5. ROOT MODULE (warm-standby-dr)
# ---------------------------------------------------------
cat << 'EOF' > root-modules/warm-standby-dr/backend.tf
terraform {
  backend "s3" {
    bucket         = "your-company-terraform-state-bucket"
    key            = "warm-standby/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-state-locking"
    encrypt        = true
  }
}
EOF

cat << 'EOF' > root-modules/warm-standby-dr/providers.tf
provider "aws" {
  region = local.current_env.aws_region

  assume_role {
    role_arn = "arn:aws:iam::${local.current_env.aws_account_id}:role/TerraformExecutionRole"
  }

  default_tags {
    tags = local.current_env.tags
  }
}
EOF

cat << 'EOF' > root-modules/warm-standby-dr/locals.tf
locals {
  env = terraform.workspace

  env_config = {
    develop = {
      aws_account_id = "111111111111"
      aws_region     = "us-east-1"
      vpc_cidr       = "10.10.0.0/16"
      eks_node_size  = "t3.medium"
      eks_node_min   = 1
      eks_node_max   = 2
      db_instance    = "db.t3.medium"
      tags = { Environment = "develop", CostCenter = "R&D", Owner = "Dev-Team" }
    },
    preview = {
      aws_account_id = "222222222222"
      aws_region     = "us-east-1"
      vpc_cidr       = "10.20.0.0/16"
      eks_node_size  = "t3.large"
      eks_node_min   = 1
      eks_node_max   = 3
      db_instance    = "db.r5.large"
      tags = { Environment = "preview", CostCenter = "QA", Owner = "QA-Team" }
    },
    uat = {
      aws_account_id = "333333333333"
      aws_region     = "us-west-2"
      vpc_cidr       = "10.30.0.0/16"
      eks_node_size  = "m6i.large"
      eks_node_min   = 2
      eks_node_max   = 5
      db_instance    = "db.r5.xlarge"
      tags = { Environment = "uat", CostCenter = "UAT", Owner = "QA-Lead" }
    },
    production = {
      aws_account_id = "444444444444"
      aws_region     = "us-west-2"
      vpc_cidr       = "10.40.0.0/16"
      eks_node_size  = "m6i.xlarge"
      eks_node_min   = 3
      eks_node_max   = 15
      db_instance    = "db.r6g.2xlarge"
      tags = { Environment = "production", CostCenter = "Operations", Owner = "SRE-Team" }
    }
  }

  # Safely fallback to develop if workspace is 'default'
  current_env = lookup(local.env_config, local.env, local.env_config["develop"])
}
EOF

cat << 'EOF' > root-modules/warm-standby-dr/main.tf
module "network" {
  source   = "../../modules/network"
  env      = local.env
  vpc_cidr = local.current_env.vpc_cidr
  tags     = local.current_env.tags
}

module "eks" {
  source             = "../../modules/eks"
  env                = local.env
  vpc_id             = module.network.vpc_id
  subnet_ids         = module.network.private_subnet_ids
  node_instance_type = local.current_env.eks_node_size
  node_min_size      = local.current_env.eks_node_min
  node_max_size      = local.current_env.eks_node_max
  tags               = local.current_env.tags
}

module "rds" {
  source         = "../../modules/rds"
  env            = local.env
  instance_class = local.current_env.db_instance
  tags           = local.current_env.tags
}

module "security" {
  source = "../../modules/security"
  env    = local.env
  tags   = local.current_env.tags
}
EOF

# ---------------------------------------------------------
# 6. ENV VARIABLES (.tfvars)
# ---------------------------------------------------------
for env in develop preview uat production; do
cat << EOF > root-modules/warm-standby-dr/envs/${env}.tfvars
# This file is mostly empty because the actual values 
# are driven by locals.tf based on the workspace name.
# You can add environment specific overrides here if needed.
EOF
done

# ---------------------------------------------------------
# 7. README
# ---------------------------------------------------------
cat << 'EOF' > README.md
# Terraform Enterprise Multi-Env Warm Standby DR Platform

This repository uses **Terraform Workspaces** (`develop`, `preview`, `uat`, `production`) 
to dynamically configure Multi-Account AWS environments, resource sizes, and tags.

## Deployment Instructions

1. Initialize Terraform:
   ```bash
   cd root-modules/warm-standby-dr
   terraform init
locals {
  # Map workspaces to environments
  env = terraform.workspace

  # Environment-specific configurations
  env_config = {
    develop = {
      aws_account_id = "111111111111"
      aws_region     = "us-east-1"
      vpc_cidr       = "10.10.0.0/16"
      eks_node_size  = "t3.medium"
      eks_node_min   = 1
      eks_node_max   = 2
      db_instance    = "db.t3.medium"
      tags = {
        Environment = "develop"
        CostCenter  = "R&D"
        Owner       = "Dev-Team"
      }
    },
    preview = {
      aws_account_id = "222222222222"
      aws_region     = "us-east-1"
      vpc_cidr       = "10.20.0.0/16"
      eks_node_size  = "t3.large"
      eks_node_min   = 1
      eks_node_max   = 3
      db_instance    = "db.r5.large"
      tags = {
        Environment = "preview"
        CostCenter  = "QA"
        Owner       = "QA-Team"
      }
    },
    uat = {
      aws_account_id = "333333333333"
      aws_region     = "us-west-2"
      vpc_cidr       = "10.30.0.0/16"
      eks_node_size  = "m6i.large"
      eks_node_min   = 2
      eks_node_max   = 5
      db_instance    = "db.r5.xlarge"
      tags = {
        Environment = "uat"
        CostCenter  = "UAT"
        Owner       = "QA-Lead"
      }
    },
    production = {
      aws_account_id = "444444444444"
      aws_region     = "us-west-2"
      vpc_cidr       = "10.40.0.0/16"
      eks_node_size  = "m6i.xlarge"
      eks_node_min   = 3
      eks_node_max   = 15
      db_instance    = "db.r6g.2xlarge"
      tags = {
        Environment = "production"
        CostCenter  = "Operations"
        Owner       = "SRE-Team"
      }
    }
  }

  # Select the config for the current workspace
  current_env = local.env_config[local.env]
}

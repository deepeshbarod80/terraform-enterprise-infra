provider "aws" {
  region = local.current_env.aws_region

  # Dynamically assume the role in the target account based on workspace
  assume_role {
    role_arn = "arn:aws:iam::${local.current_env.aws_account_id}:role/TerraformExecutionRole"
  }

  default_tags {
    tags = local.current_env.tags
  }
}

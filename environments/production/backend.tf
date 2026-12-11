terraform {
  backend "s3" {
    bucket         = "<your-actual-state-bucket-name>" # e.g., "mycompany-tfstate-prod"
    key            = "prod/terraform.tfstate"
    region         = "us-east-1" # same as the bootstrap region
    dynamodb_table = "terraform-locks"
    encrypt        = true
    kms_key_id     = "alias/terraform-state-key"
  }
}
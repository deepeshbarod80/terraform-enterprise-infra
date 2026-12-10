# Terraform state management

## Bootstrap the state bucket

1. Configure credentials for the AWS account that owns the state bucket.
2. Copy `bootstrap/state-backend/terraform.tfvars.example` to `terraform.tfvars` and set a globally unique bucket name.
3. Run `terraform init`, `terraform plan` and `terraform apply` from `bootstrap/state-backend/`.
4. Preserve the bootstrap local state securely. Do not commit state files.
5. Copy each environment's `backend.hcl.example` to `backend.hcl`, set the state bucket, then run `terraform init -migrate-state` from that environment root if it already has local state. For a new root use `terraform init -backend-config=backend.hcl`.

## State isolation

Use a unique key for every root (examples are included):

- `terraform/develop/terraform.tfstate`
- `terraform/preview/terraform.tfstate`
- `terraform/uat/terraform.tfstate`
- `terraform/production/terraform.tfstate`
- `terraform/production-dr/terraform.tfstate`

Do not share state keys between roots. Restrict S3 and state-lock object permissions to the relevant deployment roles. Enable CloudTrail data events for the state bucket in security-sensitive accounts and periodically test state recovery from S3 object versions.

## State locking

Terraform 1.10+ supports S3 lock files through `use_lockfile = true`. This repository uses that mechanism rather than the legacy DynamoDB locking table. Ensure every operator and automation runner uses the same backend configuration.

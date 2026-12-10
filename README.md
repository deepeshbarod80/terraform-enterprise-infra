# Terraform Enterprise Infrastructure

Reusable Terraform modules for multi-account, multi-region AWS infrastructure, with independent environment roots and a production warm-standby DR foundation.

## 🏗️ Architecture Diagram

<p align="center">
  <img src="docs/architecture-diagram.svg" alt="AWS multi-region Terraform infrastructure architecture" width="100%" />
</p>

> **Implementation note:** This diagram reflects the current Terraform examples. RDS and the cross-region replica are optional and disabled by default; enable RDS and configure the replica source ARN to deploy them. Route 53 consumes the configured ALB endpoint values, while the ALBs themselves are external to the resources managed by this repository. The state bucket uses SSE-S3 (AES-256), and Checkov is currently configured with `soft_fail: true`.

## What changed from the initial repository

- Replaced Terraform workspace-based environment selection with independent roots and isolated remote-state keys.
- Added a shared platform composition module used by each environment.
- Fixed the invalid RDS and security module argument contracts.
- Added provider/Terraform version constraints and moved EKS to the current EKS module major.
- Updated the sample Kubernetes version to 1.37; verify AWS regional availability before deployment.
- Expanded networking with EKS subnet discovery tags, configurable NAT topology and VPC Flow Logs.
- Added optional PostgreSQL primary/read-replica resources with managed master credentials, encryption, backups, private networking and deletion protection.
- Hardened AWS Config bucket settings and added GuardDuty/AWS Config controls.
- Wired observability into the shared platform composition and corrected the CPU alarm dimension.
- Added a Route 53 failover module, DR root, runbook, state bootstrap and GitHub Actions workflows.
- Removed the incomplete file-generation shell script from the repository. It was not safe to run because it overwrote repository files and was truncated.

## Directory structure

```text
terraform-enterprise-infra/
├── .github/workflows/
│   ├── terraform-validate.yml
│   ├── terraform-plan.yml
│   └── terraform-apply.yml
├── bootstrap/state-backend/
├── modules/
│   ├── network/
│   ├── eks/
│   ├── rds/
│   ├── security/
│   ├── observability/
│   └── route53-failover/
├── root-modules/platform/
├── environments/
│   ├── develop/
│   ├── preview/
│   ├── uat/
│   └── production/
├── disaster-recovery/
│   ├── secondary/
│   └── runbook.md
└── docs/
```

## Versions

The repository pins Terraform AWS Provider `6.75.0`, the EKS module `21.30.2`, and requires Terraform `1.10.0` or later. Kubernetes version is configurable and sample roots currently use `1.37`.

## Prerequisites

- Terraform 1.10+
- AWS CLI credentials for the target account, preferably through IAM Identity Center or an assumed role
- An AWS account with permissions to create VPC, EKS, IAM, CloudWatch, GuardDuty, AWS Config, S3 and (when enabled) RDS resources
- A state bucket created using `bootstrap/state-backend/`
- Network access to the private EKS API endpoint (VPN, Direct Connect, bastion or a runner in the VPC)

## 1. Bootstrap remote state

From `bootstrap/state-backend/`:

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit state_bucket_name and aws_region.
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

Keep the bootstrap state file secure and out of Git. The state bucket is versioned, encrypted, blocks public access and denies insecure transport. Environment roots use Terraform 1.10+ S3 native state lock files (`use_lockfile = true`); DynamoDB locking is not required.

## 2. Configure an environment

Example for UAT:

```bash
cd environments/uat
cp terraform.tfvars.example terraform.tfvars
cp backend.hcl.example backend.hcl
```

Edit both files:

- Set the actual 12-digit `aws_account_id` in `terraform.tfvars`.
- Confirm the AWS region, CIDR ranges, node sizes and tags.
- Set the S3 state bucket in `backend.hcl`. Each environment has a distinct state key.
- Ensure VPC CIDRs do not overlap with connected networks or other VPCs.

Use a named profile or another short-lived credential mechanism, for example:

```bash
export AWS_PROFILE=uat-deploy
terraform init -backend-config=backend.hcl
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

The provider checks the authenticated AWS account against `aws_account_id` and fails if they do not match. Do not put credentials, access keys, DB passwords or private values in `.tfvars` files committed to Git.

## 3. Environment defaults

| Root | Region | VPC CIDR | EKS node example | NAT default | RDS default |
|---|---|---|---|---|---|
| develop | us-east-1 | 10.10.0.0/16 | t3.medium | Single NAT | Disabled |
| preview | us-east-1 | 10.20.0.0/16 | t3.large | Single NAT | Disabled |
| uat | us-west-2 | 10.30.0.0/16 | m6i.large | NAT per AZ | Disabled |
| production | us-west-2 | 10.40.0.0/16 | m6i.xlarge | NAT per AZ | Disabled |
| production-dr | us-east-1 | 10.50.0.0/16 | m6i.large (one-node warm pool) | NAT per AZ | Disabled until replica source is configured |

These are example values, not a recommendation to use the listed CIDRs or instance sizes without capacity, cost and connectivity review. AWS Config global-resource recording should be centralized in one chosen account region; the DR sample leaves AWS Config off while keeping regional GuardDuty enabled. RDS is disabled by default to prevent accidental database provisioning. Enable it deliberately and configure the source replica ARN for DR.

## 4. Important configuration notes

### EKS endpoint access

EKS API access is private by default. Run Terraform and `kubectl` from a network that can reach the VPC. Public access can be enabled by setting `cluster_endpoint_public_access = true` and populating `cluster_endpoint_public_access_cidrs` with explicit trusted CIDRs. Do not use `0.0.0.0/0`.

The sample cluster version is `1.37`. AWS lists standard support through December 1, 2027 and extended support through December 1, 2028. Confirm that the version is available in the selected region before deployment and plan upgrades before support deadlines.

### RDS

RDS is optional. The module creates a private PostgreSQL instance, stores the master password in Secrets Manager through RDS-managed credentials, enables storage encryption and automated backups, and enables deletion protection. Ingress is limited to explicitly passed security groups. If EKS is enabled, the EKS node security group is used; applications using Security Groups for Pods may require a dedicated application security group instead.

For a cross-region read replica, set `enable_rds = true`, provide the encrypted source database ARN through `rds_replication_source_db_arn`, and configure `rds_kms_key_id` when required. Check RDS engine/version/instance support and regional quotas before applying.

### GuardDuty and AWS Config

These services are account/region-level services. Deploy this security module once per AWS account/region. If multiple environment roots share the same AWS account and region, centralize these resources in a dedicated security root rather than attempting duplicate creation.

### Container Insights

The CloudWatch CPU alarm is disabled by default. Enable `enable_container_insights_alarm` only after the CloudWatch Observability add-on or a compatible Container Insights agent is installed and emitting `node_cpu_utilization` metrics with the `ClusterName` dimension. Configure `alarm_actions` with an SNS topic ARN to notify operators.

## 5. GitHub Actions

- `terraform-validate.yml` runs formatting, initialization, validation and a soft-fail Checkov scan on PRs and pushes.
- `terraform-plan.yml` is manually triggered and creates a plan for a selected environment.
- `terraform-apply.yml` is manually triggered and applies a freshly generated plan. Configure GitHub Environment required reviewers for `production` and `production-dr`.

For each GitHub Environment (`develop`, `preview`, `uat`, `production`, `production-dr`), configure these **variables**:

- `AWS_ACCOUNT_ID`: 12-digit target account ID
- `AWS_REGION`: target deployment region
- `AWS_TERRAFORM_ROLE_ARN`: IAM role trusted for GitHub OIDC
- `TF_STATE_BUCKET`: Terraform state S3 bucket
- `TF_STATE_REGION`: region containing the state bucket

Configure the AWS IAM role trust policy to trust only this repository and the permitted GitHub branch/environment subject, with audience `sts.amazonaws.com`. Grant least-privilege permissions for the environment. Do not use long-lived AWS access keys as GitHub secrets.

## 6. Disaster recovery

`disaster-recovery/secondary/` is an independent warm-standby infrastructure root. The RDS module supports a cross-region read replica, and `modules/route53-failover/` provides a basic primary/secondary Route 53 failover-record pattern. Review `disaster-recovery/runbook.md` before enabling the DR database or DNS resources.

Terraform alone does not replicate application state, images, secrets or data; it does not automatically promote the replica or execute failover/failback. DR readiness must be demonstrated through regular recovery exercises against agreed RTO/RPO objectives.

## 7. Validation before push

Run from the repository root:

```bash
terraform fmt -recursive

for root in environments/develop environments/preview environments/uat environments/production disaster-recovery/secondary bootstrap/state-backend; do
  terraform -chdir="$root" init -backend=false
  terraform -chdir="$root" validate
 done
```

The validation workflow performs the same checks in CI. This delivery has been statically reviewed, but Terraform CLI validation and an AWS plan have not been executed in this environment. Run the commands above and review every plan before deploying.

## Migration

See `docs/migration-from-workspaces.md` before moving any state from the old workspace-based root. Never run the old and new configurations concurrently against the same resources.

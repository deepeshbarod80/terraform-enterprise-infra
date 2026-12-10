# Architecture overview

## Repository layout

- `modules/`: reusable network, EKS, RDS, security, observability and Route 53 failover modules.
- `root-modules/platform/`: shared platform composition. It is called by each environment root.
- `environments/<environment>/`: independent Terraform root and S3 state key for develop, preview, UAT and production.
- `disaster-recovery/secondary/`: separate root and state for the production warm-standby region.
- `bootstrap/state-backend/`: creates the remote-state S3 bucket. Bootstrap itself initially uses local state.
- `.github/workflows/`: validation, manual plan and protected manual apply workflows.

## Provisioning flow

```mermaid
flowchart TD
  ENV[Environment root\nindependent backend and provider] --> PLATFORM[Shared platform root module]
  PLATFORM --> NET[Network module\nVPC, subnets, NAT, Flow Logs]
  PLATFORM --> EKS[EKS module\nprivate API, managed nodes, IRSA, control-plane logs]
  PLATFORM --> RDS[RDS module\noptional PostgreSQL primary or read replica]
  PLATFORM --> SEC[Security module\nGuardDuty and AWS Config]
  PLATFORM --> OBS[Observability module\nCloudWatch log group and optional alarms]
  DR[DR secondary root\nseparate account/region state] --> PLATFORM
  PROD[Production root] --> PLATFORM
  DR -. source DB ARN .-> RDS
```

## Isolation model

Each environment is a separate Terraform root directory, provider configuration and S3 state key. This is preferred over Terraform workspaces when environments differ by AWS account, region, access policy or lifecycle. The provider's `allowed_account_ids` setting is an additional guard against applying to the wrong account.

The state bucket is versioned, encrypted, blocked from public access and protected by a TLS-only bucket policy. Terraform 1.10+ S3 native lock files (`use_lockfile = true`) provide state locking without a DynamoDB table.

## Security defaults

- EKS API endpoint is private by default. Public access is opt-in and must use explicit trusted CIDRs.
- EKS control-plane log types are enabled and retained in CloudWatch. The Terraform execution identity is granted cluster-admin through an EKS access entry; replace this with centrally managed `access_entries` if your access model requires a separate platform-admin principal.
- Private node subnets use NAT for outbound access; use one NAT per AZ for higher availability or one shared NAT for lower non-production cost.
- RDS is disabled by default; when enabled, it is private, encrypted, has managed master credentials in Secrets Manager, backup retention, deletion protection and a security group with no ingress unless client security groups are explicitly supplied.
- AWS Config delivery bucket uses encryption, versioning, public-access blocking and a deny-insecure-transport policy.
- GuardDuty and AWS Config are enabled by default in the sample roots. They may incur AWS service charges.

## Important operational caveats

This repository is an infrastructure foundation, not a turnkey fully automated DR service. A real warm standby also requires application deployment and configuration synchronization, ECR image replication, secrets replication, data validation, DNS health checks, tested failover/failback procedures and an agreed RTO/RPO. See `disaster-recovery/runbook.md`.

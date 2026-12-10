# Production warm-standby DR runbook

> This is a starting runbook. Replace placeholders, nominate incident roles and rehearse it before treating the environment as recoverable.

## Before an incident

- Deploy `disaster-recovery/secondary/` into the selected DR region and keep its Terraform state separate from production.
- Create the secondary RDS read replica from the encrypted production DB. Set `rds_replication_source_db_arn` to the source DB ARN and configure a destination-region KMS key when required by the source encryption model.
- Continuously deploy application workloads to the standby EKS cluster using the same GitOps release process used by production.
- Configure ECR cross-region replication, secrets/configuration replication and any required S3 replication independently of this Terraform stack.
- Create a Route 53 failover record using `modules/route53-failover` after the primary and secondary application endpoints and health-check path are known.
- Define and publish the service RTO/RPO, escalation policy, data validation checks and failback plan.

## Failover procedure

1. Incident commander declares a regional disaster and records the decision timestamp.
2. Confirm the primary region is unavailable and that the failure is not limited to a single application or network dependency.
3. Check the secondary EKS cluster, ingress/load balancer, image availability, secrets, external integrations and required dependencies.
4. Confirm RDS replica lag and data integrity. Obtain explicit approval to promote the replica; promotion is a database state change and may make failback non-trivial.
5. Promote the secondary RDS read replica using the approved operational procedure, then update application connection configuration/secrets to use the promoted writer endpoint.
6. Scale standby node groups and application replicas to the agreed production capacity.
7. Validate synthetic checks, authentication, write/read transactions, background workers and critical business workflows.
8. Shift traffic using the approved Route 53 failover process. Verify DNS resolution and end-user transactions from multiple networks.
9. Monitor error rate, latency, saturation, database health and data consistency. Keep the incident commander informed.

## Failback

Do not simply switch DNS back. Establish replication from the new primary to the recovery region, validate data consistency, schedule a controlled maintenance window, and execute a documented reverse-failover plan. Update the runbook after each exercise.

## Limitations

Terraform creates infrastructure; it does not automatically detect a regional outage, promote RDS, synchronize Kubernetes application state, rotate secrets, or perform safe failback. Automated failover requires additional orchestration and guardrails and should be introduced only after manual drills are reliable.

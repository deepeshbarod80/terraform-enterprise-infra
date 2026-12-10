# Migration from the legacy workspace-based root

The legacy `root-modules/warm-standby-dr` workspace design has been replaced by one independent root per environment. Do not run the old root and the new roots against the same infrastructure at the same time.

## Recommended migration sequence

1. Freeze changes to the legacy Terraform workspace roots.
2. Back up each workspace state using `terraform workspace select <name>` followed by `terraform state pull > <environment>-backup.tfstate`. Store backups securely outside Git.
3. Review the planned address changes and provider/account/region mapping for each environment. The new module composition is not guaranteed to have identical resource addresses to the old root.
4. For resources that must be adopted without recreation, write and review explicit `moved` blocks or use `terraform state mv` with a verified state backup. Do not blindly import or apply.
5. Initialize the matching new environment root with its own backend key, then migrate state only after address mapping has been prepared and reviewed.
6. Run a refresh-only plan, then a normal plan. Investigate every create, replace and destroy before applying.
7. Repeat for each environment; never copy one environment's state into another environment key.

The new roots intentionally do not use dummy account IDs. Populate the actual 12-digit account ID in the local variable file or the matching GitHub Environment variables before planning.

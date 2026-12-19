# Terraform Operations Runbook

## 1. Purpose

Define safe procedures for provisioning, modifying, maintaining, and recovering AWS infrastructure managed through Terraform.

## 2. Infrastructure Management

| Component | Configuration |
|---|---|
| Infrastructure as Code | Terraform |
| Cloud provider | AWS |
| Primary region | us-east-1 |
| Authentication | AWS IAM Identity Center |
| AWS CLI profile | portfolio |
| Remote state backend | Amazon S3 |
| State locking | S3 native state locking |
| Environment | Production |
| Source control | GitHub |

## 3. Prerequisites

- Terraform installed locally.
- AWS CLI installed and configured.
- Authorized AWS administrative access.
- Access to the GitHub repository.
- Access to the Terraform remote state backend.
- Required local Terraform variable files configured.

## 4. Initialize the Environment

```bash
cd ~/cloud-portfolio/terraform

aws sso login --profile portfolio

aws sts get-caller-identity --profile portfolio

terraform init
```

Verify the AWS account identity before performing infrastructure operations.

## 5. Remote State Management

Terraform state is stored in a dedicated S3 bucket rather than being maintained exclusively on the local workstation.

| Property | Value |
|---|---|
| State bucket | elijahdavids-terraform-state-015989640671 |
| State key | portfolio/production/terraform.tfstate |
| Locking mechanism | S3 native lockfile |

Remote state provides centralized infrastructure state management. State locking prevents concurrent Terraform operations from interfering with one another.

The state backend infrastructure is managed separately through the bootstrap configuration.

## 6. Standard Infrastructure Change Procedure

Create a feature branch before modifying Terraform configuration.

After implementing the required changes, run:

```bash
terraform fmt -recursive
terraform validate
terraform plan -input=false -out=change.tfplan
```

Review the saved execution plan:

```bash
terraform show change.tfplan
```

Confirm:

- Only intended resources are affected.
- No unexpected resource replacements are proposed.
- No unintended resource deletions are proposed.
- Security permissions remain appropriately scoped.
- Cost implications have been considered.

Apply the reviewed plan:

```bash
terraform apply change.tfplan
```

Verify infrastructure consistency:

```bash
terraform plan -input=false
```

Expected result:

```text
No changes. Your infrastructure matches the configuration.
```

Commit the reviewed Terraform configuration and submit a pull request.

## 7. Infrastructure Drift Detection

Infrastructure drift occurs when deployed resources differ from their declared Terraform configuration.

Detect drift using:

```bash
terraform plan -input=false
```

If unexpected differences are detected:

1. Identify the affected resources.
2. Determine whether the change was intentional.
3. Review relevant AWS configuration and CloudTrail activity.
4. Update Terraform configuration if the external change should be retained.
5. Apply corrective changes if the declared configuration should be restored.
6. Verify that no unintended differences remain.

Do not automatically apply a plan containing unexplained changes.

## 8. Importing Existing Infrastructure

Existing AWS resources can be adopted into Terraform without recreating them.

The existing AWS monthly budget was imported using a declarative import block.

Example:

```hcl
import {
  to = aws_budgets_budget.personal
  id = "015989640671:Personal-AWS-Monthly-Budget"
}
```

Generate initial resource configuration when appropriate:

```bash
terraform plan -generate-config-out=generated.tf
```

Review and refine generated configuration before applying.

Remove unsupported computed attributes and resolve conflicting configuration arguments.

Verify that the import does not introduce unintended resource modifications or replacements.

## 9. State Lock Recovery

An interrupted Terraform operation may leave a stale state lock.

Before attempting recovery, inspect running local Terraform processes:

```bash
pgrep -fl terraform
```

Confirm that no other workstation, automation, or authorized operator is actively using the same remote state.

If the lock is confirmed to be stale:

```bash
terraform force-unlock <lock-id>
```

Use the lock ID returned in the Terraform error message.

Verify successful recovery:

```bash
terraform plan -input=false
```

Do not routinely bypass state locking using `-lock=false`.

## 10. Terraform State Recovery

If Terraform state becomes corrupted or unavailable:

1. Stop all Terraform operations.
2. Investigate the remote state backend.
3. Inspect available S3 state object versions, if versioning is enabled.
4. Identify a known-good state version.
5. Preserve the current state for investigation.
6. Review the proposed recovery with an authorized operator.
7. Restore the appropriate state version.
8. Verify resource mappings and infrastructure consistency before applying changes.

Restoring Terraform state does not automatically restore deployed AWS resources.

Full Terraform state restoration has not been tested as part of this project.

## 11. Sensitive Information Management

Sensitive values must not be committed to the public repository.

Excluded files include:

- Terraform state files.
- Terraform variable value files.
- Saved Terraform execution plans.
- Local Terraform provider directories.
- Environment files containing credentials.
- Private keys.

Budget notification recipients are supplied through a sensitive Terraform variable and an ignored local variable file.

Marking a Terraform variable as sensitive suppresses its display in normal CLI output but does not encrypt the value or prevent it from being stored in state.

Remote state and saved execution plans must therefore be treated as sensitive artifacts.

## 12. Troubleshooting

| Issue | Response |
|---|---|
| Expired AWS credentials | Refresh the AWS SSO session |
| State lock conflict | Confirm no active operations before recovering the lock |
| Provider initialization failure | Review provider configuration and network connectivity |
| Unexpected resource replacement | Stop and investigate the execution plan |
| Missing variable values | Verify local variable files are present and saved |
| AWS AccessDenied | Review AWS identity and required IAM permissions |
| Infrastructure drift | Reconcile deployed resources with declared configuration |

## 13. Engineering Experience

This project demonstrated:

- Infrastructure provisioning through Terraform.
- Remote state management and native state locking.
- Adoption of existing AWS resources through declarative imports.
- Sensitive variable management.
- IAM permission reduction.
- Recovery from a stale remote state lock.
- Post-apply infrastructure drift verification.

## 14. Known Limitations

- Terraform infrastructure changes currently require manual review and execution.
- Automated Terraform plan and apply pipelines have not been implemented.
- Full remote state restoration has not been tested.
- Terraform does not independently back up application data.
- Infrastructure changes and application deployments are managed through separate operational procedures.

## 15. Related Runbooks

- [Production Deployment](deployment.md)
- [Application Rollback](rollback.md)
- [S3 Object Recovery](s3-recovery.md)
- [Incident Response](incident-response.md)
- [Cost Management](cost-management.md)
# AWS Cost Management Runbook

## 1. Purpose

Define procedures for monitoring AWS expenditure, investigating unexpected charges, and maintaining cost-efficient production infrastructure.

## 2. Budget Configuration

| Property | Configuration |
|---|---|
| Budget name | Personal-AWS-Monthly-Budget |
| Monthly budget | $10 USD |
| Budget type | Cost |
| Cost metric | UnblendedCost |
| Scope | AWS account |
| Frequency | Monthly |
| Management | Terraform |
| Notifications | Email |

The budget excludes credits and refunds from its cost calculation.

## 3. Budget Alert Thresholds

| Threshold | Amount | Notification type |
|---|---|---|
| 50% | $5.00 | Actual spending |
| 85% | $8.50 | Actual spending |
| 100% | $10.00 | Actual spending |
| 100% | $10.00 | Forecasted spending |

Notifications are triggered when the applicable threshold is exceeded.

AWS Budgets provides spending visibility and notifications. It does not automatically prevent additional AWS charges or shut down resources.

## 4. Verify Budget Configuration

Authenticate to AWS:

```bash
aws sso login --profile portfolio
```

Inspect the configured budget:

```bash
aws budgets describe-budget \
  --account-id 015989640671 \
  --budget-name Personal-AWS-Monthly-Budget \
  --profile portfolio \
  --no-cli-pager
```

Verify notification thresholds:

```bash
aws budgets describe-notifications-for-budget \
  --account-id 015989640671 \
  --budget-name Personal-AWS-Monthly-Budget \
  --profile portfolio \
  --no-cli-pager
```

Confirm that the expected budget and all four notification thresholds are configured.

## 5. Potential Cost Drivers

| AWS Service | Potential Cost Driver |
|---|---|
| Amazon S3 | Storage, requests, and noncurrent object versions |
| Amazon CloudFront | Data transfer, requests, and cache invalidations |
| Amazon Route 53 | Health checks |
| Amazon CloudWatch | Alarms, dashboards, and billable monitoring usage |
| Amazon SNS | Notification delivery and API requests |
| AWS CloudTrail | Additional trails, data events, or billable logging |
| Terraform state backend | S3 storage, object versions, and requests |

Actual charges depend on usage, pricing, applicable allowances, and account configuration.

## 6. Budget Alert Response

### Actual spending exceeds 50%

- Review month-to-date spending.
- Identify the highest-cost AWS services.
- Compare spending with expected infrastructure usage.
- Investigate unexpected increases.

### Actual spending exceeds 85%

- Perform a detailed cost investigation.
- Review recent infrastructure changes.
- Identify unused or unnecessary resources.
- Defer nonessential infrastructure expansion until spending is understood.

### Actual or forecasted spending exceeds 100%

- Prioritize investigation of the cost increase.
- Identify the responsible services and resources.
- Review recent deployment and infrastructure activity.
- Implement appropriate cost mitigation measures.
- Verify production availability following any changes.
- Document the cause and corrective actions.

Do not delete critical production resources solely to reduce costs.

## 7. Cost Investigation Procedure

1. Open the AWS Billing and Cost Management console.
2. Review month-to-date expenditure.
3. Open AWS Cost Explorer.
4. Group expenditure by AWS service.
5. Investigate unexpected services or usage increases.
6. Review relevant regions and usage types.
7. Compare spending against previous periods.
8. Review recent infrastructure changes.
9. Identify and implement appropriate corrective actions.
10. Monitor subsequent spending.

Billing information and budget notifications may be delayed and should not be treated as real-time spending controls.

## 8. Cost Optimization Practices

- Use static website architecture instead of continuously running compute instances where appropriate.
- Use CloudFront caching to reduce unnecessary origin requests.
- Prefer targeted cache invalidations when practical.
- Monitor S3 noncurrent object version accumulation.
- Remove explicitly identified temporary test resources after validation.
- Review monitoring costs and operational requirements.
- Avoid provisioning infrastructure without a defined purpose.
- Review Terraform execution plans before applying changes.
- Evaluate lifecycle policies against recovery and retention requirements.

## 9. Resource Cleanup

Temporary infrastructure must be reviewed and removed when no longer required.

Examples from this project include:

- Temporary CloudFront domain recovery infrastructure.
- Temporary CloudFront distribution tenants.
- Isolated S3 recovery test objects and their versions.

Before removing resources:

1. Confirm the resource is no longer required.
2. Identify dependencies.
3. Review potential production impact.
4. Review the Terraform plan where applicable.
5. Perform controlled cleanup.
6. Verify production availability.
7. Document the completed cleanup.

## 10. Terraform Budget Management

The existing AWS account budget was adopted into Terraform through a declarative import.

Budget notification recipients are supplied through a sensitive Terraform variable and an ignored local variable file.

Budget configuration changes must follow the Terraform Operations Runbook.

## 11. Review Schedule

| Frequency | Activity |
|---|---|
| Weekly | Review month-to-date spending |
| Monthly | Review service-level expenditure and budget effectiveness |
| After infrastructure changes | Assess potential cost impact |
| After budget alerts | Investigate and document unexpected spending |
| After temporary experiments | Verify resource cleanup |

## 12. Known Limitations

- AWS Budgets does not enforce a hard spending cap.
- The budget is account-wide rather than exclusively scoped to the portfolio.
- Billing information may be delayed.
- Automated cost remediation has not been implemented.
- Long-term S3 lifecycle and retention policies require further evaluation.
- Quantified cost savings have not been established through a formal comparative analysis.

## 13. Related Runbooks

- [Terraform Operations](terraform-operations.md)
- [Incident Response](incident-response.md)
- [S3 Object Recovery](s3-recovery.md)
- [Production Deployment](deployment.md)
# Production Incident Response Runbook

## 1. Purpose

Define a structured process for detecting, investigating, mitigating, and resolving incidents affecting the production AWS portfolio.

## 2. Monitoring Infrastructure

| Component | Responsibility |
|---|---|
| Amazon CloudWatch | Infrastructure metrics, alarms, and dashboards |
| Route 53 Health Checks | External website availability monitoring |
| Amazon SNS | Email alert notifications |
| GitHub Actions | Deployment execution and failure logs |
| AWS CloudTrail | AWS API activity and security investigations |
| AWS Budgets | Cost threshold notifications |

## 3. Production Alarms

| Alarm | Purpose |
|---|---|
| `portfolio-production-unavailable` | Detect website availability failures |
| `portfolio-production-4xx-errors` | Detect elevated client error rates |
| `portfolio-production-5xx-errors` | Detect elevated server error rates |

CloudWatch dashboard: `portfolio-production`

SNS topic: `portfolio-production-alerts`

## 4. Incident Classification

| Severity | Description | Example |
|---|---|---|
| SEV-1 | Critical production failure | Complete website outage or confirmed security compromise |
| SEV-2 | Significant degradation | Broken project pages or elevated server errors |
| SEV-3 | Minor operational issue | Isolated missing assets or noncritical deployment failure |
| SEV-4 | Informational event | Budget warning or maintenance notification |

Severity should be adjusted according to actual impact. A cost or security alert may require escalation depending on its circumstances.

## 5. Incident Response Lifecycle

1. Detection — Identify an alert or reported failure.
2. Assessment — Confirm the incident and determine its severity.
3. Investigation — Identify affected infrastructure and potential causes.
4. Mitigation — Limit the impact and restore normal operation.
5. Validation — Confirm service recovery.
6. Documentation — Record findings and preventive actions.

## 6. Initial Investigation

Authenticate to AWS:

```bash
aws sso login --profile portfolio
```

Check production availability:

```bash
curl -I https://portfolio.elijahdavids.com
```

Review CloudWatch alarms:

```bash
aws cloudwatch describe-alarms \
  --state-value ALARM \
  --region us-east-1 \
  --profile portfolio \
  --output table \
  --no-cli-pager
```

Check CloudFront distribution status:

```bash
aws cloudfront get-distribution \
  --id E3M2H6CYAA3QPY \
  --profile portfolio \
  --query 'Distribution.{Status:Status,Enabled:DistributionConfig.Enabled}' \
  --no-cli-pager
```

Review DNS resolution:

```bash
dig portfolio.elijahdavids.com
```

Review recent GitHub Actions deployments and identify infrastructure or application changes that occurred before the incident.

## 7. Troubleshooting Matrix

| Symptom | Potential Cause | Response |
|---|---|---|
| HTTP 403 | Origin permissions or missing object | Review S3 object existence, bucket policy, and CloudFront OAC |
| HTTP 404 | Missing application route or asset | Review build output and URL rewrite configuration |
| HTTP 5xx | Origin or CloudFront failure | Review metrics, distribution configuration, and AWS service health |
| DNS failure | Incorrect DNS configuration | Verify Cloudflare records and CloudFront aliases |
| TLS failure | Certificate or hostname mismatch | Review ACM certificate status and CloudFront configuration |
| Stale content | Cached application files | Verify cache invalidation |
| Deployment failure | Build, authentication, or permission issue | Review GitHub Actions logs |
| Unexpected AWS charges | Increased usage or resource consumption | Review AWS Budgets and Cost Explorer |

## 8. Mitigation Procedures

Select the appropriate recovery procedure based on the identified failure.

### Application failure

Follow the Application Rollback Runbook to restore a known-good Git revision and redeploy through GitHub Actions.

### Individual S3 object failure

Follow the S3 Object Recovery Runbook to restore a previous object version.

### Infrastructure failure

Review the Terraform configuration and execution plan before applying corrective changes.

### Security incident

- Identify affected identities and resources.
- Contain unauthorized access.
- Preserve relevant logs and evidence.
- Review AWS CloudTrail activity.
- Revoke or restrict compromised access as appropriate.
- Restore affected services after containment.
- Document the incident and corrective actions.

### Unexpected spending

Follow the Cost Management Runbook to investigate usage and identify unnecessary resources.

## 9. Recovery Validation

Before declaring an incident resolved:

- Confirm production routes return expected HTTP responses.
- Verify application functionality in a browser.
- Confirm static assets load correctly.
- Verify relevant infrastructure is operational.
- Review monitoring metrics and alarm states.
- Confirm the original failure is no longer reproducible.
- Record the actual service restoration time.

## 10. Post-Incident Report Template

**Incident ID:**

**Date and time (UTC):**

**Severity:**

**Affected services:**

**Customer impact:**

**Detection method:**

**Incident timeline:**

**Root cause:**

**Mitigation actions:**

**Recovery duration:**

**Validation results:**

**Preventive actions:**

**Lessons learned:**

## 11. Known Limitations

- Incident response is currently managed by a single project maintainer.
- Automated monitoring does not detect every application-level failure.
- Email notifications require a confirmed and accessible subscription.
- Automated incident remediation has not been implemented.
- Formal incident response service-level agreements have not been established.
- Full application and regional disaster recovery have not been tested.

## 12. Related Runbooks

- [Production Deployment](deployment.md)
- [Application Rollback](rollback.md)
- [S3 Object Recovery](s3-recovery.md)
- [Terraform Operations](terraform-operations.md)
- [Cost Management](cost-management.md)
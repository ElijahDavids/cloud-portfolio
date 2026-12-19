# Application Rollback Runbook

## 1. Purpose

Restore the production portfolio to a known-good application state following a faulty deployment, while preserving source control history and minimizing service disruption.

## 2. Rollback Triggers

Initiate a rollback when:

- A deployment introduces broken application functionality.
- Production routes become inaccessible.
- Critical static assets fail to load.
- Monitoring detects deployment-related availability issues.
- A release introduces a significant security vulnerability.

## 3. Recovery Strategy

GitHub serves as the source of truth for application code. GitHub Actions rebuilds and redeploys the application to Amazon S3, followed by CloudFront cache invalidation.

S3 versioning provides an alternative recovery mechanism for individual objects.

## 4. Incident Assessment

1. Confirm the reported production failure.
2. Review CloudWatch metrics and availability alarms.
3. Review the latest GitHub Actions deployment logs.
4. Identify the faulty release and affected components.
5. Identify the last known-good Git commit.
6. Determine whether application rollback or infrastructure remediation is required.

## 5. Application Rollback Procedure

### Create a rollback branch

Synchronize the local repository:

```bash
git switch main
git pull --ff-only origin main
git switch -c rollback/production-recovery
```

### Identify the faulty commit

```bash
git --no-pager log --oneline -15
```

Review the commit history and confirm which changes introduced the failure.

For a standard commit:

```bash
git revert <faulty-commit-sha>
```

For a merge commit, after verifying that the first parent represents the previous production history:

```bash
git revert -m 1 <faulty-merge-commit-sha>
```

Resolve any conflicts before proceeding. If multiple commits contributed to the incident, review and revert the necessary changes in the appropriate order.

### Validate the recovered application

```bash
npm ci
npm run build
```

### Submit the rollback

```bash
git push -u origin rollback/production-recovery
```

Create a pull request targeting `main`. Review the rollback changes and merge the pull request.

## 6. Automated Recovery

After merging, GitHub Actions:

1. Checks out the restored application source.
2. Installs dependencies.
3. Builds the Astro website.
4. Authenticates with AWS using OIDC.
5. Uploads the recovered application to S3.
6. Invalidates CloudFront cached content.
7. Verifies production availability.

## 7. Recovery Validation

Verify the following production routes:

```bash
for route in / /projects/cloud-portfolio/ /projects/aws-cloud-migration/
do
  curl -sS -o /dev/null \
    -w "%{http_code} %{url_effective}\n" \
    "https://portfolio.elijahdavids.com$route"
done
```

All routes should return HTTP 200.

Additionally:

- Confirm GitHub Actions completed successfully.
- Verify CloudFront invalidation completed.
- Test website functionality in a browser.
- Confirm static assets load correctly.
- Review CloudWatch metrics for continuing errors.

## 8. Recovery Objectives

Recovery Time Objective (RTO) defines the maximum acceptable service restoration time.

Recovery Point Objective (RPO) defines the maximum acceptable data loss measured in time.

Formal application-level RTO and RPO targets have not yet been established or validated.

A controlled S3 object recovery exercise demonstrated successful restoration in five seconds with matching SHA-256 checksums. This measurement does not represent full application recovery time.

## 9. Post-Incident Review

Document:

- Incident detection time.
- Affected components.
- Root cause.
- Recovery actions.
- Actual service restoration time.
- Validation results.
- Preventive measures.

## 10. Known Limitations

- The deployment pipeline does not automatically remove obsolete S3 objects.
- Application rollback does not automatically reverse Terraform infrastructure changes.
- Rebuilding from Git may not produce byte-identical artifacts.
- Individual S3 object versions are not atomic snapshots of the entire application.
- Full regional disaster recovery has not been implemented or tested.

## 11. Related Runbooks

- [Production Deployment](deployment.md)
- [S3 Object Recovery](s3-recovery.md)
- [Incident Response](incident-response.md)
- [Terraform Operations](terraform-operations.md)
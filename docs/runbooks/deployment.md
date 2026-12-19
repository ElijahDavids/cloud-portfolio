# Production Deployment Runbook

## 1. Purpose

This runbook defines the procedure for deploying the Astro portfolio website to AWS using GitHub Actions and OpenID Connect (OIDC) authentication.

## 2. Environment

| Component | Configuration |
|---|---|
| Environment | Production |
| Source control | GitHub |
| Production branch | `main` |
| CI/CD | GitHub Actions |
| Application framework | Astro |
| Origin | Amazon S3 |
| Content delivery | Amazon CloudFront |
| Authentication | GitHub OIDC and AWS IAM |
| Production URL | https://portfolio.elijahdavids.com |

## 3. Prerequisites

- Access to the GitHub repository.
- Node.js 24 and npm installed locally.
- Configured GitHub Actions repository variables.
- Active AWS IAM deployment role and OIDC provider.
- Operational S3 bucket and CloudFront distribution.

## 4. Deployment Procedure

1. Synchronize the local repository with the production branch.
2. Create a feature branch.
3. Implement the required changes.
4. Install dependencies using `npm ci`.
5. Validate the application using `npm run build`.
6. Commit and push the changes.
7. Open a pull request targeting `main`.
8. Review and merge the pull request.
9. Monitor the deployment in GitHub Actions.

## 5. Automated Deployment Pipeline

The deployment workflow performs the following operations:

1. Checks out the repository using a SHA-pinned GitHub Action.
2. Configures the Node.js environment.
3. Installs application dependencies.
4. Builds the Astro static website.
5. Authenticates with AWS using temporary OIDC credentials.
6. Verifies the assumed AWS identity.
7. Synchronizes build artifacts to Amazon S3.
8. Creates a CloudFront cache invalidation.
9. Waits for the invalidation to complete.
10. Verifies production website availability.

## 6. Post-Deployment Validation

Confirm the following:

- GitHub Actions workflow completed successfully.
- Production homepage returns HTTP 200.
- Project case study pages load correctly.
- Static assets render correctly.
- CloudFront invalidation completed.
- No unexpected CloudWatch alarms are active.

## 7. Troubleshooting

| Issue | Investigation |
|---|---|
| Build failure | Review dependency installation and Astro build logs. |
| OIDC authentication failure | Verify IAM trust policy, repository identity and branch conditions. |
| S3 AccessDenied | Review deployment role permissions and bucket configuration. |
| Stale website content | Verify CloudFront invalidation status. |
| HTTP 403 or 5xx | Review CloudFront configuration, origin access and monitoring metrics. |
| Broken application | Identify the last known-good release and initiate rollback. |

## 8. Security Controls

- No long-lived AWS access keys are required by the deployment pipeline.
- IAM permissions are scoped to required deployment resources.
- GitHub Actions dependencies are pinned to commit SHAs.
- Checkout credentials are not persisted.
- Production deployments are restricted to the main branch.
- Deployment jobs have a ten-minute timeout.
- Concurrent production deployments are controlled.
- The deployment role does not have S3 object deletion permissions.

## 9. Rollback

If a deployment introduces a production failure, follow the [Application Rollback Runbook](rollback.md).

## 10. Known Limitations

The deployment pipeline does not automatically delete obsolete S3 objects. Removed application files may require controlled administrative cleanup.

HTTP availability checks do not guarantee complete application functionality. Browser-based validation is required after significant changes.

## 11. Success Criteria

A deployment is considered successful when the automated workflow completes, production routes are accessible, application functionality is verified, and no deployment-related incidents remain unresolved.
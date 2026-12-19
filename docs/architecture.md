# AWS Cloud Portfolio — Architecture Documentation

## 1. Executive Summary

This project migrated a personal developer portfolio from Vercel to a secure, automated, and Terraform-managed AWS environment.

The architecture prioritizes security, operational reliability, infrastructure reproducibility, cost efficiency, and automated application delivery without requiring continuously running compute instances.

## 2. Architecture Objectives

- Eliminate dependency on the previous hosting platform.
- Implement infrastructure as code using Terraform.
- Secure static website hosting through private Amazon S3 storage.
- Deliver content globally through Amazon CloudFront.
- Automate application deployments through GitHub Actions.
- Eliminate long-lived AWS credentials from the deployment pipeline.
- Implement monitoring, alerting, and cost governance.
- Establish documented operational and recovery procedures.

## 3. Architecture Diagram

```mermaid
flowchart TD
    User[Website Visitors]
    DNS[Cloudflare DNS]
    CF[Amazon CloudFront]
    ACM[AWS Certificate Manager]
    Function[CloudFront Function]
    S3[Private Amazon S3 Bucket]

    Dev[Developer]
    GitHub[GitHub Repository]
    Actions[GitHub Actions]
    IAM[AWS IAM Deployment Role]

    TF[Terraform]
    State[S3 Remote State and Locking]

    R53[Route 53 Health Check]
    CW[Amazon CloudWatch]
    SNS[Amazon SNS]
    Admin[Project Maintainer]
    Budget[AWS Budgets]

    User -->|DNS Resolution| DNS
    DNS -.->|Resolves to| CF
    User -->|HTTPS Requests| CF
    ACM -.->|TLS Certificate| CF
    CF -->|Viewer Request| Function
    CF -->|Origin Access Control| S3

    Dev --> GitHub
    GitHub --> Actions
    Actions -->|OIDC Authentication| IAM
    IAM -.->|Scoped Permissions| S3
    IAM -.->|Scoped Permissions| CF
    Actions -->|Deploy Build Artifacts| S3
    Actions -->|Cache Invalidation| CF

    Dev --> TF
    TF --> State
    TF -.->|Infrastructure Management| CF
    TF -.->|Infrastructure Management| S3
    TF -.->|Infrastructure Management| IAM
    TF -.->|Infrastructure Management| CW
    TF -.->|Infrastructure Management| R53
    TF -.->|Infrastructure Management| Budget

    R53 -->|Availability Check| CF
    R53 -->|Health Metrics| CW
    CF -->|Operational Metrics| CW
    CW -->|Alarm Notifications| SNS
    SNS --> Admin
    Budget -->|Cost Notifications| Admin
```

## 4. Technology Stack

| Technology | Responsibility |
|---|---|
| Astro | Static website generation |
| Amazon S3 | Private application artifact storage |
| Amazon CloudFront | Global content delivery and caching |
| CloudFront Functions | Viewer-request URL rewriting |
| Origin Access Control | Secure CloudFront-to-S3 access |
| AWS Certificate Manager | HTTPS certificate management |
| Cloudflare | Public DNS management |
| Terraform | Infrastructure provisioning and management |
| GitHub Actions | Automated application deployment |
| AWS IAM | Identity and access management |
| OpenID Connect | Temporary deployment authentication |
| Amazon CloudWatch | Metrics, alarms, and dashboards |
| Amazon Route 53 | External availability monitoring |
| Amazon SNS | Operational alert delivery |
| AWS Budgets | Account-level cost governance |
| AWS CloudTrail | AWS API activity investigation |

## 5. Application Request Flow

1. A visitor requests the production portfolio domain.
2. Cloudflare DNS resolves the domain to Amazon CloudFront.
3. The visitor establishes an HTTPS connection with CloudFront.
4. CloudFront Functions rewrite applicable application routes.
5. CloudFront serves cached content when available.
6. On a cache miss, CloudFront retrieves the requested object from the private S3 origin using Origin Access Control.
7. CloudFront returns the requested content to the visitor.

Direct public access to the S3 origin is restricted.

## 6. CI/CD Architecture

Application deployments are triggered by changes merged into the main branch or an authorized manual workflow dispatch from main.

The deployment pipeline performs dependency installation, application compilation, OIDC authentication, S3 synchronization, CloudFront cache invalidation, and production availability verification.

GitHub Actions assumes a dedicated AWS IAM role using temporary credentials rather than stored AWS access keys.

### Deployment Security Controls

- Repository-specific and branch-specific IAM trust conditions.
- Resource-scoped deployment permissions.
- No S3 object deletion permissions for the deployment role.
- SHA-pinned GitHub Actions dependencies.
- Nonpersistent checkout credentials.
- Controlled deployment concurrency.
- Ten-minute deployment job timeout.

## 7. Infrastructure as Code

Terraform manages the AWS infrastructure and associated configuration.

Infrastructure state is stored in a dedicated Amazon S3 backend with native state locking.

The state backend is managed through a separate bootstrap configuration.

Infrastructure operations include configuration validation, execution plan review, controlled application, and post-apply drift detection.

Sensitive variable values, state files, and saved execution plans are excluded from public source control.

## 8. Security Architecture

| Security Control | Implementation |
|---|---|
| Private origin | Restricted S3 public access |
| Origin authentication | CloudFront Origin Access Control |
| Encryption at rest | S3 server-side encryption |
| Encryption in transit | HTTPS through CloudFront |
| Deployment authentication | GitHub OIDC and temporary AWS credentials |
| Least privilege | Resource-scoped IAM deployment permissions |
| Human authentication | AWS IAM Identity Center |
| Supply chain security | SHA-pinned GitHub Actions |
| State concurrency protection | S3 native Terraform state locking |
| Sensitive configuration | Sensitive variables and ignored local value files |

## 9. Monitoring and Observability

Production monitoring consists of:

- Route 53 external website health checks.
- CloudWatch website availability alarms.
- CloudWatch client and server error rate alarms.
- A centralized CloudWatch operational dashboard.
- SNS email notifications.
- GitHub Actions deployment logs.
- CloudTrail API activity investigation.

The monitoring architecture provides operational visibility and alerting but does not implement automated incident remediation.

## 10. Cost Governance

The architecture uses static object storage and a content delivery network rather than continuously running application servers.

An existing $10 monthly AWS account budget was imported into Terraform.

Budget notifications are configured at 50%, 85%, and 100% of actual spending, with an additional 100% forecasted spending notification.

The budget is account-wide and does not enforce a hard spending limit.

## 11. Recovery Architecture

The recovery strategy consists of three independent mechanisms:

| Recovery Mechanism | Purpose |
|---|---|
| Git version history | Application source recovery |
| S3 object versioning | Individual object recovery |
| Terraform configuration and remote state | Infrastructure management and reconciliation |

A controlled S3 recovery exercise successfully restored a previously overwritten object in five seconds, with matching SHA-256 checksums and byte-level content verification.

The test artifacts were subsequently removed, and production availability was verified.

Full application rollback, Terraform state restoration, and regional disaster recovery have not been tested end to end.

## 12. Significant Engineering Challenges

### Cross-Account CloudFront Domain Conflict

The production domain was associated with an external CloudFront distribution tenant connected to the previous hosting environment.

Standard alias reassociation attempts were unsuccessful.

The conflict was resolved using temporary CloudFront multi-tenant infrastructure, DNS ownership verification, domain takeover, and subsequent transfer to the permanent CloudFront distribution.

Temporary recovery infrastructure was removed after successful domain migration.

### GitHub OIDC Authentication Failure

The initial deployment pipeline failed because the configured IAM trust policy did not match the identity-qualified GitHub OIDC subject.

AWS CloudTrail was used to investigate the failed authentication attempts.

The IAM trust policy was corrected to match the actual repository and branch identity without expanding deployment permissions.

The subsequent deployment completed successfully in 43 seconds.

### Terraform State Lock Conflict

An interrupted Terraform operation left a stale remote state lock.

The lock was recovered after confirming that no active Terraform process was using the state.

Subsequent Terraform planning confirmed infrastructure consistency.

### Existing Resource Adoption

An existing AWS budget was imported into Terraform using a declarative import block.

Generated configuration was refined to remove unsupported computed attributes and resolve conflicting arguments.

Budget notifications were subsequently enhanced without recreating the existing budget.

## 13. Architectural Trade-offs

| Decision | Benefit | Trade-off |
|---|---|---|
| Static website architecture | Reduced infrastructure complexity | Limited server-side functionality |
| Private S3 origin | Improved origin security | Requires CloudFront access configuration |
| OIDC authentication | Eliminates stored AWS deployment keys | Requires precise IAM trust conditions |
| S3 versioning | Individual object recovery | Additional storage consumption |
| Manual Terraform execution | Controlled infrastructure changes | Requires operator involvement |
| No automated S3 deletion | Reduced destructive deployment risk | Obsolete objects may accumulate |
| Single-region origin | Simplified infrastructure management | No independent regional origin failover |

## 14. Operational Documentation

- [Production Deployment](runbooks/deployment.md)
- [Application Rollback](runbooks/rollback.md)
- [S3 Object Recovery](runbooks/s3-recovery.md)
- [Incident Response](runbooks/incident-response.md)
- [Terraform Operations](runbooks/terraform-operations.md)
- [Cost Management](runbooks/cost-management.md)

## 15. Future Improvements

Potential improvements include:

- Automated Terraform validation and planning.
- Application-level synthetic monitoring.
- S3 lifecycle and retention policy optimization.
- Automated deployment rollback.
- Formal application recovery objectives.
- Independent backup and regional disaster recovery strategies.
- Automated security and dependency scanning.

These improvements are outside the current project scope and are not represented as implemented capabilities.

## 16. Conclusion

The project demonstrates practical cloud engineering through infrastructure automation, secure application delivery, identity management, operational monitoring, cost governance, incident investigation, and controlled recovery testing.

The resulting architecture provides a foundation for maintaining a production static website while applying established cloud engineering and DevOps practices.
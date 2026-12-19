# Cloud Portfolio — Elijah Davids

[![Astro](https://img.shields.io/badge/Astro-Framework-BC52EE?logo=astro)](https://astro.build/)
[![AWS](https://img.shields.io/badge/AWS-Cloud_Infrastructure-FF9900)](https://aws.amazon.com/)
[![Terraform](https://img.shields.io/badge/Terraform-Infrastructure_as_Code-844FBA?logo=terraform)](https://www.terraform.io/)
[![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-CI%2FCD-2088FF?logo=githubactions)](https://github.com/ElijahDavids/cloud-portfolio/actions)
[![Cloudflare](https://img.shields.io/badge/Cloudflare-DNS-F38020?logo=cloudflare)](https://www.cloudflare.com/)

**Live Website:** https://portfolio.elijahdavids.com

**Project Repository:** https://github.com/ElijahDavids/cloud-portfolio

## Project Overview

This project is my personal cloud engineering portfolio, built to showcase my professional background, technical skills, certifications, and independent infrastructure projects.

Originally hosted on Vercel, the portfolio was migrated to Amazon Web Services to gain hands-on experience designing, provisioning, securing, deploying, and monitoring cloud infrastructure.

The project demonstrates practical implementation of infrastructure as code, identity federation, automated deployments, content delivery, DNS management, remote state management, and operational monitoring.

## Technology Stack

| Technology | Purpose |
|---|---|
| Astro | Static site generation |
| Tailwind CSS | Responsive frontend design |
| TypeScript | Application development and type safety |
| Git / GitHub | Version control and source code management |
| GitHub Actions | Automated CI/CD pipeline |
| Amazon S3 | Private static website storage |
| Amazon CloudFront | Global content delivery and HTTPS |
| AWS Certificate Manager | TLS certificate management |
| AWS IAM | Access control and identity federation |
| Terraform | Infrastructure provisioning and management |
| Cloudflare | DNS management |
| Amazon CloudWatch | Infrastructure monitoring and alarms |
| Amazon SNS | Incident and recovery notifications |
| Amazon Route 53 | Independent endpoint health monitoring |
| AWS Budgets | Cost governance and spending notifications |
| AWS CloudTrail | API activity auditing and incident investigation |
| VS Code | Development environment |

## Architecture

The infrastructure separates application deployment, content delivery, infrastructure management, and operational monitoring.

### Application Deployment

Developer → GitHub → GitHub Actions → AWS IAM OIDC → Amazon S3 → CloudFront cache invalidation

GitHub Actions builds the Astro application, obtains temporary AWS credentials through OIDC federation, uploads the generated static assets to Amazon S3, and invalidates the CloudFront cache.

### Content Delivery

Visitor → Cloudflare DNS → Amazon CloudFront → Origin Access Control → Private Amazon S3 bucket

Cloudflare resolves the custom domain to CloudFront. CloudFront delivers content over HTTPS using an ACM-managed certificate and securely accesses the private S3 origin through Origin Access Control.

### Infrastructure Management

Terraform → AWS Resources

Terraform State → Encrypted, Versioned S3 Backend

State Concurrency → Native S3 State Locking

Infrastructure configuration is maintained in version control, while Terraform state is stored separately in a dedicated S3 backend.

### Monitoring and Observability

CloudFront Metrics → CloudWatch Alarms → SNS → Email Notifications

Route 53 Health Checks → CloudWatch Availability Alarm → SNS → Email Notifications

A centralized CloudWatch dashboard provides visibility into request volume, error rates, data transfer, alarm status, and endpoint availability.

## Key Features

### Cloud Infrastructure

- Private Amazon S3 origin with public access blocked.
- CloudFront global content delivery.
- Origin Access Control for secure origin access.
- ACM-managed wildcard TLS certificate.
- Custom domain managed through Cloudflare DNS.
- CloudFront Function for static website URL rewriting.
- S3 object versioning and server-side encryption.

### Infrastructure as Code

- AWS infrastructure provisioned and managed through Terraform.
- Dedicated remote state storage.
- Encrypted and versioned Terraform state.
- Native S3 state locking.
- Separate bootstrap configuration for state infrastructure.
- Infrastructure drift detection through Terraform plans.

### CI/CD and Security

- Automated production deployments through GitHub Actions.
- OIDC federation with temporary AWS credentials.
- No long-lived AWS access keys required by the deployment pipeline.
- IAM trust restricted to the authorized repository and production branch.
- Resource-scoped deployment permissions.
- Automated CloudFront cache invalidation.
- Post-deployment HTTP verification.
- SHA-pinned GitHub Actions dependencies.
- Nonpersistent checkout credentials.
- Controlled production deployment concurrency.
- Ten-minute deployment job timeout.
- Deployment role restricted from deleting S3 objects.

### Monitoring and Observability

- CloudWatch 4xx error rate alarm.
- CloudWatch 5xx error rate alarm.
- Route 53 HTTPS health checks at 30-second intervals.
- CloudWatch availability alarm.
- SNS email notifications for incidents and recovery.
- Centralized production monitoring dashboard.

### Cost Governance

- Terraform-managed $10 monthly AWS account budget.
- Actual spending notifications at 50%, 85%, and 100%.
- Forecasted spending notification at 100%.
- Sensitive notification recipients excluded from source control.
- Controlled cleanup of temporary infrastructure.

### Recovery and Resilience

- S3 object versioning for individual object recovery.
- Git-based application rollback strategy.
- Successful controlled S3 object recovery in five seconds.
- SHA-256 checksum and byte-level integrity verification.
- Verified cleanup of recovery test artifacts.
- Six documented operational runbooks.

The measured recovery duration applies to an individual
test object, not full application disaster recovery.

## Repository Structure

| Path | Purpose |
|---|---|
| `.github/workflows/deploy.yml` | Automated AWS deployment pipeline |
| `src/` | Astro application source code |
| `public/` | Public static assets |
| `terraform/` | Production infrastructure configuration |
| `terraform/bootstrap/` | Terraform backend infrastructure |
| `terraform/functions/` | CloudFront Function source code |
| `terraform/s3.tf` | Website storage configuration |
| `terraform/cloudfront.tf` | Content delivery configuration |
| `terraform/acm.tf` | Certificate management |
| `terraform/iam.tf` | Origin access permissions |
| `terraform/github-oidc.tf` | GitHub identity provider |
| `terraform/github-deploy-role.tf` | CI/CD IAM role and permissions |
| `terraform/backend.tf` | Remote state configuration |
| `terraform/monitoring.tf` | CloudWatch alarms and dashboard |
| `terraform/notifications.tf` | SNS notification infrastructure |
| `terraform/availability.tf` | Endpoint availability monitoring |
| `terraform/budgets.tf` | AWS cost governance configuration |
| `terraform/budgets-import.tf` | Declarative budget resource import |
| `docs/architecture.md` | Detailed infrastructure architecture |
| `docs/recovery-test.md` | Controlled recovery exercise report |
| `docs/runbooks/` | Operational procedures and incident response |

## Local Development

### Prerequisites

- Node.js 24 (recommended; matches the CI/CD environment)
- npm
- Git

### Installation

Clone the repository:

```bash
git clone https://github.com/ElijahDavids/cloud-portfolio.git
cd cloud-portfolio
```

Install dependencies:

```bash
npm ci
```

Start the development server:

```bash
npm run dev
```

Open `http://localhost:4321` in your browser.

### Production Build

Generate the production-ready static website:

```bash
npm run build
```

Preview the production build locally:

```bash
npm run preview
```

## Infrastructure Management

### Prerequisites

- Terraform 1.10 or later
- AWS CLI v2
- Authorized AWS credentials
- Access to the configured remote state backend

The production infrastructure uses an AWS CLI profile named `portfolio` with AWS IAM Identity Center authentication.

Authenticate:

```bash
aws sso login --profile portfolio
```

Initialize the Terraform working directory:

```bash
cd terraform
terraform init
```

Format and validate the configuration:

```bash
terraform fmt
terraform validate
```

Review proposed infrastructure changes:

```bash
terraform plan -lock-timeout=30s
```

Apply approved infrastructure changes:

```bash
terraform apply -lock-timeout=30s
```

Local variable values, state files, and saved Terraform plans are excluded from version control.

The backend configuration targets existing infrastructure in my AWS account. Independent deployments require their own backend, AWS credentials, domain configuration, and variable values.

## Production Deployment

The repository's `main` branch is used for production deployments.

Changes are developed on feature branches and merged through pull requests.

The GitHub Actions workflow performs the following operations:

1. Checks out the repository.
2. Configures the Node.js environment.
3. Installs dependencies using `npm ci`.
4. Builds the Astro application.
5. Authenticates to AWS through OIDC.
6. Verifies the assumed AWS identity.
7. Synchronizes static assets to Amazon S3.
8. Creates a CloudFront cache invalidation.
9. Waits for invalidation completion.
10. Verifies the production website responds successfully.

The deployment pipeline publishes application assets. Terraform infrastructure changes are reviewed and applied separately.

## Monitoring Strategy

| Monitor | Configuration |
|---|---|
| CloudFront 4xx errors | 10% threshold across two consecutive five-minute periods |
| CloudFront 5xx errors | 5% threshold across two consecutive five-minute periods |
| Website availability | Independent Route 53 HTTPS health checks |
| Notification delivery | Amazon SNS email subscription |
| Operational visibility | Centralized CloudWatch dashboard |

The availability monitor provides independent endpoint monitoring even when the website receives little or no visitor traffic.

## Engineering Challenges and Lessons Learned

### 1. Cross-Account CloudFront Domain Conflict

**Challenge:** The portfolio's custom domain remained associated with a CloudFront distribution tenant in another AWS account after the hosting migration began.

**Resolution:** Investigated DNS resolution, CloudFront domain conflicts, certificate validation, and domain ownership. Used a temporary CloudFront distribution tenant to recover the domain association before transferring it to the permanent production distribution.

Temporary recovery infrastructure was subsequently removed.

**Lesson:** Correct DNS configuration alone does not guarantee successful content delivery. CloudFront domain associations and ownership must also be considered.

### 2. GitHub OIDC Authentication Failure

**Challenge:** The initial GitHub Actions deployment failed because AWS rejected the federated role assumption.

**Resolution:** Investigated failed `AssumeRoleWithWebIdentity` events through AWS CloudTrail. Identified a mismatch between the configured IAM trust policy and the ID-qualified GitHub OIDC subject.

Updated the trust policy to match the observed subject while preserving repository and branch restrictions.

**Lesson:** Identity federation requires precise trust relationships. Authentication failures should be investigated using audit logs rather than resolved by unnecessarily expanding permissions.

### 3. Terraform Remote State Lock Conflict

**Challenge:** A Terraform operation encountered an existing S3 state lock, preventing subsequent infrastructure planning.

**Resolution:** Checked for active Terraform processes, identified the abandoned lock, and resolved the conflict before continuing infrastructure operations.

**Lesson:** State locking protects infrastructure consistency. Locking should not be bypassed simply to complete an operation.

### 4. Monitoring and Incident Simulation

**Challenge:** Establishing operational visibility and validating the incident notification pipeline.

**Resolution:** Implemented CloudWatch alarms, SNS notifications, and independent Route 53 health checks. Used a controlled alarm-state simulation and distributed endpoint checks to validate monitoring behavior.

**Lesson:** Deploying infrastructure is only part of cloud engineering. Operational visibility, alerting, and recovery validation are equally important.

### 5. Legacy Hosting Decommissioning

**Challenge:** Removing the original hosting platform without disrupting the production website.

**Resolution:** Verified CloudFront domain associations, DNS resolution, and production HTTP responses before disconnecting the legacy GitHub integration and removing the Vercel project.

**Lesson:** Infrastructure migrations should include dependency verification, controlled decommissioning, and post-migration validation.

## Validation and Testing

The project has been validated through:

- Successful production website HTTP responses.
- CloudFront cache and origin verification.
- Successful GitHub Actions deployments using OIDC.
- Terraform configuration validation.
- Terraform infrastructure drift checks.
- Distributed Route 53 health check observations.
- Controlled CloudWatch alarm simulation.
- Post-migration website availability checks.

A genuine production outage has not been intentionally introduced. Long-term availability and performance measurements are still being collected.

## Operational Documentation

### Architecture and Engineering Reports

- [Architecture Documentation](docs/architecture.md)
- [S3 Recovery Exercise Report](docs/recovery-test.md)

### Operational Runbooks

| Runbook | Purpose |
|---|---|
| [Production Deployment](docs/runbooks/deployment.md) | Application delivery and validation |
| [Application Rollback](docs/runbooks/rollback.md) | Recovery from faulty releases |
| [S3 Object Recovery](docs/runbooks/s3-recovery.md) | Version-based object restoration |
| [Incident Response](docs/runbooks/incident-response.md) | Incident investigation and mitigation |
| [Terraform Operations](docs/runbooks/terraform-operations.md) | Infrastructure and state management |
| [Cost Management](docs/runbooks/cost-management.md) | Budget monitoring and cost optimization |

## Engineering Results

| Capability | Result |
|---|---|
| AWS hosting migration | Successful |
| Cross-account domain recovery | Successful |
| OIDC-based deployment | Successful |
| Terraform remote state and locking | Implemented |
| Infrastructure drift validation | Passed at last verification |
| Monitoring and alerting | Implemented and exercised |
| Cost governance | Four budget notification thresholds |
| Controlled S3 object recovery | 5 seconds |
| Restored object integrity | SHA-256 and byte-level match |
| Operational runbooks | 6 documented procedures |

## Architectural Limitations

- The architecture uses a single-region S3 origin.
- Full application and regional disaster recovery have not been tested.
- Terraform infrastructure changes require manual execution.
- Obsolete S3 objects are not automatically removed during deployment.
- AWS Budgets provides notifications rather than a hard spending cap.
- Long-term uptime, latency, and quantified cost savings have not been established.

## Future Improvements

- Automated Terraform validation and planning.
- Automated security and dependency scanning.
- Application-level synthetic monitoring.
- S3 lifecycle and retention policy optimization.
- Automated application rollback.
- Formal recovery time and recovery point objectives.
- Independent backup and regional disaster recovery strategies.

These improvements are outside the current project scope.

## About Me

**Elijah Davids**

AWS Certified Cloud Practitioner | CompTIA Network+ Certified

Bachelor of Applied Science in Computing Technology & Software Development — Cloud Computing concentration, Valencia College (Expected May 2027).

Interested in cloud architecture, infrastructure engineering, networking, automation, and cloud operations.

**Portfolio:** https://portfolio.elijahdavids.com

**GitHub:** https://github.com/ElijahDavids

**LinkedIn:** https://www.linkedin.com/in/elijahdavids/

**Email:** contact@elijahdavids.com
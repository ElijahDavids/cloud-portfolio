# S3 Object Recovery — Engineering Test Report

## 1. Test Overview

| Property | Description |
|---|---|
| Test ID | DR-001 |
| Test date | December 16, 2026 |
| Cleanup date | December 19, 2026 |
| Environment | Production AWS account |
| Test scope | Isolated S3 object |
| Recovery mechanism | Amazon S3 versioning |
| Test result | PASS |
| Measured recovery duration | 5 seconds |

## 2. Objective

Validate the ability to recover an accidentally overwritten S3 object using native S3 versioning while preserving previous object versions and verifying restored data integrity.

## 3. Hypothesis

If S3 versioning is enabled, an overwritten object can be restored by copying a known-good previous version into a new current version.

The restored object's contents should be identical to the original object.

## 4. Test Environment

The exercise was performed within the production portfolio S3 bucket using an isolated test object under the `_recovery-test/` prefix.

No live application files were intentionally modified.

### Technologies Used

- Amazon S3
- S3 Object Versioning
- AWS CLI
- AWS IAM Identity Center
- SHA-256 checksums
- Shell-based execution timing
- Byte-level file comparison

## 5. Test Procedure

### Stage 1 — Establish Baseline

Create and upload an original test object containing known-good content.

Original content:

```text
Version 1 - Healthy deployment
```

Record the original object version ID.

### Stage 2 — Simulate Failure

Overwrite the same object with intentionally modified content.

Faulty content:

```text
Version 2 - Simulated faulty deployment
```

Verify that the faulty object becomes the current version while the original version remains available.

### Stage 3 — Execute Recovery

Identify the original object version and restore it using the S3 CopyObject operation.

The restoration creates a new current object version containing the original known-good content.

Previous object versions remain available.

### Stage 4 — Validate Integrity

Download the restored object and compare it against the original content.

Validation methods:

- SHA-256 checksum comparison.
- Byte-level comparison using the `cmp` utility.
- Verification of the restored object's current-version status.

### Stage 5 — Clean Up

Identify and permanently remove the three isolated test object versions.

Verify that no test object versions or delete markers remain under the recovery test prefix.

Confirm that the production website remains accessible.

## 6. Recovery Timeline

| Event | Timestamp (UTC) |
|---|---|
| Original object uploaded | December 16, 17:11:08 |
| Faulty object uploaded | December 16, 17:11:13 |
| Restored version created | December 16, 17:11:51 |
| Test artifact cleanup | December 19 |

The measured five-second recovery duration covers the restoration operation, downloading the restored object, and comparing its contents.

It excludes incident detection, investigation, version identification, and application-wide validation.

## 7. Test Results

| Test Case | Expected Result | Actual Result | Status |
|---|---|---|---|
| TC-01 | Original object uploaded | Original version created | PASS |
| TC-02 | Overwrite creates new version | Faulty version created | PASS |
| TC-03 | Original version remains available | Previous version retained | PASS |
| TC-04 | Known-good version can be restored | New current version created | PASS |
| TC-05 | Restored SHA-256 matches original | Checksums matched | PASS |
| TC-06 | Restored content matches original | Byte-level comparison successful | PASS |
| TC-07 | Test artifacts can be removed | All three versions removed | PASS |
| TC-08 | No residual test versions | No versions or delete markers detected | PASS |
| TC-09 | Production remains accessible after cleanup | HTTP 200 | PASS |

Overall result: 9 of 9 test cases passed.

## 8. Object Version Lifecycle

```mermaid
flowchart TD
    A["Version 1: Healthy object"] --> B["Version 2: Simulated faulty overwrite"]
    B --> C["Identify known-good Version 1"]
    C --> D["Copy Version 1 into a new current version"]
    D --> E["Version 3: Restored healthy object"]
    E --> F["Verify SHA-256 and byte-level equality"]
    F --> G["Controlled test artifact cleanup"]
```

## 9. Data Integrity Results

| Comparison | Result |
|---|---|
| Original vs. faulty object | Different content |
| Original vs. restored object | Identical content |
| Original vs. restored SHA-256 | Matching checksums |
| Byte-level comparison | Successful |

The results demonstrate that the restored object matched the original object at the byte level.

## 10. Recovery Performance

Measured object recovery duration: 5 seconds.

This measurement represents a single controlled recovery exercise and is not a guaranteed recovery time for future incidents.

The exercise demonstrated recovery of the original test object's content without observed data loss relative to the selected known-good version.

Formal application-level Recovery Time Objectives and Recovery Point Objectives have not been established or validated.

## 11. Engineering Findings

- S3 versioning retains previous object versions following an overwrite.
- A previous version can be restored without immediately deleting the faulty version.
- Restoring an object creates a new current version.
- SHA-256 checksums provide a mechanism for verifying data integrity.
- Byte-level comparison provides additional confirmation of successful restoration.
- Noncurrent versions require storage and retention management.
- Object-level recovery is distinct from application-level disaster recovery.

## 12. Test Limitations

The exercise did not validate:

- Complete application rollback.
- Simultaneous recovery of multiple application objects.
- CloudFront cache invalidation as part of the timed recovery.
- Terraform remote state restoration.
- Regional AWS service failure.
- Cross-account or cross-region backup recovery.
- Recovery following permanent deletion of all object versions.
- Continuous production availability throughout the entire exercise.

The test demonstrates object-level recoverability rather than comprehensive disaster recovery readiness.

## 13. Conclusion

The controlled recovery exercise successfully validated Amazon S3 versioning as an individual object recovery mechanism.

The original test content was restored in five seconds, with matching SHA-256 checksums and successful byte-level comparison.

All isolated test artifacts were subsequently removed, and production website availability was confirmed.

## 14. Related Documentation

- [Architecture Documentation](architecture.md)
- [S3 Object Recovery Runbook](runbooks/s3-recovery.md)
- [Application Rollback Runbook](runbooks/rollback.md)
- [Incident Response Runbook](runbooks/incident-response.md)
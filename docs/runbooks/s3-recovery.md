# S3 Object Recovery Runbook

## 1. Purpose

Restore individual Amazon S3 objects following accidental overwrites, corruption, or deletion using S3 versioning.

## 2. Prerequisites

- S3 versioning is enabled.
- A known-good object version exists.
- Authorized administrative AWS access is available.
- The affected bucket and object key have been identified.
- AWS CLI is installed and configured.

## 3. Authentication and Environment

Authenticate using AWS IAM Identity Center:

```bash
aws sso login --profile portfolio
```

Configure the target bucket and affected object:

```bash
BUCKET="elijahdavids-cloud-portfolio-prod"
OBJECT_KEY="<affected-object-key>"
```

Replace the placeholder with the exact affected object key.

## 4. Verify Bucket Versioning

```bash
aws s3api get-bucket-versioning \
  --bucket "$BUCKET" \
  --profile portfolio
```

Expected status: `Enabled`.

## 5. Identify the Known-Good Version

```bash
aws s3api list-object-versions \
  --bucket "$BUCKET" \
  --prefix "$OBJECT_KEY" \
  --profile portfolio \
  --output json
```

Review the object keys, version IDs, modification timestamps, current-version indicators, and delete markers.

Confirm the exact object key and identify the last known-good version before proceeding.

```bash
GOOD_VERSION="<known-good-version-id>"
```

## 6. Restore the Object

For URL-safe object keys and version IDs:

```bash
aws s3api copy-object \
  --bucket "$BUCKET" \
  --key "$OBJECT_KEY" \
  --copy-source "$BUCKET/$OBJECT_KEY?versionId=$GOOD_VERSION" \
  --profile portfolio
```

URL-encode the copy-source components when they contain special characters.

This operation creates a new current version containing the known-good content while preserving previous versions for investigation.

## 7. Verify Data Integrity

Create a temporary recovery directory:

```bash
RECOVERY_DIR=$(mktemp -d)
```

Download the known-good version:

```bash
aws s3api get-object \
  --bucket "$BUCKET" \
  --key "$OBJECT_KEY" \
  --version-id "$GOOD_VERSION" \
  --profile portfolio \
  "$RECOVERY_DIR/original"
```

Download the current restored version:

```bash
aws s3api get-object \
  --bucket "$BUCKET" \
  --key "$OBJECT_KEY" \
  --profile portfolio \
  "$RECOVERY_DIR/restored"
```

Compare SHA-256 checksums:

```bash
shasum -a 256 \
  "$RECOVERY_DIR/original" \
  "$RECOVERY_DIR/restored"
```

Verify byte-level equality:

```bash
cmp "$RECOVERY_DIR/original" "$RECOVERY_DIR/restored"
```

Matching hashes and a successful comparison confirm that the restored object contains the same data as the known-good version.

## 8. CloudFront Cache Invalidation

If the restored object is served through CloudFront, invalidate the affected viewer-facing paths.

For a complete cache refresh:

```bash
aws cloudfront create-invalidation \
  --distribution-id E3M2H6CYAA3QPY \
  --paths "/*" \
  --profile portfolio
```

Wait for the invalidation to complete before validating the restored content through the production website.

Prefer targeted invalidations when the affected viewer paths are known.

## 9. Recovery Validation

- Confirm the restored version is current.
- Confirm SHA-256 checksums match.
- Confirm byte-level equality.
- Verify the affected production resource is accessible.
- Verify application functionality where applicable.
- Confirm no unexpected monitoring alarms are active.

## 10. Controlled Recovery Exercise

A controlled recovery exercise was performed on December 16, 2026, using an isolated test object within the production S3 bucket.

| Test | Result |
|---|---|
| Original object creation | Passed |
| Simulated accidental overwrite | Passed |
| Previous version retention | Passed |
| Known-good version restoration | Passed |
| SHA-256 integrity verification | Passed |
| Byte-level content comparison | Passed |
| Measured object recovery time | 5 seconds |
| Test artifact cleanup | Passed |
| Post-cleanup production availability | HTTP 200 |

All three test object versions were permanently removed on December 19, 2026. No remaining test versions or delete markers were detected.

## 11. Security Considerations

- Recovery operations require appropriately authorized administrative access.
- The automated deployment role does not have S3 object deletion permissions.
- Permanent version deletion must be restricted to explicitly identified objects and version IDs.
- Previous versions should be preserved during incident investigations.
- Production recovery must be validated before declaring an incident resolved.

## 12. Known Limitations

- S3 versioning protects individual objects, not atomic snapshots of the entire application.
- Permanently deleted object versions cannot be recovered through versioning alone.
- Versioning does not provide independent cross-account or cross-region backups.
- Noncurrent object versions incur storage costs.
- The measured five-second recovery applies only to the controlled object recovery exercise.
- Full application and regional disaster recovery have not been validated.

## 13. Related Runbooks

- [Production Deployment](deployment.md)
- [Application Rollback](rollback.md)
- [Incident Response](incident-response.md)
- [Cost Management](cost-management.md)
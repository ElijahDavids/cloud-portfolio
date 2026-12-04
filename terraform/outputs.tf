output "bucket_name" {
  description = "Portfolio S3 bucket name"
  value       = aws_s3_bucket.portfolio.id
}

output "bucket_arn" {
  description = "Portfolio S3 bucket ARN"
  value       = aws_s3_bucket.portfolio.arn
}

output "bucket_regional_domain_name" {
  description = "Regional domain for CloudFront origin"
  value       = aws_s3_bucket.portfolio.bucket_regional_domain_name
}
output "cloudfront_domain_name" {
  description = "CloudFront distribution domain"
  value       = aws_cloudfront_distribution.portfolio.domain_name
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID"
  value       = aws_cloudfront_distribution.portfolio.id
}

output "acm_certificate_arn" {
  description = "Portfolio ACM certificate ARN"
  value       = aws_acm_certificate.portfolio.arn
}

output "acm_validation_records" {
  description = "DNS records required for certificate validation"
  value       = aws_acm_certificate.portfolio.domain_validation_options
}
output "github_deploy_role_arn" {
  description = "IAM role ARN for GitHub Actions deployments"
  value       = aws_iam_role.github_deploy.arn
}
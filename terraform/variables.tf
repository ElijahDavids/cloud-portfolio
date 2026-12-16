variable "bucket_name" {
  description = "Globally unique name for the portfolio S3 bucket"
  type        = string
}
variable "domain_name" {
  description = "Custom domain for the portfolio website"
  type        = string
}
variable "certificate_domain_name" {
  description = "Domain name covered by the ACM certificate"
  type        = string
}
variable "budget_alert_emails" {
  description = "Email recipients for AWS budget notifications"
  type        = list(string)
  sensitive   = true
}
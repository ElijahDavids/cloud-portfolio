resource "aws_sns_topic" "portfolio_alerts" {
  name = "portfolio-production-alerts"
}

variable "alert_email" {
  description = "Email address for production alerts"
  type        = string
  sensitive   = true
}

resource "aws_sns_topic_subscription" "email_alerts" {
  topic_arn = aws_sns_topic.portfolio_alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}
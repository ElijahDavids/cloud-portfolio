# __generated__ by Terraform
# Please review these resources and move them into your main configuration files.

# __generated__ by Terraform
resource "aws_budgets_budget" "personal" {
  account_id        = "015989640671"
  billing_view_arn  = "arn:aws:billing::015989640671:billingview/primary"
  budget_type       = "COST"
  limit_amount      = "10.0"
  limit_unit        = "USD"
  metrics           = ["UnblendedCost"]
  name              = "Personal-AWS-Monthly-Budget"
  tags              = {}
  time_period_end   = "2087-06-15_00:00"
  time_period_start = "2026-12-01_00:00"
  time_unit         = "MONTHLY"
  filter_expression {
    not {
      dimensions {
        key    = "RECORD_TYPE"
        values = ["Credit", "Refund"]
      }
    }
  }
  notification {
    comparison_operator        = "GREATER_THAN"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = var.budget_alert_emails
    subscriber_sns_topic_arns  = []
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
  }
  notification {
    comparison_operator        = "GREATER_THAN"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = var.budget_alert_emails
    subscriber_sns_topic_arns  = []
    threshold                  = 85
    threshold_type             = "PERCENTAGE"
  }
  notification {
    comparison_operator        = "GREATER_THAN"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = var.budget_alert_emails
    subscriber_sns_topic_arns  = []
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
  }
  notification {
    comparison_operator        = "GREATER_THAN"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = var.budget_alert_emails
    threshold                  = 50
    threshold_type             = "PERCENTAGE"
  }
}

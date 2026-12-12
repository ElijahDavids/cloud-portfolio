
resource "aws_cloudwatch_metric_alarm" "cloudfront_5xx" {
  alarm_name          = "portfolio-production-5xx-errors"
  alarm_description   = "Elevated CloudFront server error rate"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  metric_name         = "5xxErrorRate"
  namespace           = "AWS/CloudFront"
  period              = 300
  statistic           = "Average"
  threshold           = 5
  treat_missing_data  = "notBreaching"

  dimensions = {
    DistributionId = aws_cloudfront_distribution.portfolio.id
    Region         = "Global"
  }

  alarm_actions = [aws_sns_topic.portfolio_alerts.arn]
  ok_actions    = [aws_sns_topic.portfolio_alerts.arn]
}

resource "aws_cloudwatch_metric_alarm" "cloudfront_4xx" {
  alarm_name          = "portfolio-production-4xx-errors"
  alarm_description   = "Elevated CloudFront client error rate"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  metric_name         = "4xxErrorRate"
  namespace           = "AWS/CloudFront"
  period              = 300
  statistic           = "Average"
  threshold           = 10
  treat_missing_data  = "notBreaching"

  dimensions = {
    DistributionId = aws_cloudfront_distribution.portfolio.id
    Region         = "Global"
  }

  alarm_actions = [aws_sns_topic.portfolio_alerts.arn]
  ok_actions    = [aws_sns_topic.portfolio_alerts.arn]
}

resource "aws_cloudwatch_dashboard" "portfolio" {
  dashboard_name = "portfolio-production"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "CloudFront Requests"
          region = "us-east-1"
          view   = "timeSeries"
          period = 300
          stat   = "Sum"

          metrics = [
            ["AWS/CloudFront", "Requests",
              "DistributionId",
              aws_cloudfront_distribution.portfolio.id,
            "Region", "Global"]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "CloudFront Error Rates"
          region = "us-east-1"
          view   = "timeSeries"
          period = 300
          stat   = "Average"

          metrics = [
            ["AWS/CloudFront", "4xxErrorRate",
              "DistributionId",
              aws_cloudfront_distribution.portfolio.id,
            "Region", "Global"],
            ["AWS/CloudFront", "5xxErrorRate",
              "DistributionId",
              aws_cloudfront_distribution.portfolio.id,
            "Region", "Global"]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6

        properties = {
          title  = "Data Transfer"
          region = "us-east-1"
          view   = "timeSeries"
          period = 300
          stat   = "Sum"

          metrics = [
            ["AWS/CloudFront", "BytesDownloaded",
              "DistributionId",
              aws_cloudfront_distribution.portfolio.id,
            "Region", "Global"]
          ]
        }
      },
      {
        type   = "alarm"
        x      = 12
        y      = 6
        width  = 12
        height = 6

        properties = {
          title = "Production Alarm Status"

          alarms = [
            aws_cloudwatch_metric_alarm.cloudfront_4xx.arn,
            aws_cloudwatch_metric_alarm.cloudfront_5xx.arn,
            aws_cloudwatch_metric_alarm.availability.arn
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 12
        width  = 24
        height = 6

        properties = {
          title  = "Production Website Availability"
          region = "us-east-1"
          view   = "timeSeries"
          period = 60
          stat   = "Minimum"

          metrics = [
            ["AWS/Route53", "HealthCheckStatus",
              "HealthCheckId",
            aws_route53_health_check.portfolio.id]
          ]

          yAxis = {
            left = {
              min = 0
              max = 1
            }
          }
        }
      }
    ]
  })
}

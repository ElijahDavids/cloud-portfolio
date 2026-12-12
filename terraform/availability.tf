resource "aws_route53_health_check" "portfolio" {
  fqdn              = "portfolio.elijahdavids.com"
  port              = 443
  type              = "HTTPS"
  resource_path     = "/"
  failure_threshold = 3
  request_interval  = 30
  enable_sni        = true

  tags = {
    Name = "portfolio-production-availability"
  }
}

resource "aws_cloudwatch_metric_alarm" "availability" {
  alarm_name          = "portfolio-production-unavailable"
  alarm_description   = "Production website availability check failed"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  metric_name         = "HealthCheckStatus"
  namespace           = "AWS/Route53"
  period              = 60
  statistic           = "Minimum"
  threshold           = 1
  treat_missing_data  = "breaching"

  dimensions = {
    HealthCheckId = aws_route53_health_check.portfolio.id
  }

  alarm_actions = [aws_sns_topic.portfolio_alerts.arn]
  ok_actions    = [aws_sns_topic.portfolio_alerts.arn]
}
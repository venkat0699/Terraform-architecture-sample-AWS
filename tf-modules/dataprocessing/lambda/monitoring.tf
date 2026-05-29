data "aws_caller_identity" "current" {}

# Create SNS Topic for CloudWatch Alarms
resource "aws_sns_topic" "alarm_topic" {
  name = "${var.env}-${var.project}-${var.shortened_region}-lambda-alerts"
}

# Subscribe an email address to the SNS topic
resource "aws_sns_topic_subscription" "email_subscription" {
  topic_arn = aws_sns_topic.alarm_topic.arn
  protocol  = "email"
  endpoint  = var.alarm_email
}
locals {
    account_id = data.aws_caller_identity.current
    thresholds = {
        critical_lambda_errors_threshold      = min(max(var.critical_lambda_errors_threshold, 0), 100)
        critical_lambda_throttles_threshold   = min(max(var.critical_lambda_throttles_threshold, 0), 100)
        critical_lambda_duration_threshold    = min(max(var.critical_lambda_duration_threshold, 0), 10000)
        critical_lambda_concurrency_threshold = min(max(var.critical_lambda_concurrency_threshold, 0), 100)
    }
}

module "critical_lambda_errors" {
  
  for_each = aws_lambda_function.lambda_function
  source              = "../../common/cloudwatch"
  alarm_name          = "${var.env}-${var.project}-${var.shortened_region}-lambda-critical-alert-errors"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.lambda_errors_evaluation_periods
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = var.lambda_errors_period
  statistic           = "Sum"
  threshold           = local.thresholds["critical_lambda_errors_threshold"]
  alarm_description   = "${var.env}-${var.project} - Lambda function ${each.key} is encountering errors"
  ok_actions          = [aws_sns_topic.alarm_topic.arn]
  actions_enabled     = var.actions_enabled
  alarm_actions       = [aws_sns_topic.alarm_topic.arn]
  treat_missing_data  = var.treat_missing_data
  dimensions          = {FunctionName = each.key}
  tags                = var.common_tags
}

module "critical_lambda_throttles" {

  for_each = aws_lambda_function.lambda_function
  source              = "../../common/cloudwatch"
  alarm_name          = "${var.env}-${var.project}-${var.shortened_region}-lambda-critical-alert-throttles"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.lambda_throttles_evaluation_periods
  metric_name         = "Throttles"
  namespace           = "AWS/Lambda"
  period              = var.lambda_throttles_period
  statistic           = "Sum"
  threshold           = local.thresholds["critical_lambda_throttles_threshold"]
  alarm_description   = "${var.env}-${var.project} - Lambda function ${each.key} is encountering errors"
  ok_actions          = [aws_sns_topic.alarm_topic.arn]
  actions_enabled     = var.actions_enabled
  alarm_actions       = [aws_sns_topic.alarm_topic.arn]
  treat_missing_data  = var.treat_missing_data
  dimensions          = {FunctionName = each.key}
  tags                = var.common_tags
}

module "critical_lambda_duration" {

  for_each = aws_lambda_function.lambda_function
  source              = "../../common/cloudwatch"
  alarm_name          = "${var.env}-${var.project}-${var.shortened_region}-lambda-critical-alert-duration"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.lambda_duration_evaluation_periods
  metric_name         = "Duration"
  namespace           = "AWS/Lambda"
  period              = var.lambda_duration_period
  statistic           = "Average"
  threshold           = local.thresholds["critical_lambda_duration_threshold"]
  alarm_description   = "${var.env}-${var.project} - Lambda function ${each.key} is encountering errors"
  ok_actions          = [aws_sns_topic.alarm_topic.arn]
  actions_enabled     = var.actions_enabled
  alarm_actions       = [aws_sns_topic.alarm_topic.arn]
  treat_missing_data  = var.treat_missing_data
  dimensions          = {FunctionName = each.key}
  tags                = var.common_tags
}

module "critical_lambda_concurrency" {

  for_each = aws_lambda_function.lambda_function
  source              = "../../common/cloudwatch"
  alarm_name          = "${var.env}-${var.project}-${var.shortened_region}-lambda-critical-alert-concurrency"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.lambda_concurrency_evaluation_periods
  metric_name         = "ConcurrentExecutions"
  namespace           = "AWS/Lambda"
  period              = var.lambda_concurrency_period
  statistic           = "Maximum"
  threshold           = local.thresholds["critical_lambda_concurrency_threshold"]
  alarm_description   = "${var.env}-${var.project} - Lambda function ${each.key} is encountering errors"
  ok_actions          = [aws_sns_topic.alarm_topic.arn]
  actions_enabled     = var.actions_enabled
  alarm_actions       = [aws_sns_topic.alarm_topic.arn]
  treat_missing_data  = var.treat_missing_data
  dimensions          = {FunctionName = each.key}
  tags                = var.common_tags
}

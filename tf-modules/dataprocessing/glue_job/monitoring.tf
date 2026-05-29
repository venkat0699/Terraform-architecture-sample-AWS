data "aws_caller_identity" "current" {}

# Create SNS Topic for CloudWatch Alarms
resource "aws_sns_topic" "alarm_topic" {
  name = "${var.env}-${var.project}-${var.shortened_region}-gluejob-alerts"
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
        critical_failed_tasks = min(max(var.critical_failed_tasks_threshold, 0), 100)
        critical_job_errors   = min(max(var.critical_job_errors_threshold, 0), 100)
        critical_job_runtime  = min(max(var.critical_job_runtime_threshold, 0), 3600)
        critical_dpu_usage    = min(max(var.critical_dpu_usage_threshold, 0), 100)
        critical_dpu_seconds  = min(max(var.critical_dpu_seconds_threshold, 0), 10000)
    }
}

# Alarm: Glue Failed Tasks
module "glue_failed_tasks_alarm" {
  for_each = { for job in var.glue_jobs : job.name => job }

  source              = "../../common/cloudwatch"
  alarm_name          = "${each.key}-failed-tasks"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.failed_tasks_evaluation_periods
  metric_name         = "FailedTasks"
  namespace           = "AWS/Glue"
  period              = var.failed_tasks_period
  statistic           = "Sum"
  threshold           = local.thresholds["critical_failed_tasks"]
  alarm_description   = "${var.env}-${var.project} - Glue Job ${each.key} has too many failed tasks"
  ok_actions          = [aws_sns_topic.alarm_topic.arn]
  actions_enabled     = var.actions_enabled
  alarm_actions       = [aws_sns_topic.alarm_topic.arn]
  treat_missing_data  = var.treat_missing_data
  dimensions          = { JobName = each.key }
  tags                = var.common_tags
}

# Alarm: Glue Job Errors
module "glue_job_errors_alarm" {
  for_each = { for job in var.glue_jobs : job.name => job }

  source              = "../../common/cloudwatch"
  alarm_name          = "${each.key}-job-errors"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.job_errors_evaluation_periods
  metric_name         = "Glue.JobErrors"
  namespace           = "AWS/Glue"
  period              = var.job_errors_period
  statistic           = "Sum"
  threshold           = local.thresholds["critical_job_errors"]
  alarm_description   = "${var.project} - Glue Job ${each.key} encountered too many errors"
  ok_actions          = [aws_sns_topic.alarm_topic.arn]
  actions_enabled     = var.actions_enabled
  alarm_actions       = [aws_sns_topic.alarm_topic.arn]
  treat_missing_data  = var.treat_missing_data
  dimensions          = { JobName = each.key }
  tags                = var.common_tags
}

# Alarm: Long Running Glue Jobs
module "glue_long_running_jobs_alarm" {
  for_each = { for job in var.glue_jobs : job.name => job }

  source              = "../../common/cloudwatch"
  alarm_name          = "${each.key}-long-running-jobs"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.job_runtime_evaluation_periods
  metric_name         = "Glue.JobRunTime"
  namespace           = "AWS/Glue"
  period              = var.job_runtime_period
  statistic           = "Average"
  threshold           = local.thresholds["critical_job_runtime"]
  alarm_description   = "${var.project} - Glue Job ${each.key} is running longer than expected"
  ok_actions          = [aws_sns_topic.alarm_topic.arn]
  actions_enabled     = var.actions_enabled
  alarm_actions       = [aws_sns_topic.alarm_topic.arn]
  treat_missing_data  = var.treat_missing_data
  dimensions          = { JobName = each.key }
  tags                = var.common_tags
}

# Alarm: High DPU Usage
module "glue_dpu_usage_alarm" {
  for_each = { for job in var.glue_jobs : job.name => job }

  source              = "../../common/cloudwatch"
  alarm_name          = "${each.key}-dpu-usage"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.dpu_usage_evaluation_periods
  metric_name         = "MaxCapacityUsage"
  namespace           = "AWS/Glue"
  period              = var.dpu_usage_period
  statistic           = "Average"
  threshold           = local.thresholds["critical_dpu_usage"]
  alarm_description   = "${var.project} - Glue Job ${each.key} DPU usage is too high"
  ok_actions          = [aws_sns_topic.alarm_topic.arn]
  actions_enabled     = var.actions_enabled
  alarm_actions       = [aws_sns_topic.alarm_topic.arn]
  treat_missing_data  = var.treat_missing_data
  dimensions          = { JobName = each.key }
  tags                = var.common_tags
}

# Alarm: High DPU Seconds Usage
module "glue_dpu_seconds_alarm" {
  for_each = { for job in var.glue_jobs : job.name => job }

  source              = "../../common/cloudwatch"
  alarm_name          = "${each.key}-dpu-seconds"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.dpu_seconds_evaluation_periods
  metric_name         = "Glue.DPUSeconds"
  namespace           = "AWS/Glue"
  period              = var.dpu_seconds_period
  statistic           = "Sum"
  threshold           = local.thresholds["critical_dpu_seconds"]
  alarm_description   = "${var.project} - Glue Job ${each.key} is consuming too many DPU seconds"
  ok_actions          = [aws_sns_topic.alarm_topic.arn]
  actions_enabled     = var.actions_enabled
  alarm_actions       = [aws_sns_topic.alarm_topic.arn]
  treat_missing_data  = var.treat_missing_data
  dimensions          = { JobName = each.key }
  tags                = var.common_tags
}

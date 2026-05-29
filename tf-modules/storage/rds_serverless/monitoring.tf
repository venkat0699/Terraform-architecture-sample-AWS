data "aws_caller_identity" "current" {}

# Create SNS Topic for CloudWatch Alarms
resource "aws_sns_topic" "alarm_topic" {
  name = "${var.env}-${var.project}-${var.shortend_region}-rds-alerts"
}

# Subscribe an email address to the SNS topic
resource "aws_sns_topic_subscription" "email_subscription" {
  topic_arn = aws_sns_topic.alarm_topic.arn
  protocol  = "email"
  endpoint  = var.alarm_email
}

locals {
    account_id = data.aws_caller_identity.current
    cluster_id = "${local.cluster_name}-aurora-serverless-cluster"
    thresholds = {
        critical_cpu_consumedthreshold     = min(max(var.critical_cpu_consumedthreshold, 0), 100)
        critical_memory_consumedthreshold  = min(max(var.critical_memory_consumedthreshold, 0), 100)
        critical_db_connections_threshold  = min(max(var.critical_db_connections_threshold, 0), 100)
    }
}

module "critical_cpu_consumedthreshold" {
  source = "../../common/cloudwatch"
  alarm_name          = "${var.env}-${var.project}-${var.shortend_region}-rds-critical-alert-cpu-consumed-high"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.cpu_evaluation_periods
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = var.cpu_period
  statistic           = "Average"
  threshold           = local.thresholds["critical_cpu_consumedthreshold"]
  alarm_description   = "${var.env}-${var.project} - CPU Utilization is High"
  ok_actions          = [aws_sns_topic.alarm_topic.arn]
  actions_enabled     = var.actions_enabled
  alarm_actions       = [aws_sns_topic.alarm_topic.arn]
  treat_missing_data  = var.treat_missing_data
  dimensions          = {DBClusterIdentifier = local.cluster_id}
  tags                = var.common_tags
}

module "critical_memory_consumedthreshold" {
  source = "../../common/cloudwatch"
  alarm_name          = "${var.env}-${var.project}-${var.shortend_region}-rds-critical-alert-memory-consumed-high"
  comparison_operator = "LessThanOrEqualToThreshold"
  evaluation_periods  = var.memory_evaluation_periods
  metric_name         = "FreeableMemory"
  namespace           = "AWS/RDS"
  period              = var.memory_period
  statistic           = "Average"
  threshold           = local.thresholds["critical_memory_consumedthreshold"]
  alarm_description   = "${var.env}-${var.project} - Memory Utilization is High"
  ok_actions          = [aws_sns_topic.alarm_topic.arn]
  actions_enabled     = var.actions_enabled
  alarm_actions       = [aws_sns_topic.alarm_topic.arn]
  treat_missing_data  = var.treat_missing_data
  dimensions          = {DBClusterIdentifier = local.cluster_id}
  tags                = var.common_tags
}

module "critical_db_connections_threshold" {
  source = "../../common/cloudwatch"
  alarm_name          = "${var.env}-${var.project}-${var.shortend_region}-rds-critical-alert-db-connections-high"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.dbconnections_evaluation_periods
  metric_name         = "DatabaseConnections"
  namespace           = "AWS/RDS"
  period              = var.dbconnections_period
  statistic           = "Average"
  threshold           = local.thresholds["critical_db_connections_threshold"]
  alarm_description   = "${var.env}-${var.project} - DB Connections are High"
  ok_actions          = [aws_sns_topic.alarm_topic.arn]
  actions_enabled     = var.actions_enabled
  alarm_actions       = [aws_sns_topic.alarm_topic.arn]
  treat_missing_data  = var.treat_missing_data
  dimensions          = {DBClusterIdentifier = local.cluster_id}
  tags                = var.common_tags
}

resource "aws_cloudwatch_log_group" "rds_log_group" {
  name              = "/aws/rds/cluster/${local.cluster_id}"
  retention_in_days = var.log_retention_days

  tags = merge(
    var.common_tags
  )
}

# resource "aws_cloudwatch_log_group" "rds_slow_query_log_group" {
#   name              = "/aws/rds/cluster/${local.cluster_id}/slowquery"
#   retention_in_days = var.log_retention_days

#   tags = merge(
#     var.common_tags
#   )
# }

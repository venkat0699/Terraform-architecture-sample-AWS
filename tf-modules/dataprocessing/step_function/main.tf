resource "aws_cloudwatch_log_group" "step_function_logs" {
  name = "/aws/vendedlogs/states/${var.state_machine_name}"
  retention_in_days = 7  # Adjust as needed

  tags = merge(var.common_tags)
}

resource "aws_sfn_state_machine" "state_machine" {
  name       = var.state_machine_name
  role_arn   = var.role_arn

  tags = merge(
    var.common_tags
  )

  definition = var.state_machine_definition

  # Logging Configuration for Step Functions
  logging_configuration {
    level             = "ALL" # Options: OFF | ERROR | ALL
    include_execution_data = true
    log_destination   = "${aws_cloudwatch_log_group.step_function_logs.arn}:*"
  }
}

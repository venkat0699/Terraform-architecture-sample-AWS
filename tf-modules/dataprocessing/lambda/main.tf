# Lambda Functions
resource "aws_lambda_function" "lambda_function" {
  for_each      = toset(var.lambda_function_names)
  function_name = "${var.env}-${var.project}-${var.shortened_region}-${each.value}_lambda_function"
  s3_bucket     = var.s3_bucket
  s3_key        = "${each.value}/${each.value}.zip"
  handler       = "lambda_function.lambda_handler"
  runtime       = "python3.11"
  #layers        = [aws_lambda_layer_version.lambda_layer[each.key].arn]

  environment {
    variables = var.environment_variables
  }

   # Conditionally add VPC configuration
  dynamic "vpc_config" {
    for_each = var.enable_vpc && length(var.subnet_ids) > 0 && length(var.security_group_ids) > 0 ? [1] : []
    content {
      subnet_ids         = var.subnet_ids
      security_group_ids = var.security_group_ids
    }
   }

  role = var.lambda_role
  tags = merge(
    var.common_tags,
    tomap({
      "Name"       = "${var.env}-${each.value}"
      "AWSService" = "Lambda"
    })
  )
}

# CloudWatch Log Group for Lambda Functions
resource "aws_cloudwatch_log_group" "lambda_log_group" {
  for_each = aws_lambda_function.lambda_function
  name     = "/aws/lambda/${each.value.function_name}"
  retention_in_days = var.log_retention_days
}
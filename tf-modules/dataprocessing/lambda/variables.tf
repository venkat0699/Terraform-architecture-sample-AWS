# Environment Prefix for Lambda Functions
variable "env"{
  description = "The environment prefix for the Lambda functions (e.g., dev, staging, prod)"
  type        = string
}

# List of Lambda Function Names
variable "lambda_function_names" {
  description = "List of Lambda function names"
  type        = list(string)
}

# AWS Region
variable "region" {
  description = "AWS region for resource deployment"
  type        = string
}

# S3 Bucket for Lambda Code and Layers
variable "s3_bucket" {
  description = "S3 bucket where Lambda function code and layers are stored"
  type        = string
}

# S3 Key for Lambda Layer Code
# variable "s3_key_layer" {
#   description = "S3 key for Lambda layer code"
#   type        = string
# }

variable "shortened_region" {
  description = "AWS region for resource deployment"
  type        = string
}

# Environment Variables for Lambda Functions
variable "environment_variables" {
  description = "Map of environment variables for the Lambda functions"
  type        = map(string)
  default     = {
    API_KEY  = ""              # API Key (to be set per environment)
    BASE_URL = ""              # Base URL for API calls
    REGION   = ""     # Execution region for the Lambda function
  }
}
variable "common_tags" {}

variable "enable_vpc" {
  description = "Flag to enable VPC configuration for Lambda"
  type        = bool
  default     = false
}

variable "subnet_ids" {
  description = "List of subnet IDs to attach the Lambda function to"
  type        = list(string)
  default     = []
}

variable "security_group_ids" {
  description = "List of security group IDs to assign to the Lambda function"
  type        = list(string)
  default     = []
}

variable "lambda_role" {
  type = string
}

variable "project" {
  type = string
}

#########################################

# variable "lambda_function_name" {
#   description = "The name of the Lambda function to monitor"
#   type        = string
# }

variable "critical_lambda_errors_threshold" {
  default = "5"
}

variable "critical_lambda_throttles_threshold" {
  default = "1"
}

variable "critical_lambda_duration_threshold" {
  default = "5000"
}

variable "critical_lambda_concurrency_threshold" {
  default = "100"
}

variable "lambda_errors_evaluation_periods" {
  default = 1
}

variable "lambda_errors_period" {
  default = 300
}

variable "lambda_throttles_evaluation_periods" {
  default = 1
}

variable "lambda_throttles_period" {
  default = 300
}

variable "lambda_duration_evaluation_periods" {
  default = 1
}

variable "lambda_duration_period" {
  default = 300
}

variable "lambda_concurrency_evaluation_periods" {
  default = 1
}

variable "lambda_concurrency_period" {
  default = 300
}


variable "ok_actions" {
  default = []
}

variable "actions_enabled" {
  default = "true"
}

variable "alarm_actions" {
  default = []
}

variable "treat_missing_data" {
  default = "notBreaching"
}

# New variable for SNS email subscription
variable "alarm_email" {
  description = "Email address to receive alarm notifications"
  type        = string
}

# Log Group variables
variable "log_retention_days" {
  description = "Retention period for RDS logs in CloudWatch"
  default     = 7
}
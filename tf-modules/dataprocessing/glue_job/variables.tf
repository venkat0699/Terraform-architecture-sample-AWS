variable "glue_jobs" {
  description = "List of Glue job configurations"
  type = list(object({
    name              = string
    script_s3_key     = string
    max_retries       = number
    max_capacity      = number
    glue_version      = string
    max_concurrent    = number
    bookmark_option   = string
    temp_dir_s3_path  = string
    python_version    = string
    job_language      = string
    # glue_connection_name = string
    # glue_jdbc_url = string
    # glue_secret_id = string
    # glue_jdbc_ssl = bool
    # glue_availability_zone = string

  }))
}

variable "role_arn" {
  description = "IAM Role ARN for Glue job execution"
  type        = string
}

variable "common_tags" {
    type = map(any)
}

variable "glue_connection_name" {
  description = "Name of the AWS Glue connection"
  type        = string
}

variable "glue_jdbc_url" {
  description = "JDBC connection URL for the Glue connection"
  type        = string
}

variable "glue_secret_id" {
  description = "Secrets Manager ARN for RDS credentials"
  type        = string
}

variable "glue_jdbc_ssl" {
  description = "Enable SSL for JDBC connection"
  type        = bool
  default     = false
}

variable "glue_availability_zone" {
  description = "Availability Zone for Glue connection"
  type        = string
}

variable "glue_security_group_ids" {
  description = "List of security group IDs for Glue"
  type        = list(string)
}

variable "glue_subnet_id" {
  description = "Subnet ID for Glue connection"
  type        = string
}


#####################################

variable "project" { 
    type = string 
}

# variable "glue_job_name" {
#   type        = string
#   description = "The name of the AWS Glue job"
# }

variable "critical_failed_tasks_threshold" {
  default = 10
}

variable "critical_job_errors_threshold" {
  default = 5
}

variable "critical_job_runtime_threshold" {
  default = 3600 # 1 hour
}

variable "critical_dpu_usage_threshold" {
  default = 50 # Max Capacity Usage %
}

variable "critical_dpu_seconds_threshold" {
  default = 10000
}

variable "failed_tasks_evaluation_periods" {
  default = 1
}

variable "failed_tasks_period" {
  default = 300
}

variable "job_errors_evaluation_periods" {
  default = 1
}

variable "job_errors_period" {
  default = 300
}

variable "job_runtime_evaluation_periods" {
  default = 1
}

variable "job_runtime_period" {
  default = 300
}

variable "dpu_usage_evaluation_periods" {
  default = 1
}

variable "dpu_usage_period" {
  default = 300
}

variable "dpu_seconds_evaluation_periods" {
  default = 1
}

variable "dpu_seconds_period" {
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
# variable "log_retention_days" {
#   description = "Retention period for RDS logs in CloudWatch"
#   default     = 7
# }

variable "env"{
  description = "The environment prefix for the Lambda functions (e.g., dev, staging, prod)"
  type        = string
}

variable "shortened_region" {
  description = "AWS region for resource deployment"
  type        = string
}
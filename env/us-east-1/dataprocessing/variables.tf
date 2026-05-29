###############################################################################
# Environment
###############################################################################
variable "region" {
  type = string
}

variable "env" {
  type = string
}
variable "project" {
  type = string
}
variable "aws_account_id" {
  type = string
}
variable "application" {
  type = string
}
variable "shortend_region" {
  type = string
}
variable "vpc_cidr" {
  type = string
}
variable "customer" {
  type = string
}

variable "rds_database_name" {
  type = string
}
variable "rds_database_port" {
  type = string
}

variable "alarm_email"{
    type = string
}

# Define variables for the remote state configuration
variable "remote_network_state_bucket" {
  description = "The S3 bucket storing the Terraform state"
  type        = string
}

variable "remote_network_state_key" {
  description = "The key/path to the Terraform state file in the S3 bucket"
  type        = string
}

variable "remote_network_state_region" {
  description = "The region of the S3 bucket"
  type        = string
}

# Define variables for the remote state configuration
variable "remote_storage_state_bucket" {
  description = "The S3 bucket storing the Terraform state"
  type        = string
}

variable "remote_storage_state_key" {
  description = "The key/path to the Terraform state file in the S3 bucket"
  type        = string
}

variable "remote_storage_state_region" {
  description = "The region of the S3 bucket"
  type        = string
}

# Define variables for the remote state configuration
variable "remote_serverless_state_bucket" {
  description = "The S3 bucket storing the Terraform state"
  type        = string
}

variable "remote_serverless_state_key" {
  description = "The key/path to the Terraform state file in the S3 bucket"
  type        = string
}

variable "remote_serverless_state_region" {
  description = "The region of the S3 bucket"
  type        = string
}
# variable "glue_subnet_id" {
#   type        = string
# }

# variable "glue_jobs" {
#   description = "List of Glue jobs with their names and ARNs"
#   type = list(object({
#     name = string
#     arn  = string
#   }))
# }

# variable "lambda_function_arn" {
#     type = string
# }

# variable "region" {
#     type = string
# }
# variable "aws_account_id" {
#     type = string
# }
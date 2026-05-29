variable "state_machine_name" {
  description = "Name of the Step Function"
  type        = string
}

variable "role_arn" {
  description = "IAM Role ARN for Step Function"
  type        = string
}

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

variable "region" {
    type = string
}
variable "aws_account_id" {
    type = string
}

variable "common_tags" {
    type = map(any)
}
variable "state_machine_definition" {
  description = "JSON-encoded Step Function definition"
  type        = string
}
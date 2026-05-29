
variable "name_prefix" {
  description = "IAM policy name prefix"
  type        = string
  default     = null
}

variable "path" {
  description = "The path of the policy in IAM"
  type        = string
  default     = "/"
}

variable "policy_name" {
  description = "Name of the IAM policy"
  type        = string
}

variable "description" {
  description = "Description of the IAM policy"
  type        = string
}

variable "policy" {
  description = "Policy statements in JSON format"
  type        = string
  default     = ""
}

variable "common_tags" {
    type = map(any)
}
# General Variables
variable "role_name" {
  description = "Name of the IAM role"
  type        = string
}

variable "service" {
  description = "Service principal for the IAM role (e.g., glue.amazonaws.com)"
  type        = string
}

variable "common_tags" {
    type = map(any)
}
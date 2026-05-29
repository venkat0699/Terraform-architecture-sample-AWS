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
variable "customer"{
    type = string
}

variable "vpc_endpoint_service_name" {
  description = "AWS service name for the VPC endpoint"
  type        = string
}

variable "vpc_endpoint_type" {
  description = "Type of VPC endpoint (Gateway or Interface)"
  type        = string
}
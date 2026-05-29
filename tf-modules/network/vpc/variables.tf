variable "env" {
  type = string
}
variable "customer" {
  type = string
}
variable "region" {
  type = string
}
variable "account_id" {
  type = string
}
variable "vpc_name" {
  type = string
}

variable "common_tags" {
  type = map(any)
}
variable "vpc_cidr" {
  type = string
}

variable "az_list" {
  type = list
}

variable "flow_log_retention_days" {
  description = "Retention period for RDS logs in CloudWatch"
  default     = 7
}

# variable "vpce_interfaces" {
#   type    = list
#   default = ["monitoring", "logs", "kinesis-streams", "sns", "sqs", "kms", "ssm", ]
# }

# variable "vpce_gateways" {
#   type    = list
#   default = ["s3", "dynamodb"]
# }

variable "single_nat_gw" {
  type    = string
  default = "false"
}

# variable "magento_allow_ssh_ip" {
#   type = list(string)
# }

# variable "wordpress_allow_ssh_ip" {
#   type = list(string)
# }

variable "project" {}

variable "create_nat_gw" {
  description = "Whether to create NAT Gateways (false to skip)"
  type        = bool
  default     = false
}

variable "vpc_endpoint_service_name" {
  description = "AWS service name for the VPC endpoint"
  type        = string
  default     = "com.amazonaws.us-east-1.s3"
}

variable "vpc_endpoint_type" {
  description = "Type of VPC endpoint (Gateway or Interface)"
  type        = string
  default     = "Gateway"
}
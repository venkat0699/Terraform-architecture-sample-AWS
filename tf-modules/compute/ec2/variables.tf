variable "ami" {
  description = "AMI ID"
  type        = string
}

variable "instance_type" {
  description = "Instance type"
  type        = string
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID for the instance"
  default     = "" # You can leave it empty or set a default value
}

variable "iam_instance_profile" {
  description = "IAM Role ARN for SSM"
  type        = string
}

#variable "subnet_id" {
#  description = "Subnet ID"
#  type        = list(string)
#  default     = []
#}

variable "key_name" {
  description = "Key name"
  type        = string
}
variable "public_key" {
  description = "public_key"
  type        = string
}

variable "associate_public_ip_address" {
  description = "Whether to assign a public IP address"
  type        = bool
}

variable "comm_sg_id" {
  type        = list(string)
}

variable "name" {
  description = "Name of the instance"
  type        = string
}

variable "root_volume_size" {
  description = "Root volume size"
  type        = number
}

variable "root_volume_type" {
  description = "Root volume type"
  type        = string
}

variable "common_tags" {
    type = map(any)
}

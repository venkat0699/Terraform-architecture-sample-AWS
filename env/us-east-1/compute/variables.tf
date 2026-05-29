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
###############################################################################
# EC2
###############################################################################

variable "ami" {
  description = "AMI ID for the instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

# variable "subnet_id" {
#   description = "Subnet ID"
#   type        = string
# }

variable "key_name" {
  description = "Key pair name for SSH access"
  type        = string
}

variable "public_key" {
  description = "public_key"
  type        = string
}

variable "associate_public_ip_address" {
  description = "Associate a public IP with the instance"
  type        = bool
  default     = true
}

# variable "comm_sg_id" {
#   description = "Name of the security group"
#   type        = string
# }


variable "instance_name" {
  description = "Name of the EC2 instance"
  type        = string
}

variable "root_volume_size" {
  description = "Size of the root volume (in GB)"
  type        = number
  default     = 8
}

variable "root_volume_type" {
  description = "Type of the root volume (gp2, gp3, etc.)"
  type        = string
  default     = "gp2"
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

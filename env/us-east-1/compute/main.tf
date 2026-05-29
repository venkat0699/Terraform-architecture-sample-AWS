terraform {
  required_version = "~> 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  backend "s3" {
  }
}

data "aws_caller_identity" "current" {}

locals {
  env  = var.env
  project = var.project
  account_id = data.aws_caller_identity.current.account_id
  region = var.region
  customer= var.customer
  shortend_region = lookup({
    "us-west-2" = "uw2",
    "us-east-1" = "ue1"
  }, var.region, "unknown")
  common_tags = tomap({
    "Environment"       = local.env,
    "Application"       = var.application,
    "Region"            = local.region
    "Owner"             = "developer",
    "Cost Center"       = "${var.env}-Cost",
    "Project"           = local.project,
    "ManagedBy"         = "Terraform"
    "Name"              = "${var.env}-bastion-host" 
  })
}

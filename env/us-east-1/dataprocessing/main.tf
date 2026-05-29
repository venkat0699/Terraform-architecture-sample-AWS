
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
  env        = var.env
  project    = var.project
  account_id = data.aws_caller_identity.current.account_id
  region     = var.region
  customer   = var.customer
  shortend_region = lookup({
    "us-west-2" = "uw2",
    "us-east-1" = "ue1"
  }, var.region, "unknown")
  common_tags = tomap({
    "Environment" = local.env,
    "Application" = var.application,
    "Region"      = local.region
    "Owner"       = "developer",
    "Cost Center" = "${var.env}-Cost",
    "Project"     = local.project,
    "ManagedBy"   = "Terraform"
  })
  glue_subnet_id = element([
  for subnet_id, subnet_info in data.aws_subnet.private_subnets : subnet_id
  if subnet_info.availability_zone == "us-east-1a"
  ], 0)
  create_dashboard_lambda_arns = [
    for name, arn in data.terraform_remote_state.serverless.outputs.lambda_function_arns :
    arn
    if lookup(data.aws_lambda_function.lambda_tags[name].tags, "Name", "") == "${var.env}-create-dashboard"
  ]
}
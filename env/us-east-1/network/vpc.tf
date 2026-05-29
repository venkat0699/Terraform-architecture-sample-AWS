###############################################################################
# VPC
###############################################################################
module "vpc" {
  source = "../../../tf-modules/network/vpc"
  env     = "${local.env}"
  account_id     = "${local.account_id}"
  region     = "${local.region}"
  project = "${local.project}"
  vpc_name = "${local.env}-${local.project}-${local.shortend_region}"
  vpc_cidr = "${var.vpc_cidr}"
  vpc_endpoint_service_name = var.vpc_endpoint_service_name
  vpc_endpoint_type = var.vpc_endpoint_type
  az_list = ["us-east-1a","us-east-1b","us-east-1c"]
  create_nat_gw = true  # Enables the creation of a NAT Gateway 
  single_nat_gw = true  # If set to false and create_nat_gw is true, multiple NAT Gateways will be created, one per availability zone listed in az_list
  customer = "${local.customer}"
  common_tags = local.common_tags
}


###############################################################################
# Common Security-Groups Internal access all ports
###############################################################################
module "comm_sg" {
  source      = "../../../tf-modules/network/sg/comm_sg"
  env         = var.env
  project     = var.project
  shortend_region = var.shortend_region
  common_tags = merge(
    local.common_tags,
    {
      "AWSService" = "Common-Sg"
    }
  )
  vpc_id      = module.vpc.vpc_id
}


###############################################################################
# RDS Security-Groups
###############################################################################
module "postgres_rds_sg" {
  source      = "../../../tf-modules/network/sg/rds_sg"
  env         = var.env
  project     = var.project
  shortend_region = var.shortend_region
  vpc_id_cidr_block = module.vpc.vpc_id_cidr_block
  common_tags = merge(
    local.common_tags,
    {
      "AWSService" = "rds-postgres-Sg"
    }
  )
  vpc_id      = module.vpc.vpc_id
}
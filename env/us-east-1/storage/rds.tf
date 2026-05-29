# Reference the remote state from the first module
data "terraform_remote_state" "network" {
  backend = "s3"  # Can be changed based on your backend (e.g., s3, gcs, etc.)
  
  config = {
    bucket = var.remote_network_state_bucket
    key    = var.remote_network_state_key
    region = var.remote_network_state_region
  }
}

data "aws_subnets" "private" {
  depends_on = [data.terraform_remote_state.network]
  filter {
    name   = "vpc-id"
    values = [data.terraform_remote_state.network.outputs.vpc_id]
  }
  tags = {
    Tier = "Private"
  }
}

data "aws_subnet" "subnet" {
  depends_on = [data.terraform_remote_state.network]
  count = length(data.aws_subnets.private.ids)
  id    = tolist(data.aws_subnets.private.ids)[count.index]
}

# RDS DB Subnet Group
resource "aws_db_subnet_group" "subnet_group" {
  name       = "${var.env}-${var.shortend_region}-${var.project}-db-subnet-group"
  subnet_ids = "${data.aws_subnet.subnet.*.id}"

  tags = merge(
    local.common_tags,
    {
      "AWSService" = "rds_postgres_serverless_dbsubnet_group"
    }
  )
}

###############################################################################
# Postgres-RDS
###############################################################################
module "db" {
  depends_on = [data.terraform_remote_state.network]
  source = "../../../tf-modules/storage/rds_serverless"
  project = var.project
  env  = var.env
  shortend_region = var.shortend_region
  alarm_email = var.alarm_email
  rds_sg_id = [data.terraform_remote_state.network.outputs.comm_sg_id,data.terraform_remote_state.network.outputs.rds_postgres_sg_id]
  db_subnet_group_name = aws_db_subnet_group.subnet_group.name
  common_tags = merge(
    local.common_tags,
    {
      "AWSService" = "rds_postgres_serverless"
    }
  )
}
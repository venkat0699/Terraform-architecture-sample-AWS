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

# module "s3_bucket" {
#   source      = "../../../tf-modules/storage/s3"
#   common_tags = local.common_tags
#   bucket_name = "${local.env}-${local.project}-${local.shortend_region}-${local.account_id}-lambda-bucket"
#   scripts = {}
# }

#########################################################################
# LAMBDA FUNCTIONS
#########################################################################
module "lambda_functions" {
  source                  = "../../../tf-modules/dataprocessing/lambda"
  env                     = var.env
  project                 = var.project
  lambda_function_names   = ["create-dataset", "create-dashboard"] # Fixed syntax and added a comma
  alarm_email = var.alarm_email
  s3_bucket               = "${local.env}-${local.project}-${local.shortend_region}-${local.account_id}-lambda-bucket"
  region                  = var.region
  shortened_region        = local.shortend_region
  common_tags             = local.common_tags
  lambda_role             = module.lambda_role.role_arn
  enable_vpc              = "true"
  subnet_ids              = data.aws_subnets.private.ids
  security_group_ids      = [data.terraform_remote_state.network.outputs.comm_sg_id]
}

module "db_lambda_functions" {
  source                  = "../../../tf-modules/dataprocessing/lambda"
  env                     = var.env
  project                 = var.project
  lambda_function_names   = ["refresh-config", "etl-config"] # Fixed syntax and added a comma
  alarm_email = var.alarm_email
  s3_bucket               = "${local.env}-${local.project}-${local.shortend_region}-${local.account_id}-lambda-bucket"
  region                  = var.region
  shortened_region        = local.shortend_region
  common_tags             = local.common_tags
  lambda_role             = module.lambda_role.role_arn
  enable_vpc              = "true"
  subnet_ids              = data.aws_subnets.private.ids
  security_group_ids      = [data.terraform_remote_state.network.outputs.comm_sg_id]
}

# Give S3 permission to invoke the Lambda functions
resource "aws_lambda_permission" "refresh_config_s3" {
  statement_id  = "AllowS3Invoke"
  action        = "lambda:InvokeFunction"
  function_name = module.db_lambda_functions.lambda_function_arns["refresh-config"]
  principal     = "s3.amazonaws.com"
  source_arn    = "arn:aws:s3:::${local.env}-${local.project}-${local.shortend_region}-${local.account_id}-lambda-bucket"
}

resource "aws_lambda_permission" "etl_config_s3" {
  statement_id  = "AllowS3Invoke"
  action        = "lambda:InvokeFunction"
  function_name = module.db_lambda_functions.lambda_function_arns["etl-config"]
  principal     = "s3.amazonaws.com"
  source_arn    = "arn:aws:s3:::${local.env}-${local.project}-${local.shortend_region}-${local.account_id}-lambda-bucket"
}

# Configure S3 event notifications
resource "aws_s3_bucket_notification" "lambda_triggers" {
  bucket = "${local.env}-${local.project}-${local.shortend_region}-${local.account_id}-lambda-bucket"

  lambda_function {
    lambda_function_arn = module.db_lambda_functions.lambda_function_arns["refresh-config"]
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "refresh-config/"
    filter_suffix       = ".json"
  }

  lambda_function {
    lambda_function_arn = module.db_lambda_functions.lambda_function_arns["etl-config"]
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "etl-config/"
    filter_suffix       = ".json"
  }

  depends_on = [
    aws_lambda_permission.refresh_config_s3,
    aws_lambda_permission.etl_config_s3
  ]
}

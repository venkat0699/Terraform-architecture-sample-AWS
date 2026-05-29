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
  filter {
    name   = "tag:Tier"
    values = ["Private"]
  }
}

data "aws_subnet" "private_subnets" {
  for_each = toset(data.aws_subnets.private.ids)
  id       = each.value
}

# data "aws_subnet" "subnet" {
#   depends_on = [data.terraform_remote_state.network]
#   count = length(data.aws_subnets.private.ids)
#   id    = tolist(data.aws_subnets.private.ids)[count.index]
# }
##################################################
# Reference the remote state from the first module
data "terraform_remote_state" "storage" {
  backend = "s3"  # Can be changed based on your backend (e.g., s3, gcs, etc.)
  
  config = {
    bucket = var.remote_storage_state_bucket
    key    = var.remote_storage_state_key
    region = var.remote_storage_state_region
  }
}

data "terraform_remote_state" "serverless" {
  backend = "s3"  # Can be changed based on your backend (e.g., s3, gcs, etc.)
  
  config = {
    bucket = var.remote_serverless_state_bucket
    key    = var.remote_serverless_state_key
    region = var.remote_serverless_state_region
  }
}

data "aws_lambda_function" "lambda_tags" {
  for_each      = data.terraform_remote_state.serverless.outputs.lambda_function_arns
  function_name = split(":", each.value)[6]  # Extract the correct function name from ARN
}

# data "aws_lambda_function" "lambda_details" {
#   for_each = {
#     for name, arn in data.terraform_remote_state.serverless.outputs.lambda_function_arns :
#     name => arn
#     if lookup(data.aws_lambda_function.lambda_tags[name].tags, "Name", "") == "dev-create-dashboard"
#   }
#   function_name = split(":", each.value)[6]
# }

# S3 Bucket Module
module "s3_bucket" {
  source      = "../../../tf-modules/storage/s3"
  common_tags = local.common_tags
  bucket_name = "${local.env}-${local.project}-${local.shortend_region}-${local.account_id}-glue-scripts-bucket"
  scripts = {
    "etl_script_1.py" = "${path.module}/scripts/etl_script_1.py",
    "etl_script_2.py" = "${path.module}/scripts/etl_script_2.py",
    "etl_script_3.py" = "${path.module}/scripts/etl_script_3.py"
  }
}


# Glue Jobs Module
module "glue_jobs" {
  source      = "../../../tf-modules/dataprocessing/glue_job"
  common_tags = local.common_tags
  env = var.env
  shortened_region        = var.shortend_region

  # depends_on = [
  #   data.terraform_remote_state.network,
  #   data.terraform_remote_state.storage
  #   ]

  role_arn = module.glue_role.role_arn
  project = local.project
  glue_connection_name  = "${local.env}-${local.project}-${local.shortend_region}-rds-glue-connection"
  glue_jdbc_url         = "jdbc:postgresql://${data.terraform_remote_state.storage.outputs.rds_endpoint}:${var.rds_database_port}/${var.rds_database_name}"
  glue_secret_id        = data.terraform_remote_state.storage.outputs.rds_secret_arn
  glue_availability_zone  = "us-east-1a"
  glue_jdbc_ssl         = false
  glue_security_group_ids = [data.terraform_remote_state.network.outputs.comm_sg_id]
  glue_subnet_id        = local.glue_subnet_id
  #glue_subnet_id          = length(data.aws_subnets.private.ids) > 0 ? data.aws_subnets.private.ids[0] : null
  alarm_email = var.alarm_email

  glue_jobs = [
    {
      name             = "${local.env}-${local.project}-${local.shortend_region}-etljob-1"
      script_s3_key    = "${module.s3_bucket.bucket_name}/etl_script_1.py"
      max_retries      = 1
      max_capacity     = 2
      glue_version     = "5.0"
      max_concurrent   = 2
      bookmark_option  = "job-bookmark-enable"
      temp_dir_s3_path = "s3://${module.s3_bucket.bucket_name}/tmp/"
      python_version   = "3"
      job_language     = "python"

      # glue_connection_name  = "rds-glue-connection"
      # glue_jdbc_url         = "jdbc:postgresql://${data.terraform_remote_state.storage.outputs.rds_endpoint}/${data.terraform_remote_state.storage.outputs.rds_database_name}"
      # glue_secret_id        = data.terraform_remote_state.storage.outputs.rds_secret_arn
      # glue_jdbc_ssl         = false

      # glue_availability_zone  = "us-east-1a"
      # glue_security_group_ids = [data.terraform_remote_state.network.outputs.comm_sg_id]
      # glue_subnet_id          = data.aws_subnets.public.ids[0]
    },
    {
      name             = "${local.env}-${local.project}-${local.shortend_region}-etljob-2"
      script_s3_key    = "${module.s3_bucket.bucket_name}/etl_script_2.py"
      max_retries      = 2
      max_capacity     = 3
      glue_version     = "5.0"
      max_concurrent   = 3
      bookmark_option  = "job-bookmark-disable"
      temp_dir_s3_path = "s3://${module.s3_bucket.bucket_name}/tmp/"
      python_version   = "3"
      job_language     = "python"

      # glue_connection_name  = "rds-glue-connection"
      # glue_jdbc_url = "jdbc:postgresql://${data.terraform_remote_state.storage.outputs.rds_endpoint}/${data.terraform_remote_state.storage.outputs.rds_database_name}"
      # glue_secret_id       = data.terraform_remote_state.storage.outputs.rds_secret_arn
      # glue_jdbc_ssl        = false

      # glue_availability_zone  = "us-east-1a"
      # glue_security_group_ids = [data.terraform_remote_state.network.outputs.comm_sg_id]
      # glue_subnet_id          = data.aws_subnets.public.ids[0]
    },
    {
      name             = "${local.env}-${local.project}-${local.shortend_region}-etljob-3"
      script_s3_key    = "${module.s3_bucket.bucket_name}/etl_script_3.py"
      max_retries      = 3
      max_capacity     = 4
      glue_version     = "5.0"
      max_concurrent   = 4
      bookmark_option  = "job-bookmark-enable"
      temp_dir_s3_path = "s3://${module.s3_bucket.bucket_name}/tmp/"
      python_version   = "3"
      job_language     = "python"

      # glue_connection_name  = "rds-glue-connection"
      # glue_jdbc_url = "jdbc:postgresql://${data.terraform_remote_state.storage.outputs.rds_endpoint}/${data.terraform_remote_state.storage.outputs.rds_database_name}"
      # glue_secret_id       = data.terraform_remote_state.storage.outputs.rds_secret_arn
      # glue_jdbc_ssl        = false

      # glue_availability_zone  = "us-east-1a"
      # glue_security_group_ids = [data.terraform_remote_state.network.outputs.comm_sg_id]
      # glue_subnet_id          = data.aws_subnets.public.ids[0]
    }
  ]
}

# Step Function Module
module "step_function" {
  source             = "../../../tf-modules/dataprocessing/step_function"
  common_tags        = local.common_tags
  role_arn           = module.step_function_role.role_arn
  state_machine_name = "${local.env}-${local.project}-${local.shortend_region}-etl-state-machine"
  aws_account_id = var.aws_account_id
  region     = var.region
  # lambda_function_arn = one(local.create_dashboard_lambda_arns)
  # glue_jobs = [
  #   {
  #     name = "${local.env}-${local.project}-${local.shortend_region}-etljob-1"
  #     arn  = module.glue_jobs.glue_jobs["${local.env}-${local.project}-${local.shortend_region}-etljob-1"].arn
  #   },
  #   {
  #     name = "${local.env}-${local.project}-${local.shortend_region}-etljob-2"
  #     arn  = module.glue_jobs.glue_jobs["${local.env}-${local.project}-${local.shortend_region}-etljob-2"].arn
  #   },
  #   {
  #     name = "${local.env}-${local.project}-${local.shortend_region}-etljob-3"
  #     arn  = module.glue_jobs.glue_jobs["${local.env}-${local.project}-${local.shortend_region}-etljob-3"].arn
  #   }
  # ]
  state_machine_definition = jsonencode({
    Comment = "A Step Function to orchestrate Glue jobs"
    StartAt = "${local.env}-${local.project}-${local.shortend_region}-etljob-1"
    States = {
      # Step 1 - First Glue Job (Next to the second job)
      "${local.env}-${local.project}-${local.shortend_region}-etljob-1" = {
        Type       = "Task"
        Resource   = "arn:aws:states:::glue:startJobRun.sync"
        Parameters = { JobName = "${local.env}-${local.project}-${local.shortend_region}-etljob-1" }
        Next       = "${local.env}-${local.project}-${local.shortend_region}-etljob-2"
      }
      
      # Step 2 - Middle Glue Job (Next to the next one)
      "${local.env}-${local.project}-${local.shortend_region}-etljob-2" = {
        Type       = "Task"
        Resource   = "arn:aws:states:::glue:startJobRun.sync"
        Parameters = { JobName = "${local.env}-${local.project}-${local.shortend_region}-etljob-2" }
        Next       = "${local.env}-${local.project}-${local.shortend_region}-etljob-3"
      }
      
      # Step 3 - Last Glue Job (End after this job)
      "${local.env}-${local.project}-${local.shortend_region}-etljob-3" = {
        Type       = "Task"
        Resource   = "arn:aws:states:::glue:startJobRun.sync"
        Parameters = { JobName = "${local.env}-${local.project}-${local.shortend_region}-etljob-3" }
        Next       = "InvokeLambdaFunction"
      }

      # Step 4 - Lambda Function
      "InvokeLambdaFunction" = {
        Type       = "Task"
        Resource   = "arn:aws:states:::lambda:invoke"
        Parameters = {
          FunctionName = one(local.create_dashboard_lambda_arns)
          Payload      = {}
        }
        End = true
      }
    }
  })
}

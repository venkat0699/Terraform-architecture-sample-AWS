resource "aws_glue_connection" "rds_connection" {
  name = var.glue_connection_name

  connection_properties = {
    "JDBC_CONNECTION_URL" = var.glue_jdbc_url
    "SECRET_ID"           = var.glue_secret_id
    "JDBC_ENFORCE_SSL"    = tostring(var.glue_jdbc_ssl)
  }

  physical_connection_requirements {
    availability_zone      = var.glue_availability_zone
    security_group_id_list = var.glue_security_group_ids
    subnet_id             = var.glue_subnet_id
  }

  tags = merge(var.common_tags)
}

resource "aws_glue_job" "this" {
  for_each = tomap({ for idx, job in var.glue_jobs : job.name => job })

  name     = each.value.name
  role_arn = var.role_arn
  tags = merge(
    var.common_tags
  )

  command {
    name            = "glueetl"
    script_location = "s3://${each.value.script_s3_key}"
    python_version  = each.value.python_version
  }

  default_arguments = {
    "--job-bookmark-option" = each.value.bookmark_option
    "--TempDir"             = each.value.temp_dir_s3_path
    "--job-language"        = each.value.job_language
    "--connection-name"     = aws_glue_connection.rds_connection.name
  }

  max_retries       = each.value.max_retries
  max_capacity      = each.value.max_capacity
  glue_version      = each.value.glue_version
  execution_property {
    max_concurrent_runs = each.value.max_concurrent
  }
}

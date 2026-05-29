locals {
     cluster_name =  "${var.env}-${var.project}-${var.shortend_region}"
}


# Generate random password for RDS
resource "random_password" "master_password" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# Generate a random 5-character string
resource "random_string" "rds_random_suffix" {
  length  = 5
  special = false  # You can set this to true if you want to include special characters
  upper   = false  # Set to true if you want uppercase letters as well
}

# AWS Secrets Manager secret
resource "aws_secretsmanager_secret" "rds_credentials" {
  name = "${local.cluster_name}-rds-aurora-postgresql-creds-${random_string.rds_random_suffix.result}"
  tags = merge(
    var.common_tags
  )
}

resource "aws_secretsmanager_secret_version" "rds_credentials" {
  secret_id = aws_secretsmanager_secret.rds_credentials.id
  secret_string = jsonencode({
    username = var.database_username
    password = random_password.master_password.result
    engine   = "postgres"
    host     = aws_rds_cluster.aurora_cluster.endpoint
    port     = 5432
    dbname   = var.database_name
  })
}

# RDS Parameter Group
resource "aws_rds_cluster_parameter_group" "cluster_parameter_group" {
  family = "aurora-postgresql16"
  name   = "${local.cluster_name}-rds-cluster-params-group"

  parameter {
    name  = "timezone"
    value = "UTC"
  }
  parameter {
    name  = "password_encryption"
    value = "md5"
  }
  parameter {
    name  = "log_min_duration_statement"  # Log queries that take longer than 2000ms (2 sec)
    value = "2000"
  }
  
  lifecycle {
    create_before_destroy = true
    prevent_destroy = false
}
  tags = merge(
    var.common_tags
  )
}

# RDS Aurora Serverless Cluster
resource "aws_rds_cluster" "aurora_cluster" {
  cluster_identifier     = "${local.cluster_name}-aurora-serverless-cluster"
  engine                = "aurora-postgresql"
  engine_version        = var.engine_version
  engine_mode           = var.engine_mode
  database_name         = var.database_name
  master_username       = var.database_username
  master_password       = random_password.master_password.result
  skip_final_snapshot   = true
  
  vpc_security_group_ids = var.rds_sg_id
  db_subnet_group_name   = var.db_subnet_group_name
  
  serverlessv2_scaling_configuration {
    max_capacity = 8
    min_capacity = 0.5
  }
  
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.cluster_parameter_group.name

  enabled_cloudwatch_logs_exports = ["postgresql"]  # Enable logging
  
  # Backup Configuration
  backup_retention_period = 7  # Retain backups for 7 days
  preferred_backup_window = "02:00-03:00"  # Daily backup time

  tags = merge(
    var.common_tags
  )
}

# RDS Cluster Instance
resource "aws_rds_cluster_instance" "aurora_instance" {
  identifier         = "${local.cluster_name}-aurora-serverless-instance"
  cluster_identifier = aws_rds_cluster.aurora_cluster.id
  instance_class     = "db.serverless"
  engine             = aws_rds_cluster.aurora_cluster.engine
  engine_version     = aws_rds_cluster.aurora_cluster.engine_version

  tags = merge(
    var.common_tags
  )
}
output "rds_endpoint" {
  description = "RDS cluster endpoint"
  value       = aws_rds_cluster_instance.aurora_instance.endpoint
}

# output "rds_database_name" {
#   description = "RDS database name"
#   value       = var.database_name
# }

output "rds_secret_arn" {
  description = "ARN of the Secrets Manager secret containing RDS credentials"
  value       = aws_secretsmanager_secret.rds_credentials.arn
}

# output "rds_subnet_ids" {
#   description = "Private subnets for RDS"
#   value       = data.aws_subnets.private.ids
# }

# output "rds_security_group_id" {
#   description = "Security group for RDS"
#   value       = var.rds_sg_id
# }
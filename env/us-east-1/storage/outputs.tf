output "rds_endpoint" {
  description = "RDS cluster endpoint"
  value       = module.db.rds_endpoint
}

# output "rds_database_name" {
#   description = "RDS database name"
#   value       = var.database_name
# }

output "rds_secret_arn" {
  description = "ARN of the Secrets Manager secret containing RDS credentials"
  value       = module.db.rds_secret_arn
}
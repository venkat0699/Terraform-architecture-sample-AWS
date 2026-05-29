output "vpc_id" {
  value = module.vpc.vpc_id
}

output "rds_postgres_sg_id" {
  value = module.postgres_rds_sg.rds_postgres_sg_id
}

output "comm_sg_id" {
  value = module.comm_sg.sg_id
}
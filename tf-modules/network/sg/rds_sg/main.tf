# Security Group for RDS
resource "aws_security_group" "rds_sg" {
  name        = "${var.env}-${var.project}-${var.shortend_region}-rds_postgres_sg"
  description = "Terraformed Security group for RDS Aurora Serverless"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [var.vpc_id_cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    var.common_tags
  )
}

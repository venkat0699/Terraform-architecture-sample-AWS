resource "aws_iam_role" "role" {
  name = var.role_name
  tags = merge(
    var.common_tags
  )

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          Service = var.service
        },
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "instance_profile" {
  name = var.role_name
  role = aws_iam_role.role.name
}

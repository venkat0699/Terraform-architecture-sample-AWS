resource "aws_key_pair" "key" {
  key_name   = var.key_name  # Change this if needed
  public_key = var.public_key
}

resource "aws_instance" "ec2" {
  ami                         = var.ami
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  key_name                    = var.key_name
  iam_instance_profile        = var.iam_instance_profile
  associate_public_ip_address = var.associate_public_ip_address
  vpc_security_group_ids      = var.comm_sg_id
  tags = merge(
    var.common_tags
  )

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = var.root_volume_type
  }
}

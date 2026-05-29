# Reference the remote state from the first module
data "terraform_remote_state" "network" {
  backend = "s3"  # Can be changed based on your backend (e.g., s3, gcs, etc.)
  
  config = {
    bucket = var.remote_network_state_bucket
    key    = var.remote_network_state_key
    region = var.remote_network_state_region
  }
}

data "aws_subnets" "public" {
  depends_on = [data.terraform_remote_state.network]
  filter {
    name   = "vpc-id"
    values = [data.terraform_remote_state.network.outputs.vpc_id]
  }
  tags = {
    Tier = "Public"
  }
}

data "aws_subnet" "subnet" {
  depends_on = [data.terraform_remote_state.network]
  count = length(data.aws_subnets.public.ids)
  id    = tolist(data.aws_subnets.public.ids)[count.index]
}

###############################################################################
# EC2
###############################################################################
module "ec2" {
  source = "../../../tf-modules/compute/ec2"
#  env     = "${local.env}"
#  project = "${local.project}"
#  customer = "${local.customer}"
  ami                         = var.ami
  instance_type               = var.instance_type
  subnet_id                   = data.aws_subnets.public.ids[0]
  key_name                    = "${var.env}-${var.key_name}"
  public_key                  = var.public_key
  iam_instance_profile        = module.ssm_role.instance_profile_name
  associate_public_ip_address = var.associate_public_ip_address
  comm_sg_id                  = [data.terraform_remote_state.network.outputs.comm_sg_id]
  name                        = "${var.env}-${var.instance_name}"
  root_volume_size            = var.root_volume_size
  root_volume_type            = var.root_volume_type
  common_tags = local.common_tags
}

module "ssm_role" {
  source      = "../../../tf-modules/common/iam/iam_role"
  common_tags = local.common_tags
  role_name   = "${local.env}-${local.project}-${local.shortend_region}-ssm-role"
  service     = "ec2.amazonaws.com"  # EC2 instances assume this role
}

resource "aws_iam_role_policy_attachment" "ssm_default_policy_attach" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedEC2InstanceDefaultPolicy"
  role       = module.ssm_role.role_name
}

# resource "aws_iam_policy" "policy" {
#   name        = var.policy_name
#   tags = merge(
#     var.common_tags
#   )
#   description = var.description

#   policy = var.policy_statements
# }

resource "aws_iam_policy" "policy" {

  name        = var.policy_name
  name_prefix = var.name_prefix
  path        = var.path
  description = var.description

  policy =  var.policy

  tags = merge(
     var.common_tags
   )
}
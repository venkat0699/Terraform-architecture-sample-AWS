module "lambda_role" {
  source      = "../../../tf-modules/common/iam/iam_role"
  common_tags = local.common_tags
  role_name   = "${local.env}-${local.project}-${local.shortend_region}-lambda-role"
  service     = "lambda.amazonaws.com"
}

module "lambda_policy" {
  source      = "../../../tf-modules/common/iam/iam_policy"
  common_tags = local.common_tags
  policy_name = "${local.env}-${local.project}-${local.shortend_region}-lambda-policy"
  description = "Policy for lambda functions"
  policy = jsonencode(
{
  "Version": "2012-10-17",
  "Statement": [
     {
          "Effect": "Allow",
          "Action": [
            "ec2:CreateNetworkInterface",
            "ec2:DescribeNetworkInterfaces",
            "ec2:DeleteNetworkInterface"
          ],
          "Resource": "*",
          "Condition": {
            "StringEquals": {
              "aws:RequestedRegion": "${local.region}",
              "aws:PrincipalAccount": "${local.account_id}"
            }
          }
        },
        {
          "Effect": "Allow",
          "Action": [
            "logs:CreateLogGroup"
          ],
          "Resource": "arn:aws:logs:${local.region}:${local.account_id}:log-group:/aws/lambda/${local.env}-${local.project}-*"
        },
        {
          "Effect": "Allow",
          "Action": [
            "logs:CreateLogStream",
            "logs:PutLogEvents"
          ],
          "Resource": "arn:aws:logs:${local.region}:log-group:/aws/lambda/${local.env}-${local.project}-*:log-stream:*"
        }
  ]
})
}

# module "lambda_policy" {
#   source      = "../../../tf-modules/common/iam/iam_policy"
#   common_tags = local.common_tags
#   policy_name = "${local.env}-${local.project}-${local.shortend_region}-lambda-policy"
#   description = "Policy for lambda functions"
#   policy = jsonencode(
# {
#   "Version": "2012-10-17",
#   "Statement": [
#      {
#       Effect   = "Allow",
#       Action   = ["ec2:CreateNetworkInterface", "ec2:DescribeNetworkInterfaces", "ec2:DeleteNetworkInterface"],
#       Resource = ["*"]
#     },
#     {
#       Effect   = "Allow",
#       Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"],
#       Resource = "*"
#     }
#   ]
# })
# }

resource "aws_iam_role_policy_attachment" "attach_lambda_policy" {
  role       = module.lambda_role.role_name
  policy_arn = module.lambda_policy.policy_arn
}
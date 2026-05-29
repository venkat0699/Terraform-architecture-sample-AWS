
module "glue_role" {
  source      = "../../../tf-modules/common/iam/iam_role"
  common_tags = local.common_tags
  role_name   = "${local.env}-${local.project}-${local.shortend_region}-glue-job-role"
  service     = "glue.amazonaws.com"
}

module "step_function_role" {
  source      = "../../../tf-modules/common/iam/iam_role"
  common_tags = local.common_tags
  role_name   = "${local.env}-${local.project}-${local.shortend_region}-step-function-execution-role"
  service     = "states.amazonaws.com"
}

module "glue_policy" {
  source      = "../../../tf-modules/common/iam/iam_policy"
  common_tags = local.common_tags
  policy_name = "${local.env}-${local.project}-${local.shortend_region}-glue-policy"
  description = "Policy for Glue jobs"
  policy = jsonencode(
{
  "Version": "2012-10-17",
  "Statement": [
     {
          "Effect": "Allow",
          "Action": [
            "s3:GetObject",
            "s3:PutObject"
          ],
          "Resource": [
            module.s3_bucket.bucket_arn,
            "${module.s3_bucket.bucket_arn}/*"
          ]
        },
        {
          "Effect": "Allow",
          "Action": "s3:ListBucket",
          "Resource": module.s3_bucket.bucket_arn
        },
        {
          "Effect": "Allow",
          "Action": "logs:CreateLogGroup",
          "Resource": "arn:aws:logs:${local.region}:${local.account_id}:log-group:/aws-glue/jobs/*"
        },
        {
          "Effect": "Allow",
          "Action": [
            "logs:CreateLogStream",
            "logs:PutLogEvents"
          ],
          "Resource": "arn:aws:logs:${local.region}:${local.account_id}:log-group:/aws-glue/jobs/*:log-stream:*"
        },
        {
          "Effect": "Allow",
          "Action": "glue:GetConnection",
          "Resource": "arn:aws:glue:${local.region}:${local.account_id}:connection/*"
        },
        {
          "Effect": "Allow",
          "Action": "secretsmanager:GetSecretValue",
          "Resource": [
            "arn:aws:secretsmanager:${local.region}:${local.account_id}:secret:Glue/*"
          ]
        },
        {
          "Effect": "Allow",
          "Action": [
            "ec2:DescribeSubnets",
            "ec2:DescribeSecurityGroups",
            "ec2:DescribeVpcEndpoints",
            "ec2:DescribeRouteTables"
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
          "Action": "ec2:*",
          "Resource": "*"
        }
  ]
})
}

module "step_function_policy" {
  source      = "../../../tf-modules/common/iam/iam_policy"
  common_tags = local.common_tags
  policy_name = "${local.env}-${local.project}-${local.shortend_region}-step-function-policy"
  description = "Policy for Step Functions"
  policy = jsonencode(
{
  "Version": "2012-10-17",
  "Statement": [
     {
          "Effect": "Allow",
          "Action": [
            "glue:StartJobRun",
            "glue:GetJobRun",
            "glue:GetJob"
          ],
          "Resource": [
            "arn:aws:glue:${local.region}:${local.account_id}:job/${local.env}-${local.project}-*"
          ]
        },
        {
          "Effect": "Allow",
          "Action": [
            "logs:CreateLogGroup"
          ],
          "Resource": "arn:aws:logs:${local.region}:${local.account_id}:log-group:/aws/vendedlogs/states/*"
        },
        {
          "Effect": "Allow",
          "Action": [
            "logs:CreateLogStream",
            "logs:PutLogEvents"
          ],
          "Resource": "arn:aws:logs:${local.region}:${local.account_id}:log-group:/aws/vendedlogs/states/*:log-stream:*"
        }
  ]
})
}

# module "glue_policy" {
#   source      = "../../../tf-modules/common/iam/iam_policy"
#   common_tags = local.common_tags
#   policy_name = "${local.env}-${local.project}-${local.shortend_region}-glue-policy"
#   description = "Policy for Glue jobs"
#   policy = jsonencode(
# {
#   "Version": "2012-10-17",
#   "Statement": [
#     {
#       Effect   = "Allow",
#       Action   = ["s3:GetObject", "s3:PutObject"],
#       Resource = [module.s3_bucket.bucket_arn, "${module.s3_bucket.bucket_arn}/*"]
#     },
#     {
#       Effect   = "Allow",
#       Action   = ["s3:ListBucket"],
#       Resource = ["*"]
#     },
#     {
#       Effect   = "Allow",
#       Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"],
#       Resource = "*"
#     },
#     {
#       Effect   = "Allow",
#       Action   = ["glue:GetConnection"],
#       Resource = ["*"]
#     },
#     {
#       Effect   = "Allow",
#       Action   = ["secretsmanager:GetSecretValue"],
#       Resource = ["*"]
#     },
#     {
#       Effect   = "Allow",
#       Action   = ["ec2:DescribeSubnets", "ec2:DescribeSecurityGroups", "ec2:DescribeVpcEndpoints", "ec2:DescribeRouteTables"],
#       Resource = "*"
#     }
#   ]
# })
# }

# module "step_function_policy" {
#   source      = "../../../tf-modules/common/iam/iam_policy"
#   common_tags = local.common_tags
#   policy_name = "${local.env}-${local.project}-${local.shortend_region}-step-function-policy"
#   description = "Policy for Step Functions"
#   policy = jsonencode(
# {
#   "Version": "2012-10-17",
#   "Statement": [
#      {
#       Effect   = "Allow",
#       Action   = ["glue:StartJobRun", "glue:GetJobRun", "glue:GetJob"],
#       Resource = "*"
#     },
#     {
#       Effect   = "Allow",
#       "Action": [
#         "logs:*",
#   ],
#       Resource = "*"
#     }
#   ]
# })
# }

resource "aws_iam_role_policy_attachment" "attach_glue_policy" {
  role       = module.glue_role.role_name
  policy_arn = module.glue_policy.policy_arn
}

resource "aws_iam_role_policy_attachment" "attach_step_function_policy" {
  role       = module.step_function_role.role_name
  policy_arn = module.step_function_policy.policy_arn
}

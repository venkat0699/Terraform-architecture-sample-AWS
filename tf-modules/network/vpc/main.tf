locals {
  # Create list of route table ids
  private_rt_ids = [
    for key, value in aws_route_table.private_rt : value.id
  ]
  public_rt_ids = [
    aws_route_table.public_rt.id
  ]
  route_tables = [
    for key, value in concat(local.private_rt_ids, local.public_rt_ids) : {
      key   = key
      rt_id = value
    }
  ]

  any_port     = 0
  https_port   = "443"
  any_protocol = "-1"
  tcp_protocol = "tcp"
  all_ips      = ["0.0.0.0/0"]

}

# Get Current Region
data "aws_region" "current" {}

# VPC
resource "aws_vpc" "vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(
    var.common_tags,
    tomap({
       "AWSService"="VPC",
       "Name" = "${var.vpc_name}-vpc"
})
  )
}

# Internet Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc.id

  tags = merge(
    var.common_tags,
    tomap({
        "AWSService"="IGW",
        "Name" = "${var.vpc_name}-igw"
})
  )
}

# NAT Gateways
resource "aws_eip" "nat_gw" {
  count = var.create_nat_gw ? (var.single_nat_gw ? 1 : length(var.az_list)) : 0
  vpc   = true

  tags = merge(
    var.common_tags,
    tomap({
        "AWSService"="NAT-EIP",
        "Name" = "${var.vpc_name}-natgw"
})
  )
}

resource "aws_nat_gateway" "nat_gw" {
  count         = var.create_nat_gw ? (var.single_nat_gw ? 1 : length(var.az_list)) : 0
  allocation_id = aws_eip.nat_gw.*.id[count.index]
  subnet_id     = aws_subnet.public_subnet.*.id[count.index]

  tags = merge(
    var.common_tags,
    tomap({
      "Name"="${var.vpc_name}-nat_gw_${count.index + 1}",
      "AWSService"="NAT-Gateway"
})
  )

  depends_on = [aws_internet_gateway.igw]
}

# Public Subnets
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = merge(
    var.common_tags,
    tomap({
      "Name"="${var.vpc_name}-public_rt",
      "Tier"="Public",
      "AWSService"="Route_Table"
})
  )
}

resource "aws_subnet" "public_subnet" {
  count                   = length(var.az_list)
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 6, count.index)
  map_public_ip_on_launch = true
  availability_zone       = var.az_list[count.index]

  tags = merge(
    var.common_tags,
    tomap({
      "Name"="${var.vpc_name}-public_subnet_${count.index + 1}",
      "Tier"="Public",
      "AWSService"="Subnet"
})
  )
}

resource "aws_route_table_association" "public_rt_assoc" {
  count          = length(aws_subnet.public_subnet)
  subnet_id      = aws_subnet.public_subnet.*.id[count.index]
  route_table_id = aws_route_table.public_rt.id
}

# Private Subnets
resource "aws_route_table" "private_rt" {
  count = length(aws_nat_gateway.nat_gw)

  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_gw.*.id[count.index]
  }

  tags = merge(
    var.common_tags,
    tomap({
      "Name"="${var.vpc_name}-private_rt_${count.index + 1}",
      "Tier"="Private",
      "AWSService"="Route_Table"
      "NatGateway" = "${var.create_nat_gw}"
})
  )
}

resource "aws_subnet" "private_subnet" {
  count                   = length(var.az_list)
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 3, count.index + 1)
  map_public_ip_on_launch = false
  availability_zone       = var.az_list[count.index]

  tags = merge(
    var.common_tags,
    tomap({
      "Name"="${var.vpc_name}-private_subnet_${count.index + 1}",
      "Tier"="Private",
      "AWSService"="Subnet",
      "NatGateway" = "${var.create_nat_gw}"
})
  )
}

resource "aws_route_table_association" "private_rt_assoc" {
  count          = length(aws_subnet.private_subnet)
  subnet_id      = aws_subnet.private_subnet.*.id[count.index]
  route_table_id = var.create_nat_gw ? (var.single_nat_gw ? aws_route_table.private_rt.*.id[0] : aws_route_table.private_rt.*.id[count.index]) : aws_route_table.public_rt.id
}
###############
#VPC Flow Logs#
###############
# IAM Role for VPC Flow Logs
resource "aws_iam_role" "vpc_flow_logs_role" {
  name = "${var.vpc_name}-vpc-flow-logs-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "vpc-flow-logs.amazonaws.com"
      }
    }]
  })

  tags = merge(
    var.common_tags,
    tomap({
      "Name"="${var.vpc_name}-vpc-flow-logs-role"
    })
  )
}

resource "aws_iam_policy" "vpc_flow_logs_policy" {
  name        = "${var.vpc_name}-vpc-flow-logs-policy"
  description = "IAM policy for VPC Flow Logs to write logs to CloudWatch"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
        Effect   = "Allow"
        Action   = "logs:CreateLogGroup"
        Resource = "arn:aws:logs:${var.region}:${var.account_id}:log-group:/aws/vpc/flowlogs/*"
      },
      {
        Effect   = "Allow"
        Action   = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:${var.region}:${var.account_id}:log-group:/aws/vpc/flowlogs/*:log-stream:*"
      },
      {
        Effect   = "Allow"
        Action   = [
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]
        Resource = "*"
        Condition = {
          "StringEquals" = {
            "aws:RequestedRegion" = "${var.region}"
            "aws:PrincipalAccount" = "${var.account_id}"
          }
        }
      }]
  })
}

# # IAM Policy for VPC Flow Logs
# resource "aws_iam_policy" "vpc_flow_logs_policy" {
#   name        = "${var.vpc_name}-vpc-flow-logs-policy"
#   description = "IAM policy for VPC Flow Logs to write logs to CloudWatch"

#   policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [{
#       Effect = "Allow"
#       Action = [
#         "logs:CreateLogGroup",
#         "logs:CreateLogStream",
#         "logs:PutLogEvents",
#         "logs:DescribeLogGroups",
#         "logs:DescribeLogStreams"
#       ]
#       Resource = "*"
#     }]
#   })
# }

# Attach IAM Policy to Role
resource "aws_iam_role_policy_attachment" "vpc_flow_logs_attach" {
  role       = aws_iam_role.vpc_flow_logs_role.name
  policy_arn = aws_iam_policy.vpc_flow_logs_policy.arn
}

# CloudWatch Log Group for VPC Flow Logs
resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  name = "/aws/vpc/${var.vpc_name}-flow-logs"

  retention_in_days = var.flow_log_retention_days

  tags = merge(
    var.common_tags,
    tomap({
      "Name"="${var.vpc_name}-flow-logs"
    })
  )
}

# Enable VPC Flow Logs
resource "aws_flow_log" "vpc_flow_logs" {
  depends_on = [aws_vpc.vpc]
  log_destination      = aws_cloudwatch_log_group.vpc_flow_logs.arn
  log_destination_type = "cloud-watch-logs"
  traffic_type         = "ALL"
  vpc_id              = aws_vpc.vpc.id
  iam_role_arn        = aws_iam_role.vpc_flow_logs_role.arn

  tags = merge(
    var.common_tags,
    tomap({
      "Name"="${var.vpc_name}-vpc-flow-logs"
    })
  )
}

resource "aws_vpc_endpoint" "s3" {
  depends_on = [aws_vpc.vpc]
  vpc_id            = aws_vpc.vpc.id 
  service_name      = var.vpc_endpoint_service_name
  vpc_endpoint_type = var.vpc_endpoint_type

  route_table_ids = concat(
    [aws_route_table.public_rt.id],   # Single resource
    aws_route_table.private_rt[*].id  # List of resources
  )

  tags = merge(
    var.common_tags,
    tomap({
       "AWSService"="VPC Endpoint",
       "Name" = "${var.vpc_name}-s3-gateway-endpoint"
})
  )
}

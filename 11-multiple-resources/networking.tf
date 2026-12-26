resource "aws_vpc" "main" {
  # checkov:skip=CKV2_AWS_11:Flow logs add ongoing CloudWatch costs to this disposable networking demo.
  cidr_block = "10.0.0.0/16"

  tags = {
    Project = local.project
    Name    = local.project
  }
}

resource "aws_default_security_group" "main" {
  vpc_id  = aws_vpc.main.id
  ingress = []
  egress  = []
}

resource "aws_subnet" "main" {
  for_each                = var.subnet_config
  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr_block
  map_public_ip_on_launch = false

  tags = {
    Project = local.project
    Name    = "${local.project}-${each.key}"
  }
}
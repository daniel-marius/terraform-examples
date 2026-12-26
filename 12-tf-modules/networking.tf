locals {
  vpc_cidr             = "10.0.0.0/16"
  private_subnet_cidrs = ["10.0.0.0/24"]
  public_subnets_cidrs = ["10.0.128.0/24"]
}

data "aws_availability_zones" "azs" {
  # checkov:skip=CKV_AWS_394:This example discovers available zones for one public and one private subnet.
  state = "available"
}

module "vpc" {
  # checkov:skip=CKV_TF_1:This example demonstrates a version-pinned Terraform Registry module rather than a Git source.
  # checkov:skip=CKV2_AWS_11:Flow logs add ongoing CloudWatch costs to this disposable networking example.
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.5.3"

  cidr            = local.vpc_cidr
  name            = local.project_name
  azs             = data.aws_availability_zones.azs.names
  private_subnets = local.private_subnet_cidrs
  public_subnets  = local.public_subnets_cidrs

  tags = local.common_tags
}
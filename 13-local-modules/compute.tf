locals {
  project_name = "13-local-modules"
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Owner is Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-*-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "this" {
  # checkov:skip=CKV_AWS_135:The example uses t2.micro and does not enable optional EBS optimization.
  # checkov:skip=CKV2_AWS_41:The instance does not need AWS API permissions.
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t2.micro"
  subnet_id              = module.vpc.private_subnets["subnet_1"].subnet_id
  vpc_security_group_ids = [aws_security_group.instance.id]
  monitoring             = true

  root_block_device {
    encrypted = true
  }

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name    = local.project_name
    Project = local.project_name
  }
}

resource "aws_security_group" "instance" {
  name_prefix = "13-local-modules-instance-"
  description = "Private instance access within the VPC"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description = "Allow traffic from instances in this security group"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    self        = true
  }

  egress {
    description = "Allow traffic within the VPC"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [module.vpc.vpc_cidr_block]
  }
}
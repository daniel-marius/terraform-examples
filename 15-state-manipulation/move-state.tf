locals {
  ec2_names = ["instance1", "instance2"]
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

moved {
  from = aws_instance.new_list[0]
  to   = aws_instance.new_list["instance1"]
}

moved {
  from = aws_instance.new_list[1]
  to   = aws_instance.new_list["instance2"]
}

moved {
  from = aws_instance.new_list["instance1"]
  to   = aws_instance.new_final
}

moved {
  from = aws_instance.new_list["instance2"]
  to   = module.compute.aws_instance.this
}

resource "aws_instance" "new_final" {
  # checkov:skip=CKV_AWS_8:Root volume encryption and replacement behavior are outside this state-move demonstration.
  # checkov:skip=CKV_AWS_79:IMDS configuration is not the topic of this state-move demonstration.
  # checkov:skip=CKV_AWS_135:The fixed t2.micro instance profile does not support this optional EBS optimization control.
  # checkov:skip=CKV_AWS_126:Detailed monitoring is outside this state-move demonstration.
  # checkov:skip=CKV2_AWS_41:The instance does not need an attached IAM role in this state-move demonstration.
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.instance_type

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }
}

module "compute" {
  source = "./modules/compute"
  ami_id = data.aws_ami.ubuntu.id
}
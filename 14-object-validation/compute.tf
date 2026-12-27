locals {
  allowed_instance_types = ["t2.micro", "t3.micro"]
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
  # checkov:skip=CKV_AWS_88:This data-source example intentionally demonstrates a public EC2 instance.
  # checkov:skip=CKV_AWS_135:The t2.micro size is fixed for this example; avoid changing its resource profile just for this optional performance control.
  # checkov:skip=CKV2_AWS_41:The instance does not need AWS API permissions.
  ami                         = data.aws_ami.ubuntu.id
  associate_public_ip_address = true
  instance_type               = var.instance_type
  subent_id                   = aws_subnet.this[0].id

  root_block_device {
    delete_on_termination = true
    encrypted             = true
    volume_size           = 10
    volume_type           = "gp3"
  }

  metadata_options {
    http_tokens = "required"
  }

  monitoring = true

  tags = {
    CostCenter = "1234"
  }

  lifecycle {
    create_before_destroy = true

    postcondition {
      condition     = contains(local.allowed_instance_types, self.instance_type)
      error_message = "Self invalid instance type"
    }
  }
}

check "cost_center_check" {
  assert {
    condition     = can(aws_instance.this.tags.CostCenter != "")
    error_message = "Your aws instance does not have a CostCenter tag"
  }
}
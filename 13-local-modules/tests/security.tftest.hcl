mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      id    = "eu-west-1"
      names = ["eu-west-1a", "eu-west-1b", "eu-west-1c"]
    }
  }
}

run "default_security_group_denies_traffic" {
  command = apply

  module {
    source = "./networking"
  }

  variables {
    vpc_config = {
      cidr_block = "10.0.0.0/16"
      name       = "test-vpc"
    }
    subnet_config = {}
  }

  assert {
    condition     = length(aws_default_security_group.this.ingress) == 0 && length(aws_default_security_group.this.egress) == 0
    error_message = "The VPC default security group must deny ingress and egress."
  }

  assert {
    condition     = output.vpc_cidr_block == "10.0.0.0/16"
    error_message = "The module must expose the VPC CIDR for instance security rules."
  }
}

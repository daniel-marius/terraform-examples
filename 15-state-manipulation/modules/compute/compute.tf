resource "aws_instance" "this" {
  # checkov:skip=CKV_AWS_8:Root volume encryption and replacement behavior are outside this state-move demonstration.
  # checkov:skip=CKV_AWS_79:IMDS configuration is not the topic of this state-move demonstration.
  # checkov:skip=CKV_AWS_135:The fixed t2.micro instance profile does not support this optional EBS optimization control.
  # checkov:skip=CKV_AWS_126:Detailed monitoring is outside this state-move demonstration.
  # checkov:skip=CKV2_AWS_41:The instance does not need an attached IAM role in this state-move demonstration.
  ami           = var.ami_id
  instance_type = var.instance_type

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }
}
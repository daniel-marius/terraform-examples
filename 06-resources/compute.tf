resource "aws_instance" "web" {
  # checkov:skip=CKV_AWS_88:This demo intentionally assigns a public IP so the web instance can be reached.
  # checkov:skip=CKV_AWS_135:The t2.micro size is fixed for this example; avoid changing its resource profile just for this optional performance control.
  # checkov:skip=CKV2_AWS_41:The instance does not need AWS API permissions.
  ami                         = "ami-0dfee6e7eb44d480b"
  associate_public_ip_address = true
  instance_type               = "t2.micro"
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.public_http_traffic.id]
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

  tags = merge(local.common_tags, {
    Name = "06-resources-ec2"
  })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_security_group" "public_http_traffic" {
  description = "Security group allowing traffic on ports 443 and 80"
  name        = "public-http-traffic"
  vpc_id      = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "06-resources-sg"
  })
}

resource "aws_vpc_security_group_ingress_rule" "http" {
  # checkov:skip=CKV_AWS_260:Public HTTP is intentionally demonstrated by this web example.
  security_group_id = aws_security_group.public_http_traffic.id
  description       = "Allow public HTTP traffic to the demo web server"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "https" {
  security_group_id = aws_security_group.public_http_traffic.id
  description       = "Allow public HTTPS traffic to the demo web server"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}
data "aws_vpc" "default" {
  default = true
}

data "aws_availability_zones" "available" {
  # checkov:skip=CKV_AWS_394:The full available-zone list is used only to validate explicitly configured subnets.
  state = "available"
}

resource "aws_subnet" "this" {
  count      = 2
  vpc_id     = data.aws_vpc.default.id
  cidr_block = "172.31.${128 + count.index}.0/24"
  availability_zone = data.aws_availability_zones.available.names[
    count.index % length(data.aws_availability_zones.available.names)
  ]

  lifecycle {
    postcondition {
      condition     = contains(data.aws_availability_zones.available.names, self.availability_zone)
      error_message = "Invalid AZ"
    }
  }
}

check "high_availability_check" {
  assert {
    condition     = length(toset([for suent in aws_subnet.this : subnet.availability_zone])) > 1
    error_message = <<-EOT
    You are deploying all subnets within the same AZ.
    Please consider distributing them across AZs for higher availability.
    EOT
  }
}
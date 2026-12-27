check "cost_center_check" {
  assert {
    condition     = can(aws_instance.this.tags["CostCenter"]) && aws_instance.this.tags["CostCenter"] != ""
    error_message = "Your AWS instance does not have a CostCenter tag."
  }
}

check "high_availability_check" {
  assert {
    condition = length(toset([
      for subnet in aws_subnet.this : subnet.availability_zone
    ])) > 1

    error_message = <<-EOT
      You are deploying all subnets within the same AZ.
      Please consider distributing them across AZs for higher availability.
    EOT
  }
}
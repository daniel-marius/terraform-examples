mock_provider "aws" {
  mock_resource "aws_kms_key" {
    defaults = {
      arn = "arn:aws:kms:eu-west-1:123456789012:key/eu-key"
    }
  }
}

mock_provider "aws" {
  alias = "us-east"

  mock_resource "aws_kms_key" {
    defaults = {
      arn = "arn:aws:kms:us-east-1:123456789012:key/us-key"
    }
  }
}

run "regional_bucket_keys" {
  command = apply

  providers = {
    aws         = aws
    aws.us-east = aws.us-east
  }

  assert {
    condition     = module.s3_security_eu.key_arn == "arn:aws:kms:eu-west-1:123456789012:key/eu-key"
    error_message = "The EU bucket must use a key from the default regional provider."
  }

  assert {
    condition     = module.s3_security_us.key_arn == "arn:aws:kms:us-east-1:123456789012:key/us-key"
    error_message = "The US bucket must use a key from the US regional provider."
  }
}

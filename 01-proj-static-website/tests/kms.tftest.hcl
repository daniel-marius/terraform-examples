mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_partition" {
    defaults = {
      partition = "aws"
    }
  }
}

mock_provider "random" {}

run "website_key_policy" {
  command = apply

  assert {
    condition = one([
      for statement in jsondecode(aws_kms_key.s3files.policy).Statement : statement
      if statement.Sid == "EnableIAMUserPermissions"
    ]).Principal.AWS == "arn:aws:iam::123456789012:root"
    error_message = "The key policy must delegate access to the owning account."
  }

  assert {
    condition = one([
      for statement in jsondecode(aws_kms_key.s3files.policy).Statement : statement
      if statement.Sid == "AllowCloudFrontDecrypt"
      ]) == {
      Sid       = "AllowCloudFrontDecrypt"
      Effect    = "Allow"
      Principal = { Service = "cloudfront.amazonaws.com" }
      Action    = "kms:Decrypt"
      Resource  = "*"
      Condition = { StringEquals = { "AWS:SourceArn" = aws_cloudfront_distribution.static_website.arn } }
    }
    error_message = "Only the website distribution should be allowed to decrypt through CloudFront."
  }

  assert {
    condition     = one(one(aws_s3_bucket_server_side_encryption_configuration.static_website.rule).apply_server_side_encryption_by_default).kms_master_key_id == aws_kms_key.s3files.arn
    error_message = "The website bucket must use its customer-managed KMS key."
  }
}

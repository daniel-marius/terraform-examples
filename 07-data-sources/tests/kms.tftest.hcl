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

run "bucket_key_policy" {
  command = apply

  assert {
    condition = one(jsondecode(aws_kms_key.s3files.policy).Statement) == {
      Sid       = "EnableIAMUserPermissions"
      Effect    = "Allow"
      Principal = { AWS = "arn:aws:iam::123456789012:root" }
      Action    = "kms:*"
      Resource  = "*"
    }
    error_message = "The key policy must delegate access to the owning account."
  }

  assert {
    condition     = one(one(aws_s3_bucket_server_side_encryption_configuration.public_read_bucket.rule).apply_server_side_encryption_by_default).kms_master_key_id == aws_kms_key.s3files.arn
    error_message = "The bucket must use its customer-managed KMS key."
  }
}

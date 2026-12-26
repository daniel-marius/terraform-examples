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

run "bucket_security" {
  command = apply

  variables {
    bucket_id  = "source-bucket"
    bucket_arn = "arn:aws:s3:::source-bucket"
  }

  assert {
    condition     = one(one(aws_s3_bucket_server_side_encryption_configuration.source.rule).apply_server_side_encryption_by_default).kms_master_key_id == aws_kms_key.s3files.arn
    error_message = "The source bucket must use the module's customer-managed KMS key."
  }

  assert {
    condition     = aws_s3_bucket_logging.source.bucket == "source-bucket" && aws_s3_bucket_logging.source.target_bucket == aws_s3_bucket.logs.id && aws_s3_bucket_logging.source.target_prefix == "access-logs/"
    error_message = "The source bucket must send access logs to the dedicated log bucket."
  }

  assert {
    condition = one(jsondecode(aws_s3_bucket_policy.logs.policy).Statement) == {
      Sid       = "AllowS3ServerAccessLogs"
      Effect    = "Allow"
      Principal = { Service = "logging.s3.amazonaws.com" }
      Action    = "s3:PutObject"
      Resource  = "${aws_s3_bucket.logs.arn}/access-logs/*"
      Condition = {
        ArnLike      = { "aws:SourceArn" = "arn:aws:s3:::source-bucket" }
        StringEquals = { "aws:SourceAccount" = "123456789012" }
      }
    }
    error_message = "Only the source bucket's S3 logging service may deliver to the log prefix."
  }

  assert {
    condition     = one(one(aws_s3_bucket_server_side_encryption_configuration.logs.rule).apply_server_side_encryption_by_default).sse_algorithm == "AES256"
    error_message = "The log destination must use SSE-S3 so S3 can deliver access logs."
  }
}

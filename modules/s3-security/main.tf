terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 6.0"
    }
  }
}

variable "bucket_id" {
  type        = string
  description = "ID of the source bucket."
}

variable "bucket_arn" {
  type        = string
  description = "ARN of the source bucket."
}

variable "cloudfront_distribution_arn" {
  type        = string
  description = "CloudFront distribution allowed to decrypt source objects, if any."
  default     = null
}

data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

resource "aws_kms_key" "s3files" {
  description             = "KMS key for S3 Files encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      [{
        Sid       = "EnableIAMUserPermissions"
        Effect    = "Allow"
        Principal = { AWS = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root" }
        Action    = "kms:*"
        Resource  = "*"
      }],
      var.cloudfront_distribution_arn == null ? [] : [{
        Sid       = "AllowCloudFrontDecrypt"
        Effect    = "Allow"
        Principal = { Service = "cloudfront.amazonaws.com" }
        Action    = "kms:Decrypt"
        Resource  = "*"
        Condition = {
          StringEquals = { "AWS:SourceArn" = var.cloudfront_distribution_arn }
        }
      }]
    )
  })
}

resource "aws_s3_bucket_server_side_encryption_configuration" "source" {
  bucket = var.bucket_id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.s3files.arn
      sse_algorithm     = "aws:kms"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket" "logs" {
  # checkov:skip=CKV_AWS_18:Logging the log destination would produce recursive logs.
  # checkov:skip=CKV_AWS_145:S3 server access log destinations must use SSE-S3 rather than SSE-KMS.
  # checkov:skip=CKV2_AWS_62:This log destination has no event-driven processing use case.
  # checkov:skip=CKV_AWS_144:Cross-region replication is outside this example.
  bucket_prefix = "tf-access-logs-"
}

resource "aws_s3_bucket_public_access_block" "logs" {
  bucket                  = aws_s3_bucket.logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "logs" {
  bucket = aws_s3_bucket.logs.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "logs" {
  bucket = aws_s3_bucket.logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "logs" {
  bucket = aws_s3_bucket.logs.id

  rule {
    id     = "abort-incomplete-uploads"
    status = "Enabled"

    filter {}

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

resource "aws_s3_bucket_policy" "logs" {
  bucket = aws_s3_bucket.logs.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AllowS3ServerAccessLogs"
      Effect    = "Allow"
      Principal = { Service = "logging.s3.amazonaws.com" }
      Action    = "s3:PutObject"
      Resource  = "${aws_s3_bucket.logs.arn}/access-logs/*"
      Condition = {
        ArnLike      = { "aws:SourceArn" = var.bucket_arn }
        StringEquals = { "aws:SourceAccount" = data.aws_caller_identity.current.account_id }
      }
    }]
  })
}

resource "aws_s3_bucket_logging" "source" {
  bucket        = var.bucket_id
  target_bucket = aws_s3_bucket.logs.id
  target_prefix = "access-logs/"

  depends_on = [aws_s3_bucket_policy.logs]
}

output "key_arn" {
  description = "ARN of the source bucket's customer-managed KMS key."
  value       = aws_kms_key.s3files.arn
}

output "key_policy" {
  description = "Policy attached to the source bucket's KMS key."
  value       = aws_kms_key.s3files.policy
}

output "log_bucket_id" {
  description = "ID of the access-log destination bucket."
  value       = aws_s3_bucket.logs.id
}

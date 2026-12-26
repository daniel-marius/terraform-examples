terraform {
  required_version = "~> 1.7"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-west-1"
}

provider "aws" {
  region = "us-east-1"
  alias  = "us-east"
}

resource "aws_s3_bucket" "eu_west_1" {
  # checkov:skip=CKV_AWS_18:Access logging is not configured for this disposable provider example.
  # checkov:skip=CKV2_AWS_62:This example has no event-driven processing use case.
  # checkov:skip=CKV2_AWS_61:Retention policy is intentionally left to the bucket owner.
  # checkov:skip=CKV_AWS_144:Cross-region replication is outside this provider example.
  bucket = "some-random-bucket-name-aosdhfoadhfu"
}

resource "aws_s3_bucket" "us_east_1" {
  # checkov:skip=CKV_AWS_18:Access logging is not configured for this disposable provider example.
  # checkov:skip=CKV2_AWS_62:This example has no event-driven processing use case.
  # checkov:skip=CKV2_AWS_61:Retention policy is intentionally left to the bucket owner.
  # checkov:skip=CKV_AWS_144:Cross-region replication is outside this provider example.
  bucket   = "some-random-bucket-name-18736481364"
  provider = aws.us-east
}

resource "aws_s3_bucket_public_access_block" "eu_west_1" {
  bucket                  = aws_s3_bucket.eu_west_1.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "us_east_1" {
  bucket                  = aws_s3_bucket.us_east_1.id
  provider                = aws.us-east
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "eu_west_1" {
  bucket = aws_s3_bucket.eu_west_1.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_versioning" "us_east_1" {
  bucket   = aws_s3_bucket.us_east_1.id
  provider = aws.us-east

  versioning_configuration {
    status = "Enabled"
  }
}

data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

resource "aws_kms_key" "s3files" {
  description             = "KMS key for S3 Files encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "EnableIAMUserPermissions"
      Effect    = "Allow"
      Principal = { AWS = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root" }
      Action    = "kms:*"
      Resource  = "*"
    }]
  })
}

resource "aws_s3_bucket_server_side_encryption_configuration" "eu_west_1" {
  bucket = aws_s3_bucket.eu_west_1.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.s3files.arn
      sse_algorithm     = "aws:kms"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "us_east_1" {
  bucket   = aws_s3_bucket.us_east_1.id
  provider = aws.us-east

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.s3files.arn
      sse_algorithm     = "aws:kms"
    }
    bucket_key_enabled = true
  }
}
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.37.0"
    }
  }
}

resource "aws_s3_bucket" "my_bucket" {
  # checkov:skip=CKV2_AWS_62:This example has no event-driven processing use case.
  # checkov:skip=CKV2_AWS_61:Retention policy is intentionally left to the bucket owner.
  # checkov:skip=CKV_AWS_144:Cross-region replication is outside this single-bucket example.
  bucket = var.bucket_name
}

resource "aws_s3_bucket_public_access_block" "my_bucket" {
  bucket                  = aws_s3_bucket.my_bucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "my_bucket" {
  bucket = aws_s3_bucket.my_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

moved {
  from = aws_kms_key.s3files
  to   = module.s3_security.aws_kms_key.s3files
}

moved {
  from = aws_s3_bucket_server_side_encryption_configuration.my_bucket
  to   = module.s3_security.aws_s3_bucket_server_side_encryption_configuration.source
}

module "s3_security" {
  source     = "../modules/s3-security"
  bucket_id  = aws_s3_bucket.my_bucket.id
  bucket_arn = aws_s3_bucket.my_bucket.arn
}

data "aws_s3_bucket" "my_external_bucket" {
  bucket = "not-managed-by-us"
}

variable "bucket_name" {
  type        = string
  description = "My bucket"
  default     = "my_default_bucket"
}

output "bucket_id" {
  value = aws_s3_bucket.my_bucket.id
}

locals {
  local_example = "This is local variable"
}
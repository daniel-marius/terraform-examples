resource "random_id" "project_bucket_suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "project_bucket" {
  # checkov:skip=CKV2_AWS_62:This example has no event-driven processing use case.
  # checkov:skip=CKV2_AWS_61:Retention policy is intentionally left to the bucket owner.
  # checkov:skip=CKV_AWS_144:Cross-region replication is outside this single-region example.
  bucket = "${local.project}-${random_id.project_bucket_suffix.hex}"

  tags = local.common_tags
}

resource "aws_s3_bucket_public_access_block" "project_bucket" {
  bucket                  = aws_s3_bucket.project_bucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "project_bucket" {
  bucket = aws_s3_bucket.project_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

moved {
  from = aws_kms_key.s3files
  to   = module.s3_security.aws_kms_key.s3files
}

moved {
  from = aws_s3_bucket_server_side_encryption_configuration.project_bucket
  to   = module.s3_security.aws_s3_bucket_server_side_encryption_configuration.source
}

module "s3_security" {
  source     = "../modules/s3-security"
  bucket_id  = aws_s3_bucket.project_bucket.id
  bucket_arn = aws_s3_bucket.project_bucket.arn
}
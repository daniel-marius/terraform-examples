resource "aws_s3_bucket" "remote_state" {
  # checkov:skip=CKV2_AWS_62:Event notifications are outside this import-state demo.
  # checkov:skip=CKV_AWS_18:S3 access logging adds setup and storage costs to this disposable demo.
  # checkov:skip=CKV_AWS_144:Cross-region replication is outside this single-region import demo.
  # checkov:skip=CKV2_AWS_61:The lifecycle of objects in this demo is intentionally managed by the bucket owner.
  # checkov:skip=CKV_AWS_145:Customer-managed KMS encryption adds cost and setup outside this import demo.
  # checkov:skip=CKV_AWS_21:Bucket versioning is not needed for this state-import demonstration.
  bucket = "my-bucket"
  tags = {
    ManagedBy = "Terraform"
  }
}

import {
  to = aws_s3_bucket_public_access_block.remote_state
  id = aws_s3_bucket.remote_state.bucket
}

resource "aws_s3_bucket_public_access_block" "remote_state" {
  bucket = aws_s3_bucket.remote_state.bucket

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
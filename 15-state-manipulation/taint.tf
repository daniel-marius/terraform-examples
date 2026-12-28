resource "aws_s3_bucket" "tainted" {
  # checkov:skip=CKV2_AWS_62:Event notifications are outside this replacement-state demo.
  # checkov:skip=CKV_AWS_18:S3 access logging adds setup and storage costs to this disposable demo.
  # checkov:skip=CKV_AWS_144:Cross-region replication is outside this single-region replacement demo.
  # checkov:skip=CKV2_AWS_61:The lifecycle of objects in this demo is intentionally managed by the bucket owner.
  # checkov:skip=CKV_AWS_145:Customer-managed KMS encryption adds cost and setup outside this replacement demo.
  # checkov:skip=CKV_AWS_21:Bucket versioning is not needed for this state-replacement demonstration.
  bucket = "my-tainted-bucket-19384981jhahds"
}

resource "aws_s3_bucket_public_access_block" "from_tainted" {
  bucket = aws_s3_bucket.tainted.bucket

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


resource "aws_vpc" "this" {
  # checkov:skip=CKV2_AWS_11:Flow logs add ongoing CloudWatch costs to this disposable state demo.
  cidr_block = "10.0.0.0/16"
}

resource "aws_default_security_group" "this" {
  vpc_id = aws_vpc.this.id

  ingress = []
  egress  = []
}

resource "aws_subnet" "this" {
  vpc_id     = aws_vpc.this.id
  cidr_block = "10.0.0.0/24"
}
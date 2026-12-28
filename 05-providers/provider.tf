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
  # checkov:skip=CKV2_AWS_62:This example has no event-driven processing use case.
  # checkov:skip=CKV2_AWS_61:Retention policy is intentionally left to the bucket owner.
  # checkov:skip=CKV_AWS_144:Cross-region replication is outside this provider example.
  bucket = "some-random-bucket-name-aosdhfoadhfu"
}

resource "aws_s3_bucket" "us_east_1" {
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

moved {
  from = aws_kms_key.s3files
  to   = module.s3_security_eu.aws_kms_key.s3files
}

moved {
  from = aws_s3_bucket_server_side_encryption_configuration.eu_west_1
  to   = module.s3_security_eu.aws_s3_bucket_server_side_encryption_configuration.source
}

moved {
  from = aws_s3_bucket_server_side_encryption_configuration.us_east_1
  to   = module.s3_security_us.aws_s3_bucket_server_side_encryption_configuration.source
}

module "s3_security_eu" {
  source     = "../modules/s3-security"
  bucket_id  = aws_s3_bucket.eu_west_1.id
  bucket_arn = aws_s3_bucket.eu_west_1.arn
}

module "s3_security_us" {
  source = "../modules/s3-security"
  providers = {
    aws = aws.us-east
  }
  bucket_id  = aws_s3_bucket.us_east_1.id
  bucket_arn = aws_s3_bucket.us_east_1.arn
}
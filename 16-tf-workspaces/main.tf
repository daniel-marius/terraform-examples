locals {
  allowed_workspaces = ["dev", "stage", "prod"]

  workspace_settings = {
    dev = {
      bucket_versioning = true
      retention_days    = 30
    }
    stage = {
      bucket_versioning = true
      retention_days    = 90
    }
    prod = {
      bucket_versioning = true
      retention_days    = 365
    }
  }

  settings = try(local.workspace_settings[terraform.workspace], local.workspace_settings.dev)
}

check "workspace_name" {
  assert {
    condition     = contains(local.allowed_workspaces, terraform.workspace)
    error_message = "Terraform workspace must be dev, stage, or prod."
  }
}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

#checkov:skip=CKV_AWS_18:S3 access logging is outside this workspace-name demonstration.
#checkov:skip=CKV_AWS_144:Cross-region replication is not required for this disposable example.
#checkov:skip=CKV2_AWS_62:S3 event notifications are intentionally not configured in this small example.
resource "aws_s3_bucket" "workspace" {
  bucket = "terraform-workspace-${terraform.workspace}-${random_id.bucket_suffix.hex}"

  tags = {
    Name        = "terraform-workspace-${terraform.workspace}"
    Environment = terraform.workspace
    ManagedBy   = "Terraform"
  }
}

resource "aws_s3_bucket_versioning" "workspace" {
  bucket = aws_s3_bucket.workspace.id

  versioning_configuration {
    status = local.settings.bucket_versioning ? "Enabled" : "Suspended"
  }
}

data "aws_caller_identity" "current" {}

resource "aws_kms_key" "workspace_bucket" {
  description         = "KMS key for the workspace S3 bucket"
  enable_key_rotation = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "EnableAccountAdministration"
      Effect    = "Allow"
      Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
      Action    = "kms:*"
      Resource  = "*"
    }]
  })

  tags = {
    Environment = terraform.workspace
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "workspace" {
  bucket = aws_s3_bucket.workspace.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.workspace_bucket.arn
      sse_algorithm     = "aws:kms"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "workspace" {
  bucket = aws_s3_bucket.workspace.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "workspace" {
  bucket = aws_s3_bucket.workspace.id

  rule {
    id     = "expire-old-objects"
    status = "Enabled"

    expiration {
      days = local.settings.retention_days
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }

    filter {}
  }
}

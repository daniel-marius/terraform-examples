output "workspace" {
  description = "The active Terraform workspace"
  value       = terraform.workspace
}

output "bucket_name" {
  description = "The workspace-specific S3 bucket name"
  value       = aws_s3_bucket.workspace.id
}

output "bucket_retention_days" {
  description = "Object retention for the active workspace"
  value       = local.settings.retention_days
}

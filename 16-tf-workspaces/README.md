# Terraform Workspaces with AWS

This example demonstrates one Terraform configuration deployed into separate `dev`, `stage`, and `prod` workspaces. The active workspace changes the S3 bucket name, retention period, and resource tags.

## What it creates

- A workspace-specific S3 bucket
- Bucket versioning
- AWS KMS encryption
- Public access blocking
- S3 access logging through a dedicated log bucket
- S3 EventBridge notifications
- Workspace-specific object retention
- Workspace and bucket name outputs

A `check` block validates that the selected workspace is `dev`, `stage`, or `prod`. Cross-region replication is not configured for this disposable workspace example.

## Run locally

```bash
cd 16-tf-workspaces
terraform init

terraform workspace new dev
terraform apply
terraform workspace select dev
terraform workspace show

terraform workspace new stage
terraform apply

terraform workspace new prod
terraform apply

terraform workspace select dev
terraform destroy
```

With the local backend, Terraform stores state separately under `.terraform.tfstate.d/<workspace>/terraform.tfstate`.

Workspace names are available in Terraform as `terraform.workspace`. Use them for small configuration differences such as names, tags, and retention. For substantially different infrastructure, separate configurations or modules are usually safer.

## Remote state

A separate `backend.tf.example` shows an S3 remote backend. Rename it to `backend.tf` after replacing the bucket and DynamoDB table names:

```bash
cp backend.tf.example backend.tf
terraform init
```

Do not put `terraform.workspace` directly inside backend configuration. Terraform resolves backend settings before selecting a workspace. The S3 backend instead isolates workspaces through `workspace_key_prefix` and `key`.

For example, `dev` and `prod` use separate state locations under the configured S3 backend prefix.

## Inputs and outputs

| Name | Description | Default |
| --- | --- | --- |
| `aws_region` | AWS region | `eu-west-1` |

| Name | Description |
| --- | --- |
| `workspace` | Active workspace name |
| `bucket_name` | Workspace-specific bucket name |
| `bucket_retention_days` | Retention period for the active workspace |

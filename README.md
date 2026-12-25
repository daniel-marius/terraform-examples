# Terraform Examples

A collection of small Terraform examples covering core infrastructure-as-code
concepts, from a first AWS project to variables, expressions, functions, and
multiple resources.

## Prerequisites

- Terraform 1.7 or newer
- An AWS account and configured AWS credentials
- AWS CLI credentials or environment variables with permission to create the
  resources in the selected region

Check your local setup before running an example:

```bash
terraform version
aws sts get-caller-identity
```

## Examples

| Directory | Topic |
| --- | --- |
| `01-benefits-iac` | Introduction to infrastructure-as-code |
| `01-proj-static-website` | Static website hosted in Amazon S3 |
| `02-hcl` | Terraform HCL syntax and basic blocks |
| `03-first-tf-project` | First Terraform AWS project |
| `04-backend` | Remote S3 state backend |
| `05-providers` | Multiple AWS provider configurations |
| `06-resources` | VPC, subnet, security group, and EC2 resources |
| `07-data-sources` | AWS data sources and policy documents |
| `08-input-vars-locals-output` | Input variables, locals, and outputs |
| `09-expressions` | Lists, maps, operators, and splat expressions |
| `10-functions` | Built-in Terraform functions |
| `11-multiple-resources` | Creating resources from lists and maps |

The static website example publishes objects through a private S3 bucket and
CloudFront using HTTPS; direct public S3 access is blocked.

## Running an Example

Change to a directory and initialize Terraform:

```bash
cd 03-first-tf-project
terraform init
```

Review the proposed changes before applying them:

```bash
terraform plan
terraform apply
```

Remove example infrastructure when you no longer need it:

```bash
terraform destroy
```

Format all Terraform files recursively:

```bash
make fmt
```

> [!WARNING]
> Some examples create billable AWS resources, configure public network access,
> or use fixed bucket names. Review each example and the AWS provider region
> before running `terraform apply`.

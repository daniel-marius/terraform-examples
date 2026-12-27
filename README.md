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

| Directory                       | Topic                                                   |
| ------------------------------- | ------------------------------------------------------- |
| `01-benefits-iac`             | Introduction to infrastructure-as-code                  |
| `01-proj-static-website`      | Static website hosted in Amazon S3                      |
| `02-hcl`                      | Terraform HCL syntax and basic blocks                   |
| `02-proj-iam-users`           | IAM users, console login profiles, and assumable roles  |
| `03-first-tf-project`         | First Terraform AWS project                             |
| `04-backend`                  | Remote S3 state backend                                 |
| `05-providers`                | Multiple AWS provider configurations                    |
| `06-resources`                | VPC, subnet, security group, and EC2 resources          |
| `07-data-sources`             | AWS data sources and policy documents                   |
| `08-input-vars-locals-output` | Input variables, locals, and outputs                    |
| `09-expressions`              | Lists, maps, operators, and splat expressions           |
| `10-functions`                | Built-in Terraform functions                            |
| `11-multiple-resources`       | Creating resources from lists and maps                  |
| `12-tf-modules`               | VPC and EC2 modules from the Terraform Registry         |
| `13-local-modules`            | Local networking module with public and private subnets |
| `14-object-validation`        | Precondition, Postcondition, Check Blocks               |

The static website example publishes objects through a private S3 bucket and
CloudFront using HTTPS; direct public S3 access is blocked.

The customer-managed S3 KMS keys delegate authorization to IAM in the owning
AWS account. Grant the relevant IAM identities KMS permissions to use them.
The website key also permits its CloudFront distribution to decrypt objects;
changing default bucket encryption does not re-encrypt existing objects.
Customer-managed keys incur AWS charges and are scheduled for deletion 30 days
after `terraform destroy`; preserve keys needed to read retained object versions.

The shared `modules/s3-security` module also creates a private S3 access-log
bucket per source bucket, in the same account and Region. S3 log delivery
requires SSE-S3 encryption on the destination. Log storage and versioning incur
charges; logs are not automatically expired, and nonempty log buckets must be
emptied before Terraform can destroy them. Server access logging is best effort.

Existing example keys and bucket encryption configurations are moved into the
module in Terraform state; review `terraform plan` before applying. The
multi-region provider example now creates a separate KMS key for the US bucket.
Keep old keys available for any existing objects encrypted with them.

## Local Networking Module

The `13-local-modules` example calls the local `networking` module to create a
VPC and public and private subnets, then launches an EC2 instance in a private
subnet. It also outputs the VPC ID and subnet IDs and Availability Zones.
Initialize it from the example root:

```bash
terraform -chdir=13-local-modules init
terraform -chdir=13-local-modules validate
```

Subnet Availability Zones are configured in `13-local-modules/networking.tf`
and must be available in the configured region. Private subnets in this example
have no NAT gateway or internet route. The instance's security group permits
traffic from its own group and outbound traffic within the VPC; the VPC default
security group denies all traffic. Detailed EC2 monitoring incurs AWS charges.

## IAM Users and Roles Example

The `02-proj-iam-users` example reads `user-roles.yaml` to create IAM users and
assign them to roles. Each role's trust policy lists the users allowed to assume
it; the AWS managed policies in `roles.tf` provide permissions only after the
user assumes the role. The `admin` role includes administrator access, so review
the role assignments and policies before applying. Each defined role must have
at least one assigned user, and role names in the YAML must match `roles.tf`.

The example also creates console login profiles with generated passwords and
requires a password reset on first login. The `passwords` output is marked
sensitive, but passwords are stored in plaintext in Terraform state. Protect
state and any backups or plans containing secrets, and distribute passwords
securely. `terraform output -json passwords` reveals them: run it only in a
secure environment. For production human access, prefer IAM Identity Center and
require MFA rather than relying on long-lived IAM users.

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

Format Terraform files recursively:

```bash
make format
```

To check formatting without changing files, run `terraform fmt -check -recursive`.

Run Terraform tests in all examples from the repository root. Initialize each
example containing tests first; mocked providers still require provider schemas:

```bash
terraform -chdir=01-proj-static-website init
terraform -chdir=02-proj-iam-users init
terraform -chdir=05-providers init
terraform -chdir=07-data-sources init
terraform -chdir=13-local-modules init
terraform -chdir=modules/s3-security init
make test
```

## Continuous Integration

The Terraform CI workflow runs on pushes, pull requests targeting `main`, and
manual dispatch. It checks Terraform formatting, scans the repository with
Checkov, and runs mocked tests. A tfsec job scans all example directories and
uploads a SARIF report to GitHub code scanning. Checkov findings fail its job;
tfsec runs in soft-fail mode and reports findings without failing the scan step.
SARIF upload requires code scanning to be available and enabled for the repository.

Some Checkov policies require deployment-specific decisions or production
services that are outside these learning examples. Any intentional exceptions
are documented on the affected Terraform resource; review and reassess them
before adapting an example for production.

The workflow does not run `terraform validate`, `plan`, or `apply`; run those
locally as appropriate for each example.

> [!WARNING]
> Some examples create billable AWS resources, configure public network access,
> or use fixed bucket names. Review each example and the AWS provider region
> before running `terraform apply`.

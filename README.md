# Terraform Examples

A hands-on collection of small Terraform configurations covering
infrastructure-as-code concepts, from the first AWS resources through modules,
state management, testing, and validation.

Most examples target AWS and should be treated as learning exercises rather
than production-ready deployments.

## Prerequisites

- Terraform 1.7 or newer
- An AWS account and configured AWS credentials
- AWS CLI credentials or environment variables with permission to create
  resources in the selected region
- Terraform providers are downloaded during `terraform init`

Check your local setup before running an example:

```bash
terraform version
aws sts get-caller-identity
```

## Examples

| Directory                       | Topic                                                       |
| ------------------------------- | ----------------------------------------------------------- |
| `01-benefits-iac`             | Introduction to infrastructure as code                      |
| `01-proj-static-website`      | Static website hosted in Amazon S3 and CloudFront           |
| `02-hcl`                      | Terraform HCL syntax and basic blocks                       |
| `02-proj-iam-users`           | IAM users, console profiles, and assumable roles            |
| `03-first-tf-project`         | First Terraform AWS project                                 |
| `03-proj-import-lambda`       | Importing an existing Lambda function and related resources |
| `04-proj-rds-module`          | Custom RDS module                                           |
| `04-backend`                  | Remote S3 state backend                                     |
| `05-providers`                | Multiple AWS provider configurations                        |
| `06-resources`                | VPC, subnet, security group, and EC2 resources              |
| `07-data-sources`             | AWS data sources and policy documents                       |
| `08-input-vars-locals-output` | Input variables, locals, and outputs                        |
| `09-expressions`              | Lists, maps, operators, and splat expressions               |
| `10-functions`                | Built-in Terraform functions                                |
| `11-multiple-resources`       | Creating resources from lists and maps                      |
| `12-tf-modules`               | VPC and EC2 modules from the Terraform Registry             |
| `13-local-modules`            | Local networking module with public and private subnets     |
| `14-object-validation`        | Preconditions, postconditions, and check blocks             |
| `15-state-manipulation`       | Importing, moving, removing, and tainting state             |
| `16-tf-workspaces`            | Isolated AWS S3 environments using Terraform workspaces     |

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

## Lambda Import Example

The `03-proj-import-lambda` example imports an existing Lambda function and
the AWS resources used by it into Terraform state:

- The Lambda function `manually-created-lambda`
- Its CloudWatch log group `/aws/lambda/manually-created-lambda`
- The IAM role `manually-created-lambda-role-apq5o1ty`
- The custom IAM execution policy
- A public Lambda function URL and its invoke permission

The project uses import blocks, so initializing and planning the configuration
shows the resources that Terraform will add to state and any configuration
changes needed to match AWS:

```bash
terraform -chdir=03-proj-import-lambda init
terraform -chdir=03-proj-import-lambda plan
terraform -chdir=03-proj-import-lambda apply
```

To perform the imports explicitly instead of using the import blocks, run:

```bash
terraform -chdir=03-proj-import-lambda import \
  aws_lambda_function.this manually-created-lambda

terraform -chdir=03-proj-import-lambda import \
  aws_cloudwatch_log_group.lambda /aws/lambda/manually-created-lambda

terraform -chdir=03-proj-import-lambda import \
  aws_iam_role.lambda_execution_role \
  manually-created-lambda-role-apq5o1ty

terraform -chdir=03-proj-import-lambda import \
  aws_iam_policy.lambda_execution \
  arn:aws:iam::905418111066:policy/service-role/AWSLambdaBasicExecutionRole-8659e564-50c0-4e55-bc87-330c6cf096b2
```

The role and policy ARNs are account-specific. Replace the policy ARN and
function, log group, or role names with values from the AWS account being
imported. Import blocks for the IAM role and policy, CloudWatch log group, and
Lambda function in this example already contain the corresponding IDs.

To generate Terraform configuration from existing AWS resources, add a temporary
`import` block for a resource that is not yet declared, then run:

```bash
terraform -chdir=03-proj-import-lambda plan \
  -generate-config-out=generated.tf
```

Terraform imports the resource and writes generated configuration to
`generated.tf`. Move the generated resource block into the appropriate Terraform
file, review it, and initialize or apply again. Do not commit generated
credentials or account-specific values until they have been checked.

This is mainly useful when the resource configuration has not been written yet.
It is not needed for this example's existing Lambda, CloudWatch, IAM role, or
IAM policy declarations because they already have import blocks.

After importing, review the complete plan and inspect the Lambda resources in
state:

```bash
terraform -chdir=03-proj-import-lambda plan
terraform -chdir=03-proj-import-lambda state list
terraform -chdir=03-proj-import-lambda state show aws_lambda_function.this
terraform -chdir=03-proj-import-lambda state show \
  aws_iam_role.lambda_execution_role
terraform -chdir=03-proj-import-lambda state show \
  aws_iam_policy.lambda_execution
terraform -chdir=03-proj-import-lambda state show \
  aws_cloudwatch_log_group.lambda
```

The Lambda function URL and invoke permission do not have import blocks in this
example. Review their planned creation with `terraform plan`; import or manage
any pre-existing versions separately if they already exist in AWS.

## Terraform Workspaces

The `16-tf-workspaces` example demonstrates one configuration deployed through
`dev`, `stage`, and `prod` workspaces. `terraform.workspace` controls the S3
bucket name, environment tags, versioning behavior, and object retention period.
A check block rejects workspace names outside the three supported environments.

```bash
terraform -chdir=16-tf-workspaces init
terraform -chdir=16-tf-workspaces workspace new dev
terraform -chdir=16-tf-workspaces workspace select dev
terraform -chdir=16-tf-workspaces plan
```

The example creates a private, KMS-encrypted S3 bucket with public access blocked,
access logging, EventBridge notifications, and lifecycle expiration configured.
Cross-region replication remains outside this workspace-name demonstration.
With the local backend, each workspace uses isolated state. An S3 remote-backend example is included in
`backend.tf.example`; it uses `workspace_key_prefix` for workspace isolation
without trying to interpolate `terraform.workspace` into backend configuration.

## State Manipulation

The `15-state-manipulation` example demonstrates common Terraform state
operations:

- Import an existing S3 public access block by linking it to its bucket and
  declaring the `aws_s3_bucket_public_access_block` resource with an `import`
  block.
- Move EC2 instances between list indexes, resource addresses, and a child
  module with `moved` blocks.
- Use `removed` blocks to control whether a resource is removed from state and
  optionally destroyed.
- Practice the taint-and-replace workflow with representative S3, VPC, and
  subnet resources.

Review `terraform plan` before and after each state operation. Import and state
moves update Terraform state without the same lifecycle as a normal resource
creation; `removed` blocks and tainted resources can otherwise leave objects
behind or recreate infrastructure unexpectedly.

Useful Terraform commands for this section:

```bash
# Preview the state changes
terraform -chdir=15-state-manipulation plan

# Import an existing S3 public access block
terraform -chdir=15-state-manipulation import \
  aws_s3_bucket_public_access_block.remote_state my-bucket

# Move a resource address using configuration declared in moved blocks
terraform -chdir=15-state-manipulation state list
terraform -chdir=15-state-manipulation plan

# Remove a resource from state and conditionally destroy it using the removed block
terraform -chdir=15-state-manipulation apply

# Taint a resource; the next apply will replace it
terraform -chdir=15-state-manipulation taint aws_s3_bucket.tainted

# Or use the recommended replacement flag without changing the resource's state taint
terraform -chdir=15-state-manipulation apply \
  -replace=aws_s3_bucket.tainted

# Inspect state after an operation
terraform -chdir=15-state-manipulation state list
terraform -chdir=15-state-manipulation state show aws_s3_bucket.tainted
```

Before importing an existing object, confirm that its real identifier matches
the `id` used in `import.tf`. For removal, review `remove.tf` and the `destroy`
setting in the `removed` block before applying. Use `-replace` when possible;
`terraform taint` is a legacy workflow and may not be available or preferred in
newer Terraform releases.

## Running an Example

Change to an example directory and initialize Terraform:

```bash
cd 03-first-tf-project
terraform init
```

Review and apply the proposed infrastructure changes:

```bash
terraform plan
terraform apply
```

Use `terraform -chdir=<directory> <command>` to run a command without changing
your shell's working directory. For example:

```bash
terraform -chdir=13-local-modules init
terraform -chdir=13-local-modules plan
```

When an example is no longer needed, remove the resources it created:

```bash
terraform -chdir=03-first-tf-project destroy
```

## Formatting and Tests

Format all Terraform files recursively:

```bash
make format
```

Check formatting without changing files:

```bash
terraform fmt -check -recursive
```

Initialize each example that has Terraform tests before running the test suite.
Mocked providers still require their provider schemas:

```bash
terraform -chdir=01-proj-static-website init
terraform -chdir=02-proj-iam-users init
terraform -chdir=05-providers init
terraform -chdir=07-data-sources init
terraform -chdir=13-local-modules init
terraform -chdir=modules/s3-security init
make test
```

`make test` searches for `.tftest.hcl` or `.tftest.json` files in example roots
and `tests/` directories, then runs `terraform test` once from each matching
configuration.

## Continuous Integration

The Terraform CI workflow runs for pushes, pull requests targeting `main`, and
manual dispatch. It has two jobs:

- **Run Trivy Terraform security scan** checks the repository with the Trivy
  Terraform configuration scanner and reports LOW, MEDIUM, HIGH, and CRITICAL
  findings as a table. The workflow skips `.terraform` downloaded provider and
  module caches, sets downloaded Terraform modules to be excluded, and uses
  [.trivyignore](.trivyignore) for intentional exceptions in disposable
  learning examples.
- **Terraform formatting, validation and Checkov** checks formatting recursively,
  initializes and validates the repository's root configuration, and runs
  Checkov against all Terraform files.

The Checkov job writes a SARIF report and uploads it to GitHub Code Scanning.
SARIF upload requires Code Scanning to be enabled for the repository. Trivy is
currently informational because its job has `exit-code: '0'`; Checkov findings
should be reviewed through the security report and workflow logs.

Some Checkov policies require deployment-specific decisions or production
services that are outside these learning examples. Any intentional exceptions
are documented on the affected Terraform resource; review and reassess them
before adapting an example for production.

CI does not run `terraform test`, `terraform plan`, or `terraform apply`, and
it does not validate every example directory separately. Run formatting,
initialization, validation, tests, and plans locally for the examples you
change.

> [!WARNING]
> Some examples create billable AWS resources, configure public network access,
> or use fixed bucket names. Review each example and the AWS provider region
> before running `terraform apply`.

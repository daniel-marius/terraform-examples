
# RDS Custom Module

This project creates a PostgreSQL RDS instance inside private subnets using a reusable `modules/rds` module.

## Module features

- Validates that subnets are outside the default VPC and tagged `Access=private`
- Rejects inbound security group rules that expose database ports through public IP CIDRs
- Creates a DB subnet group and PostgreSQL parameter group
- Uses private networking and encrypts database storage
- Enables automated backups, CloudWatch log export, IAM authentication, deletion protection, and enhanced monitoring
- Enables storage auto-scaling and copies tags to snapshots
- Exposes instance ARN, ID, address, port, and endpoint as module outputs
- Uses customer-managed KMS keys for RDS storage and Performance Insights

## Usage

Set the database credentials securely, for example through environment variables:

```bash
export TF_VAR_db_username="postgres"
export TF_VAR_db_password="change-me-123"
terraform init
terraform plan
terraform apply
```

The password must be at least 8 characters and contain letters and digits. It may contain only letters, digits, `+`, `_`, `?`, and `-`.

## Validation

```bash
terraform -chdir=04-proj-rds-module init
terraform -chdir=04-proj-rds-module validate
```

## Resources

The root configuration creates a custom VPC, private subnets, and security groups. The module attaches the selected subnet and security group resources to the RDS instance.

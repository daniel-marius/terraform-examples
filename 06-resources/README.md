# AWS Resources Example

This example creates a basic AWS network and EC2 setup:

- A VPC and public subnet
- An internet gateway and public route table
- A security group allowing HTTP and HTTPS traffic
- An EC2 instance in the public subnet

## Run

```bash
terraform init
terraform plan
terraform apply
```

Destroy the resources after use:

```bash
terraform destroy
```

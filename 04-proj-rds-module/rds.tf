module "database" {
  source = "./modules/rds"

  project_name = "04-proj-rds-module"
  security_group_ids = [
    aws_security_group.source.id,
    aws_security_group.compliant.id,
    aws_security_group.non_compliant.id
  ]
  subnet_ids = [
    aws_subnet.private1.id,
    aws_subnet.private2.id
  ]
  credentials = {
    username = var.db_username
    password = var.db_password
  }
}
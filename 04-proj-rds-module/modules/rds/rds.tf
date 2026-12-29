data "aws_caller_identity" "current" {}

locals {
  db_engine = {
    postgres-latest = {
      engine  = "postgres"
      version = "16.1"
      family  = "postgres16"
    }
    postgres-14 = {
      engine  = "postgres"
      version = "14.11"
      family  = "postgres14"
    }
  }
}

resource "aws_db_subnet_group" "this" {
  name       = var.project_name
  subnet_ids = var.subnet_ids

  tags = {
    Name = var.project_name
  }
}

resource "aws_db_parameter_group" "this" {
  name   = var.project_name
  family = local.db_engine[var.engine].family

  parameter {
    name  = "log_connections"
    value = "1"
  }

  tags = {
    Name = var.project_name
  }
}

resource "aws_iam_role" "rds_monitoring" {
  name = "${var.project_name}-rds-monitoring"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "monitoring.rds.amazonaws.com"
      }
    }]
  })

  tags = {
    Name = "${var.project_name}-rds-monitoring"
  }
}

resource "aws_iam_role_policy_attachment" "rds_monitoring" {
  role       = aws_iam_role.rds_monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

resource "aws_kms_key" "rds" {
  description         = "KMS key for RDS storage and Performance Insights"
  enable_key_rotation = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "EnableAccountAdministration"
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
        Action    = "kms:*"
        Resource  = "*"
      },
      {
        Sid       = "AllowRDSAndPerformanceInsights"
        Effect    = "Allow"
        Principal = { Service = ["rds.amazonaws.com", "pi.amazonaws.com"] }
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-rds-key"
  }
}

resource "aws_db_instance" "this" {
  identifier                          = var.project_name
  instance_class                      = var.instance_class
  allocated_storage                   = var.storage_size
  engine                              = local.db_engine[var.engine].engine
  engine_version                      = local.db_engine[var.engine].version
  username                            = var.credentials.username
  password                            = var.credentials.password
  db_subnet_group_name                = aws_db_subnet_group.this.name
  parameter_group_name                = aws_db_parameter_group.this.name
  vpc_security_group_ids              = var.security_group_ids
  publicly_accessible                 = false
  storage_encrypted                   = true
  kms_key_id                          = aws_kms_key.rds.arn
  performance_insights_kms_key_id     = aws_kms_key.rds.arn
  delete_automated_backups            = true
  backup_retention_period             = 7
  copy_tags_to_snapshot               = true
  deletion_protection                 = true
  iam_database_authentication_enabled = true
  enabled_cloudwatch_logs_exports     = ["postgresql", "upgrade"]
  auto_minor_version_upgrade          = true
  multi_az                            = true
  max_allocated_storage               = 20
  monitoring_interval                 = 60
  monitoring_role_arn                 = aws_iam_role.rds_monitoring.arn
  performance_insights_enabled        = true
  skip_final_snapshot                 = false
  final_snapshot_identifier           = "${var.project_name}-final"

  tags = {
    Name = var.project_name
  }

  depends_on = [aws_iam_role_policy_attachment.rds_monitoring]
}
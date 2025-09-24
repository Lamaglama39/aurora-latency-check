# Aurora Module for Global Database

# Data source for default KMS key in the region
data "aws_kms_alias" "rds" {
  name = "alias/aws/rds"
}

# Security group for Aurora cluster
resource "aws_security_group" "aurora" {
  name_prefix = "${var.project_name}-aurora-${var.region_name}-"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = var.ec2_security_group_ids
    description     = "PostgreSQL access from EC2 instances"
  }

  # Allow cross-region access for Global Database replication
  dynamic "ingress" {
    for_each = var.allowed_cidr_blocks
    content {
      from_port   = 5432
      to_port     = 5432
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
      description = "PostgreSQL access from other regions"
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "All outbound traffic"
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-sg-aurora-${var.region_name}"
  })
}

# Aurora cluster
resource "aws_rds_cluster" "main" {
  cluster_identifier           = "${var.project_name}-cluster-${var.region_name}"
  engine                       = var.global_cluster_engine
  engine_version               = var.global_cluster_engine_version
  database_name                = var.is_primary ? var.database_name : null
  master_username              = var.is_primary ? var.master_username : null
  master_password              = var.is_primary ? var.master_password : null
  global_cluster_identifier    = var.global_cluster_identifier
  db_subnet_group_name         = var.db_subnet_group_name
  vpc_security_group_ids       = [aws_security_group.aurora.id]
  storage_encrypted            = true
  kms_key_id                   = data.aws_kms_alias.rds.target_key_arn
  backup_retention_period      = var.is_primary ? 7 : null
  preferred_backup_window      = var.is_primary ? "03:00-04:00" : null
  preferred_maintenance_window = "sun:04:00-sun:05:00"
  skip_final_snapshot          = true

  lifecycle {
    ignore_changes = [
      replication_source_identifier,
    ]
  }


  tags = merge(var.common_tags, {
    Name = "${var.project_name}-cluster-${var.region_name}"
    Role = var.is_primary ? "Primary" : "Secondary"
  })
}

# Aurora cluster instances (only create if instance_configs is not empty)
resource "aws_rds_cluster_instance" "instances" {
  count = length(var.instance_configs)

  identifier         = "${var.project_name}-${var.region_name}-${var.instance_configs[count.index].name}"
  cluster_identifier = aws_rds_cluster.main.id
  instance_class     = var.instance_configs[count.index].instance_class
  engine             = aws_rds_cluster.main.engine
  engine_version     = aws_rds_cluster.main.engine_version

  performance_insights_enabled = var.performance_insights_enabled
  monitoring_interval          = var.monitoring_interval

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.region_name}-${var.instance_configs[count.index].name}"
    Role = var.instance_configs[count.index].name
  })
}

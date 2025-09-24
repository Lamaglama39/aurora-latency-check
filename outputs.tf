# Connection summary
output "connection_summary" {
  description = "Simplified summary for quick reference"
  value = {
    regions = {
      primary   = "Tokyo (ap-northeast-1)"
      secondary = "Osaka (ap-northeast-3)"
      tertiary  = "Virginia (us-east-1)"
    }
    connection_method = "AWS Systems Manager Session Manager (no SSH key required)"
    database_engine   = "${aws_rds_global_cluster.main.engine} ${aws_rds_global_cluster.main.engine_version}"

    quick_connect = {
      tokyo    = "aws ssm start-session --target ${module.ec2_primary.instance_id} --region ap-northeast-1"
      osaka    = "aws ssm start-session --target ${module.ec2_secondary.instance_id} --region ap-northeast-3"
      virginia = "aws ssm start-session --target ${module.ec2_tertiary.instance_id} --region us-east-1"
    }
  }
}

# Aurora Global Database Information
output "aurora_global_cluster" {
  description = "Aurora Global Database cluster information"
  value = {
    global_cluster_identifier = aws_rds_global_cluster.main.global_cluster_identifier
    global_cluster_arn        = aws_rds_global_cluster.main.arn
    engine                    = aws_rds_global_cluster.main.engine
    engine_version            = aws_rds_global_cluster.main.engine_version
  }
}

# Primary Aurora Cluster (Tokyo)
output "aurora_primary" {
  description = "Primary Aurora cluster endpoints and information"
  value = {
    cluster_identifier = module.aurora_primary.cluster_identifier
    cluster_arn        = module.aurora_primary.cluster_arn
    writer_endpoint    = module.aurora_primary.cluster_endpoint
    reader_endpoint    = module.aurora_primary.cluster_reader_endpoint
    port               = module.aurora_primary.cluster_port
    database_name      = module.aurora_primary.cluster_database_name
    master_username    = module.aurora_primary.cluster_master_username
    region             = "ap-northeast-1"
    region_name        = "Tokyo"
    instances          = module.aurora_primary.instances
  }
  sensitive = true
}

# Secondary Aurora Cluster (Osaka)
output "aurora_secondary" {
  description = "Secondary Aurora cluster endpoints and information"
  value = {
    cluster_identifier = module.aurora_secondary.cluster_identifier
    cluster_arn        = module.aurora_secondary.cluster_arn
    reader_endpoint    = module.aurora_secondary.cluster_reader_endpoint
    port               = module.aurora_secondary.cluster_port
    region             = "ap-northeast-3"
    region_name        = "Osaka"
    instances          = module.aurora_secondary.instances
  }
  sensitive = true
}

# Tertiary Aurora Cluster (US-East-1)
output "aurora_tertiary" {
  description = "Tertiary Aurora cluster endpoints and information"
  value = {
    cluster_identifier = module.aurora_tertiary.cluster_identifier
    cluster_arn        = module.aurora_tertiary.cluster_arn
    reader_endpoint    = module.aurora_tertiary.cluster_reader_endpoint
    port               = module.aurora_tertiary.cluster_port
    region             = "us-east-1"
    region_name        = "Virginia"
    instances          = module.aurora_tertiary.instances
  }
  sensitive = true
}

# Aurora Endpoints for Testing
output "aurora_endpoints_for_testing" {
  description = "All Aurora endpoints formatted for latency testing"
  value = {
    primary_writer_host   = module.aurora_primary.cluster_endpoint
    primary_reader_host   = module.aurora_primary.cluster_reader_endpoint
    secondary_reader_host = module.aurora_secondary.cluster_reader_endpoint
    tertiary_reader_host  = module.aurora_tertiary.cluster_reader_endpoint
    all_endpoints = [
      module.aurora_primary.cluster_endpoint,
      module.aurora_primary.cluster_reader_endpoint,
      module.aurora_secondary.cluster_reader_endpoint,
      module.aurora_tertiary.cluster_reader_endpoint
    ]
    endpoint_details = {
      "Tokyo Writer" = {
        endpoint = module.aurora_primary.cluster_endpoint
        port     = module.aurora_primary.cluster_port
        region   = "ap-northeast-1"
        type     = "Writer"
      }
      "Tokyo Reader" = {
        endpoint = module.aurora_primary.cluster_reader_endpoint
        port     = module.aurora_primary.cluster_port
        region   = "ap-northeast-1"
        type     = "Reader"
      }
      "Osaka Reader" = {
        endpoint = module.aurora_secondary.cluster_reader_endpoint
        port     = module.aurora_secondary.cluster_port
        region   = "ap-northeast-3"
        type     = "Reader"
      }
      "Virginia Reader" = {
        endpoint = module.aurora_tertiary.cluster_reader_endpoint
        port     = module.aurora_tertiary.cluster_port
        region   = "us-east-1"
        type     = "Reader"
      }
    }
  }
  sensitive = true
}

# Database Connection Information
output "database_connection_info" {
  description = "Database connection information (use with caution - contains sensitive data)"
  value = {
    database_name = var.db_name
    username      = var.db_username
    port          = module.aurora_primary.cluster_port
    note          = "Password is stored in Terraform state. Use AWS Secrets Manager for production."
  }
  sensitive = true
}

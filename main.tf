# Common tags
locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    Purpose     = "Aurora Global Database latency testing"
  }

  # Region configurations
  regions = {
    primary = {
      name                 = "primary"
      aws_region           = "ap-northeast-1"
      vpc_cidr             = "10.1.0.0/16"
      public_subnet_cidrs  = ["10.1.1.0/24", "10.1.4.0/24"]
      public_subnet_azs    = ["ap-northeast-1a", "ap-northeast-1c"]
      private_subnet_cidrs = ["10.1.2.0/24", "10.1.3.0/24"]
      private_subnet_azs   = ["ap-northeast-1a", "ap-northeast-1c"]
    }
    secondary = {
      name                 = "secondary"
      aws_region           = "ap-northeast-3"
      vpc_cidr             = "10.2.0.0/16"
      public_subnet_cidrs  = ["10.2.1.0/24"]
      public_subnet_azs    = ["ap-northeast-3a"]
      private_subnet_cidrs = ["10.2.2.0/24", "10.2.3.0/24"]
      private_subnet_azs   = ["ap-northeast-3a", "ap-northeast-3b"]
    }
    tertiary = {
      name                 = "tertiary"
      aws_region           = "us-east-1"
      vpc_cidr             = "10.3.0.0/16"
      public_subnet_cidrs  = ["10.3.1.0/24"]
      public_subnet_azs    = ["us-east-1a"]
      private_subnet_cidrs = ["10.3.2.0/24", "10.3.3.0/24"]
      private_subnet_azs   = ["us-east-1a", "us-east-1b"]
    }
  }
}

# Aurora Global Cluster
resource "aws_rds_global_cluster" "main" {
  provider = aws.primary

  global_cluster_identifier = "${var.project_name}-global-cluster"
  engine                    = "aurora-postgresql"
  engine_version            = var.aurora_engine_version
  database_name             = var.db_name
  storage_encrypted         = true

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-global-cluster"
  })
}

# VPC modules for each region
module "vpc_primary" {
  source = "./modules/vpc"

  providers = {
    aws = aws.primary
  }

  project_name         = var.project_name
  region_name          = local.regions.primary.name
  aws_region           = local.regions.primary.aws_region
  vpc_cidr             = local.regions.primary.vpc_cidr
  public_subnet_cidrs  = local.regions.primary.public_subnet_cidrs
  public_subnet_azs    = local.regions.primary.public_subnet_azs
  private_subnet_cidrs = local.regions.primary.private_subnet_cidrs
  private_subnet_azs   = local.regions.primary.private_subnet_azs
  common_tags          = local.common_tags
}

module "vpc_secondary" {
  source = "./modules/vpc"

  providers = {
    aws = aws.secondary
  }

  project_name         = var.project_name
  region_name          = local.regions.secondary.name
  aws_region           = local.regions.secondary.aws_region
  vpc_cidr             = local.regions.secondary.vpc_cidr
  public_subnet_cidrs  = local.regions.secondary.public_subnet_cidrs
  public_subnet_azs    = local.regions.secondary.public_subnet_azs
  private_subnet_cidrs = local.regions.secondary.private_subnet_cidrs
  private_subnet_azs   = local.regions.secondary.private_subnet_azs
  common_tags          = local.common_tags
}

module "vpc_tertiary" {
  source = "./modules/vpc"

  providers = {
    aws = aws.tertiary
  }

  project_name         = var.project_name
  region_name          = local.regions.tertiary.name
  aws_region           = local.regions.tertiary.aws_region
  vpc_cidr             = local.regions.tertiary.vpc_cidr
  public_subnet_cidrs  = local.regions.tertiary.public_subnet_cidrs
  public_subnet_azs    = local.regions.tertiary.public_subnet_azs
  private_subnet_cidrs = local.regions.tertiary.private_subnet_cidrs
  private_subnet_azs   = local.regions.tertiary.private_subnet_azs
  common_tags          = local.common_tags
}

# EC2 modules for each region
module "ec2_primary" {
  source = "./modules/ec2"

  providers = {
    aws = aws.primary
  }

  project_name = var.project_name
  region_name  = local.regions.primary.name
  vpc_id       = module.vpc_primary.vpc_id
  subnet_ids   = module.vpc_primary.public_subnet_ids
  common_tags  = local.common_tags
}

module "ec2_secondary" {
  source = "./modules/ec2"

  providers = {
    aws = aws.secondary
  }

  project_name = var.project_name
  region_name  = local.regions.secondary.name
  vpc_id       = module.vpc_secondary.vpc_id
  subnet_ids   = module.vpc_secondary.public_subnet_ids
  common_tags  = local.common_tags
}

module "ec2_tertiary" {
  source = "./modules/ec2"

  providers = {
    aws = aws.tertiary
  }

  project_name = var.project_name
  region_name  = local.regions.tertiary.name
  vpc_id       = module.vpc_tertiary.vpc_id
  subnet_ids   = module.vpc_tertiary.public_subnet_ids
  common_tags  = local.common_tags
}

# Aurora clusters using modules

# Primary cluster (Tokyo) - Writer and Reader
module "aurora_primary" {
  source = "./modules/aurora"

  providers = {
    aws = aws.primary
  }

  project_name                  = var.project_name
  region_name                   = local.regions.primary.name
  vpc_id                        = module.vpc_primary.vpc_id
  db_subnet_group_name          = module.vpc_primary.db_subnet_group_name
  ec2_security_group_ids        = [module.ec2_primary.security_group_id]
  allowed_cidr_blocks           = [local.regions.secondary.vpc_cidr, local.regions.tertiary.vpc_cidr]
  global_cluster_identifier     = aws_rds_global_cluster.main.id
  global_cluster_engine         = aws_rds_global_cluster.main.engine
  global_cluster_engine_version = aws_rds_global_cluster.main.engine_version
  is_primary                    = true
  database_name                 = var.db_name
  master_username               = var.db_username
  master_password               = var.db_password
  instance_configs = [
    {
      name           = "writer"
      instance_class = "db.r7g.large"
    },
    {
      name           = "reader"
      instance_class = "db.r7g.large"
    }
  ]
  common_tags = local.common_tags
}

# Secondary cluster (Osaka) - With reader instance for global endpoint access
module "aurora_secondary" {
  source = "./modules/aurora"

  providers = {
    aws = aws.secondary
  }

  project_name                  = var.project_name
  region_name                   = local.regions.secondary.name
  vpc_id                        = module.vpc_secondary.vpc_id
  db_subnet_group_name          = module.vpc_secondary.db_subnet_group_name
  ec2_security_group_ids        = [module.ec2_secondary.security_group_id]
  allowed_cidr_blocks           = [local.regions.primary.vpc_cidr, local.regions.tertiary.vpc_cidr]
  global_cluster_identifier     = aws_rds_global_cluster.main.id
  global_cluster_engine         = aws_rds_global_cluster.main.engine
  global_cluster_engine_version = aws_rds_global_cluster.main.engine_version
  is_primary                    = false
  instance_configs = [
    {
      name           = "reader"
      instance_class = "db.r7g.large"
    }
  ]
  common_tags = local.common_tags

  depends_on = [module.aurora_primary]
}

# Tertiary cluster (US-East-1) - With reader instance for global endpoint access
module "aurora_tertiary" {
  source = "./modules/aurora"

  providers = {
    aws = aws.tertiary
  }

  project_name                  = var.project_name
  region_name                   = local.regions.tertiary.name
  vpc_id                        = module.vpc_tertiary.vpc_id
  db_subnet_group_name          = module.vpc_tertiary.db_subnet_group_name
  ec2_security_group_ids        = [module.ec2_tertiary.security_group_id]
  allowed_cidr_blocks           = [local.regions.primary.vpc_cidr, local.regions.secondary.vpc_cidr]
  global_cluster_identifier     = aws_rds_global_cluster.main.id
  global_cluster_engine         = aws_rds_global_cluster.main.engine
  global_cluster_engine_version = aws_rds_global_cluster.main.engine_version
  is_primary                    = false
  instance_configs = [
    {
      name           = "reader"
      instance_class = "db.r7g.large"
    }
  ]
  common_tags = local.common_tags

  depends_on = [module.aurora_secondary]
}

# VPC Peering Connections for Cross-Region Access

# Primary to Secondary VPC Peering
module "vpc_peering_primary_secondary" {
  source = "./modules/vpc-peering"

  providers = {
    aws          = aws.secondary
    aws.accepter = aws.primary
  }

  project_name                      = var.project_name
  requester_region                  = "secondary"
  accepter_region                   = "primary"
  accepter_aws_region               = local.regions.primary.aws_region
  requester_vpc_id                  = module.vpc_secondary.vpc_id
  accepter_vpc_id                   = module.vpc_primary.vpc_id
  requester_cidr_block              = local.regions.secondary.vpc_cidr
  accepter_cidr_block               = local.regions.primary.vpc_cidr
  requester_route_table_id          = module.vpc_secondary.public_route_table_id
  accepter_route_table_id           = module.vpc_primary.public_route_table_id
  requester_private_route_table_id  = module.vpc_secondary.private_route_table_id
  accepter_private_route_table_id   = module.vpc_primary.private_route_table_id
  common_tags                       = local.common_tags
}

# Primary to Tertiary VPC Peering
module "vpc_peering_primary_tertiary" {
  source = "./modules/vpc-peering"

  providers = {
    aws          = aws.tertiary
    aws.accepter = aws.primary
  }

  project_name                      = var.project_name
  requester_region                  = "tertiary"
  accepter_region                   = "primary"
  accepter_aws_region               = local.regions.primary.aws_region
  requester_vpc_id                  = module.vpc_tertiary.vpc_id
  accepter_vpc_id                   = module.vpc_primary.vpc_id
  requester_cidr_block              = local.regions.tertiary.vpc_cidr
  accepter_cidr_block               = local.regions.primary.vpc_cidr
  requester_route_table_id          = module.vpc_tertiary.public_route_table_id
  accepter_route_table_id           = module.vpc_primary.public_route_table_id
  requester_private_route_table_id  = module.vpc_tertiary.private_route_table_id
  accepter_private_route_table_id   = module.vpc_primary.private_route_table_id
  common_tags                       = local.common_tags
}

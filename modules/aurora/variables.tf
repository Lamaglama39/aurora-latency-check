# Aurora Module Variables

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "region_name" {
  description = "Region name for resource naming"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where Aurora will be deployed"
  type        = string
}

variable "db_subnet_group_name" {
  description = "DB subnet group name for Aurora cluster"
  type        = string
}

variable "ec2_security_group_ids" {
  description = "Security group IDs of EC2 instances that need access to Aurora"
  type        = list(string)
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to access Aurora (for cross-region access)"
  type        = list(string)
  default     = []
}

variable "global_cluster_identifier" {
  description = "Global cluster identifier"
  type        = string
}

variable "global_cluster_engine" {
  description = "Global cluster engine"
  type        = string
}

variable "global_cluster_engine_version" {
  description = "Global cluster engine version"
  type        = string
}

variable "is_primary" {
  description = "Whether this is the primary cluster"
  type        = bool
  default     = false
}

variable "database_name" {
  description = "Database name (only for primary cluster)"
  type        = string
  default     = null
}

variable "master_username" {
  description = "Master username (only for primary cluster)"
  type        = string
  default     = null
}

variable "master_password" {
  description = "Master password (only for primary cluster)"
  type        = string
  default     = null
  sensitive   = true
}

variable "instance_configs" {
  description = "Configuration for Aurora instances"
  type = list(object({
    name           = string
    instance_class = string
  }))
}

variable "performance_insights_enabled" {
  description = "Enable Performance Insights"
  type        = bool
  default     = true
}

variable "monitoring_interval" {
  description = "Monitoring interval in seconds"
  type        = number
  default     = 0
}


variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}

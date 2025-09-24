# Variables
variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "aurora-latency-check"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "test"
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "testdb"
}

variable "db_username" {
  description = "Database master username"
  type        = string
}

variable "db_password" {
  description = "Database master password"
  type        = string
  sensitive   = true
}

variable "aurora_engine_version" {
  description = "Aurora PostgreSQL engine version"
  type        = string
  default     = "17.4"
}

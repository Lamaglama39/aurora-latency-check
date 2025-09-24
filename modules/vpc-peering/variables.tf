# VPC Peering Module Variables

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "requester_region" {
  description = "Requester region name"
  type        = string
}

variable "accepter_region" {
  description = "Accepter region name"
  type        = string
}

variable "accepter_aws_region" {
  description = "Accepter AWS region code (e.g., ap-northeast-1)"
  type        = string
}

variable "requester_vpc_id" {
  description = "Requester VPC ID"
  type        = string
}

variable "accepter_vpc_id" {
  description = "Accepter VPC ID"
  type        = string
}

variable "requester_cidr_block" {
  description = "Requester VPC CIDR block"
  type        = string
}

variable "accepter_cidr_block" {
  description = "Accepter VPC CIDR block"
  type        = string
}

variable "requester_route_table_id" {
  description = "Requester VPC route table ID"
  type        = string
}

variable "accepter_route_table_id" {
  description = "Accepter VPC route table ID"
  type        = string
}

variable "requester_private_route_table_id" {
  description = "Requester VPC private route table ID"
  type        = string
}

variable "accepter_private_route_table_id" {
  description = "Accepter VPC private route table ID"
  type        = string
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}
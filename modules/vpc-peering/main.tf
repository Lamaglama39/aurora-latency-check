# VPC Peering Module for Cross-Region Connectivity

# Required providers for cross-region peering
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
      configuration_aliases = [aws.accepter]
    }
  }
}

# VPC Peering Connection (created in requester region)
resource "aws_vpc_peering_connection" "main" {
  vpc_id        = var.requester_vpc_id
  peer_vpc_id   = var.accepter_vpc_id
  peer_region   = var.accepter_aws_region
  auto_accept   = false

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-peering-${var.requester_region}-to-${var.accepter_region}"
    Type = "Cross-Region"
  })
}

# VPC Peering Connection Accepter (in accepter region)
resource "aws_vpc_peering_connection_accepter" "main" {
  provider = aws.accepter

  vpc_peering_connection_id = aws_vpc_peering_connection.main.id
  auto_accept               = true

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-peering-${var.requester_region}-to-${var.accepter_region}-accepter"
  })
}

# Route from requester VPC to accepter VPC
resource "aws_route" "requester_to_accepter" {
  route_table_id            = var.requester_route_table_id
  destination_cidr_block    = var.accepter_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.main.id

  depends_on = [aws_vpc_peering_connection_accepter.main]
}

# Route from accepter VPC to requester VPC
resource "aws_route" "accepter_to_requester" {
  provider = aws.accepter

  route_table_id            = var.accepter_route_table_id
  destination_cidr_block    = var.requester_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.main.id

  depends_on = [aws_vpc_peering_connection_accepter.main]
}

# Route from requester VPC private route table to accepter VPC
resource "aws_route" "requester_private_to_accepter" {
  route_table_id            = var.requester_private_route_table_id
  destination_cidr_block    = var.accepter_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.main.id

  depends_on = [aws_vpc_peering_connection_accepter.main]
}

# Route from accepter VPC private route table to requester VPC
resource "aws_route" "accepter_private_to_requester" {
  provider = aws.accepter

  route_table_id            = var.accepter_private_route_table_id
  destination_cidr_block    = var.requester_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.main.id

  depends_on = [aws_vpc_peering_connection_accepter.main]
}
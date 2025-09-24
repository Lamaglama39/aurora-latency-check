# EC2 Module for Aurora Global Database latency testing

# Data source for the latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# User data script for installing database tools and downloading latency testing scripts
locals {
  user_data = <<-EOF
#!/bin/bash
sudo dnf update -y
sudo dnf install -y mysql htop curl wget nc telnet git

# Install PostgreSQL client
sudo dnf install -y postgresql15

# Install bc for calculations
sudo dnf install -y bc
sudo dnf install -y nc
EOF
}

# IAM role for EC2 to use SSM
resource "aws_iam_role" "ec2_ssm_role" {
  name_prefix = "${var.project_name}-ec2-ssm-${var.region_name}-"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = var.common_tags
}

# Attach SSM policy to the role
resource "aws_iam_role_policy_attachment" "ec2_ssm_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  role       = aws_iam_role.ec2_ssm_role.name
}

# Instance profile for the role
resource "aws_iam_instance_profile" "ec2_profile" {
  name_prefix = "${var.project_name}-ec2-profile-${var.region_name}-"
  role        = aws_iam_role.ec2_ssm_role.name

  tags = var.common_tags
}

# Security group for EC2 (no SSH needed with SSM)
resource "aws_security_group" "ec2" {
  name_prefix = "${var.project_name}-ec2-${var.region_name}-"
  vpc_id      = var.vpc_id

  # Only HTTPS outbound for SSM and database connections
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "All outbound traffic"
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-sg-ec2-${var.region_name}"
  })
}

# Local variables for subnet configuration
locals {
  instance_count = length(var.subnet_ids)
}

# EC2 instances for latency testing
resource "aws_instance" "main" {
  count = local.instance_count

  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  subnet_id     = var.subnet_ids[count.index]

  vpc_security_group_ids = [aws_security_group.ec2.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2_profile.name

  user_data = base64encode(local.user_data)

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-ec2-${var.region_name}${local.instance_count > 1 ? "-${count.index + 1}" : ""}"
    Role = "LatencyTesting"
    AZ   = data.aws_subnet.subnet[count.index].availability_zone
  })
}

# Data source to get AZ information for each subnet
data "aws_subnet" "subnet" {
  count = local.instance_count
  id    = var.subnet_ids[count.index]
}

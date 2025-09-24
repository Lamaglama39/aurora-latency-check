# EC2 Module Outputs

# Multiple instances outputs
output "instance_ids" {
  description = "IDs of the EC2 instances"
  value       = aws_instance.main[*].id
}

output "instance_arns" {
  description = "ARNs of the EC2 instances"
  value       = aws_instance.main[*].arn
}

output "private_ips" {
  description = "Private IPs of the EC2 instances"
  value       = aws_instance.main[*].private_ip
}

output "availability_zones" {
  description = "Availability zones of the EC2 instances"
  value       = aws_instance.main[*].availability_zone
}

# Backward compatibility - single instance outputs
output "instance_id" {
  description = "ID of the first EC2 instance (backward compatibility)"
  value       = length(aws_instance.main) > 0 ? aws_instance.main[0].id : null
}

output "instance_arn" {
  description = "ARN of the first EC2 instance (backward compatibility)"
  value       = length(aws_instance.main) > 0 ? aws_instance.main[0].arn : null
}

output "private_ip" {
  description = "Private IP of the first EC2 instance (backward compatibility)"
  value       = length(aws_instance.main) > 0 ? aws_instance.main[0].private_ip : null
}

output "availability_zone" {
  description = "Availability zone of the first EC2 instance (backward compatibility)"
  value       = length(aws_instance.main) > 0 ? aws_instance.main[0].availability_zone : null
}

output "security_group_id" {
  description = "Security group ID attached to the EC2 instances"
  value       = aws_security_group.ec2.id
}
# Terraform Outputs for New Relic PM Exercise

output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.nr_pm_vpc.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = aws_subnet.public_subnets[*].id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = aws_subnet.private_subnets[*].id
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.nr_pm_alb.dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = aws_lb.nr_pm_alb.zone_id
}

output "ec2_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.nr_pm_ec2.public_ip
}

output "ec2_private_ip" {
  description = "Private IP address of the EC2 instance"
  value       = aws_instance.nr_pm_ec2.private_ip
}

output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = aws_db_instance.nr_pm_rds.endpoint
}

output "rds_port" {
  description = "RDS instance port"
  value       = aws_db_instance.nr_pm_rds.port
}

output "application_url" {
  description = "URL to access the application"
  value       = "http://${aws_lb.nr_pm_alb.dns_name}"
}

output "health_check_url" {
  description = "URL for application health check"
  value       = "http://${aws_lb.nr_pm_alb.dns_name}/actuator/health"
}

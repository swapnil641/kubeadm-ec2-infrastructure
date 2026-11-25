output "aws_account_id" {
  description = "AWS account ID used by Terraform"
  value       = data.aws_caller_identity.current.account_id
}

output "aws_region" {
  description = "AWS region used for deployment"
  value       = var.aws_region
}

output "vpc_id" {
  description = "Kubernetes VPC ID"
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "Kubernetes public subnet IDs"
  value       = module.network.public_subnet_ids
}

output "public_subnet_cidrs" {
  description = "Kubernetes public subnet CIDRs"
  value       = module.network.public_subnet_cidrs
}

output "internet_gateway_id" {
  description = "Internet Gateway ID"
  value       = module.network.internet_gateway_id
}

output "kubernetes_security_group_id" {
  description = "Security group ID attached to Kubernetes nodes"
  value       = module.security.security_group_id
}

output "kubernetes_instance_ids" {
  description = "IDs of all Kubernetes EC2 instances"
  value       = module.compute.instance_ids
}

output "kubernetes_private_ips" {
  description = "Private IP addresses of Kubernetes nodes"
  value       = module.compute.private_ips
}

output "kubernetes_public_ips" {
  description = "Public IP addresses of Kubernetes nodes"
  value       = module.compute.public_ips
}

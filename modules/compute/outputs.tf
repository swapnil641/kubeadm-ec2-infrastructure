output "instance_ids" {
  description = "EC2 instance IDs for all Kubernetes nodes"
  value       = { for key, instance in aws_instance.kubernetes : key => instance.id }
}

output "private_ips" {
  description = "Private IP addresses of Kubernetes nodes"
  value       = { for key, instance in aws_instance.kubernetes : key => instance.private_ip }
}

output "public_ips" {
  description = "Public IP addresses of Kubernetes nodes"
  value       = { for key, instance in aws_instance.kubernetes : key => instance.public_ip }
}

output "security_group_id" {
  description = "Security group ID for Kubernetes instances"
  value       = aws_security_group.kubernetes.id
}

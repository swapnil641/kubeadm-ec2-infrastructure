output "control_plane_instance_profile_name" {
  description = "IAM instance profile for the Kubernetes control plane"
  value       = aws_iam_instance_profile.control_plane.name
}

output "worker_instance_profile_name" {
  description = "IAM instance profile for Kubernetes workers"
  value       = aws_iam_instance_profile.worker.name
}

output "control_plane_role_arn" {
  description = "IAM role ARN for the control plane"
  value       = aws_iam_role.control_plane.arn
}

output "worker_role_arn" {
  description = "IAM role ARN for workers"
  value       = aws_iam_role.worker.arn
}

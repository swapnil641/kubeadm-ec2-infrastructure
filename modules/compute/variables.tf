variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for Kubernetes nodes"
  type        = string
}

variable "key_name" {
  description = "Existing EC2 key pair name"
  type        = string
}

variable "ami_id" {
  description = "Ubuntu AMI ID for Kubernetes nodes"
  type        = string
}

variable "subnet_ids" {
  description = "Public subnet IDs for Kubernetes nodes"
  type        = list(string)
}

variable "security_group_id" {
  description = "Kubernetes security group ID"
  type        = string
}

variable "control_plane_instance_profile_name" {
  description = "IAM profile for the control-plane instance"
  type        = string
}

variable "worker_instance_profile_name" {
  description = "IAM profile for worker instances"
  type        = string
}


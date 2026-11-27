variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where Kubernetes security group will be created"
  type        = string
}

variable "jenkins_security_group_id" {
  description = "Existing Jenkins security group ID"
  type        = string
}

variable "java_agent_security_group_id" {
  description = "Existing temporary Jenkins Java agent security group ID"
  type        = string
}

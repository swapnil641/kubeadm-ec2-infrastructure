variable "aws_region" {
  description = "AWS region for Kubernetes infrastructure"
  type        = string
  default     = "ap-southeast-2"
}

variable "project_name" {
  description = "Name of the Kubernetes infrastructure project"
  type        = string
  default     = "kubeadm-ec2"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "instance_type" {
  description = "EC2 instance type for Kubernetes nodes"
  type        = string
  default     = "c7i-flex.large"
}

variable "key_name" {
  description = "Existing AWS EC2 key pair"
  type        = string
  default     = "dummy-key"
}

variable "vpc_cidr" {
  description = "CIDR block for Kubernetes VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24"]
}

variable "availability_zones" {
  description = "Availability zones for public subnets"
  type        = list(string)
  default     = ["ap-southeast-2a", "ap-southeast-2b"]
}

variable "jenkins_vpc_id" {
  description = "Existing Jenkins VPC ID"
  type        = string
}

variable "jenkins_vpc_cidr" {
  description = "Existing Jenkins VPC CIDR"
  type        = string
}

variable "jenkins_route_table_id" {
  description = "Existing Jenkins route table ID"
  type        = string
}

variable "jenkins_security_group_id" {
  description = "Existing Jenkins server security group ID"
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version for all cluster nodes"
  type        = string
  default     = "1.37.2"
}

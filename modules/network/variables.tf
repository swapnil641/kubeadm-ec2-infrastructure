variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for Kubernetes VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
}

variable "availability_zones" {
  description = "Availability zones for public subnets"
  type        = list(string)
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
  description = "Existing Jenkins main route table ID"
  type        = string
}

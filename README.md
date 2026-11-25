# Kubeadm EC2 Kubernetes Infrastructure

Terraform project to provision a fresh Kubernetes cluster on AWS using kubeadm.

## Architecture

- 1 Kubernetes control-plane EC2 instance
- 2 Kubernetes worker EC2 instances
- Ubuntu 24.04 LTS
- AWS VPC with two public subnets
- Internet Gateway
- VPC peering with the existing Jenkins VPC
- IAM roles and instance profiles
- Dedicated Kubernetes security group
- Remote Terraform state stored in Amazon S3

## Tools

- AWS
- Terraform
- Jenkins
- Ansible
- Kubernetes kubeadm
- containerd
- Calico

## Terraform Modules

- modules/network
- modules/security
- modules/iam
- modules/compute

## Infrastructure Lifecycle

Jenkins will manage these Terraform operations:

- PLAN
- APPLY
- DESTROY

Ansible will configure Kubernetes after successful infrastructure provisioning.

## Important

- Do not commit terraform.tfvars or Terraform state files.
- Do not expose AWS credentials or SSH private keys.
- The existing Jenkins and Java microservice infrastructure must remain untouched.
- Use a separate Terraform state key for this project.

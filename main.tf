# Get current AWS account identity
data "aws_caller_identity" "current" {}

# Create Kubernetes network infrastructure
module "network" {
  source = "./modules/network"

  project_name        = var.project_name
  environment         = var.environment
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidrs = var.public_subnet_cidrs
  availability_zones  = var.availability_zones

  jenkins_vpc_id         = var.jenkins_vpc_id
  jenkins_vpc_cidr       = var.jenkins_vpc_cidr
  jenkins_route_table_id = var.jenkins_route_table_id
}

# Create security group for Kubernetes nodes
module "security" {
  source = "./modules/security"

  project_name                 = var.project_name
  environment                  = var.environment
  vpc_id                       = module.network.vpc_id
  jenkins_security_group_id    = var.jenkins_security_group_id
  java_agent_security_group_id = "sg-0f21297ed7aeb4e1d"
}

# Create IAM role and instance profile for Kubernetes EC2 nodes
module "iam" {
  source = "./modules/iam"

  project_name = var.project_name
  environment  = var.environment
}

# Discover the latest Ubuntu 24.04 LTS AMI
data "aws_ssm_parameter" "ubuntu_ami" {
  name = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

# Create one control-plane and two worker EC2 instances
module "compute" {
  source = "./modules/compute"

  project_name                        = var.project_name
  environment                         = var.environment
  instance_type                       = var.instance_type
  key_name                            = var.key_name
  ami_id                              = data.aws_ssm_parameter.ubuntu_ami.value
  subnet_ids                          = module.network.public_subnet_ids
  security_group_id                   = module.security.security_group_id
  control_plane_instance_profile_name = module.iam.control_plane_instance_profile_name
  worker_instance_profile_name        = module.iam.worker_instance_profile_name
}

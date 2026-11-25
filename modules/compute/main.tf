locals {
  nodes = {
    control-plane = {
      name         = "kube-control-plane"
      role         = "control-plane"
      subnet_index = 0
    }

    worker-1 = {
      name         = "kube-worker-1"
      role         = "worker"
      subnet_index = 1
    }

    worker-2 = {
      name         = "kube-worker-2"
      role         = "worker"
      subnet_index = 0
    }
  }
}

resource "aws_instance" "kubernetes" {
  for_each = local.nodes

  ami                         = var.ami_id
  instance_type               = var.instance_type
  key_name                    = var.key_name
  subnet_id                   = var.subnet_ids[each.value.subnet_index]
  vpc_security_group_ids      = [var.security_group_id]
  iam_instance_profile        = each.key == "control-plane" ? var.control_plane_instance_profile_name : var.worker_instance_profile_name
  associate_public_ip_address = true

  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
    delete_on_termination = true
    encrypted             = true
  }

  tags = {
    Name        = each.value.name
    Role        = each.value.role
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

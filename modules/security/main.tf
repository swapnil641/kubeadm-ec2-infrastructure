resource "aws_security_group" "kubernetes" {
  name        = "${var.project_name}-${var.environment}-sg"
  description = "Security group for Kubernetes master and worker nodes"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH from Jenkins controller and temporary Java agents"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"

    security_groups = [
      var.jenkins_security_group_id,
      var.java_agent_security_group_id
    ]
  }

  ingress {
    description     = "Kubernetes API from existing Jenkins server"
    from_port       = 6443
    to_port         = 6443
    protocol        = "tcp"
    security_groups = [var.jenkins_security_group_id]
  }

  ingress {
    description = "Kubernetes API between cluster nodes"
    from_port   = 6443
    to_port     = 6443
    protocol    = "tcp"
    self        = true
  }

  ingress {
    description = "etcd communication between cluster nodes"
    from_port   = 2379
    to_port     = 2380
    protocol    = "tcp"
    self        = true
  }

  ingress {
    description = "Kubelet API between cluster nodes"
    from_port   = 10250
    to_port     = 10250
    protocol    = "tcp"
    self        = true
  }

  ingress {
    description = "Calico VXLAN between cluster nodes"
    from_port   = 4789
    to_port     = 4789
    protocol    = "udp"
    self        = true
  }

  ingress {
    description = "Public access to Hello microservice"
    from_port   = 30081
    to_port     = 30081
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Public access to User microservice"
    from_port   = 30082
    to_port     = 30082
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Public HTTP access through NGINX Ingress"
    from_port   = 30080
    to_port     = 30080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Public HTTPS access through NGINX Ingress"
    from_port   = 30443
    to_port     = 30443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH access from anywhere (temporary)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Public Grafana dashboard"
    from_port   = 30300
    to_port     = 30300
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Public Prometheus dashboard"
    from_port   = 30090
    to_port     = 30090
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Outbound access"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-sg"
    Environment = var.environment
  }
}

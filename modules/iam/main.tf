# Control-plane EC2 role
resource "aws_iam_role" "control_plane" {
  name = "${var.project_name}-${var.environment}-control-plane-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Name = "${var.project_name}-${var.environment}-control-plane-role"
  }
}

# Worker EC2 role
resource "aws_iam_role" "worker" {
  name = "${var.project_name}-${var.environment}-worker-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Name = "${var.project_name}-${var.environment}-worker-role"
  }
}

# ECR read-only access for control plane
resource "aws_iam_role_policy_attachment" "control_plane_ecr" {
  role       = aws_iam_role.control_plane.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

# ECR read-only access for workers
resource "aws_iam_role_policy_attachment" "worker_ecr" {
  role       = aws_iam_role.worker.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

# Control-plane instance profile
resource "aws_iam_instance_profile" "control_plane" {
  name = "${var.project_name}-${var.environment}-control-plane-profile"
  role = aws_iam_role.control_plane.name
}

# Worker instance profile
resource "aws_iam_instance_profile" "worker" {
  name = "${var.project_name}-${var.environment}-worker-profile"
  role = aws_iam_role.worker.name
}

# SSM access for control-plane
resource "aws_iam_role_policy_attachment" "control_plane_ssm" {
  role       = aws_iam_role.control_plane.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# SSM access for workers
resource "aws_iam_role_policy_attachment" "worker_ssm" {
  role       = aws_iam_role.worker.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

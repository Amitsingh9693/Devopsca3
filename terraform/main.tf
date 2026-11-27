# =============================================================================
# Terraform - AWS EC2 Infrastructure for Game Recommendation Bot
# Provisions:
#   1. AWS Official Provider (hashicorp/aws)
#   2. Default VPC & Subnet Discovery
#   3. Canonical Ubuntu 24.04 LTS AMI Data Source
#   4. AWS SSH Key Pair
#   5. One Security Group (Ports 22, 80, 443 inbound; 5000/27017/6379 blocked)
#   6. One AWS EC2 Ubuntu 24.04 Instance with Public IP
# =============================================================================

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# -----------------------------------------------------------------------------
# 1. Default VPC and Available Subnet
# -----------------------------------------------------------------------------
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# -----------------------------------------------------------------------------
# 2. Canonical Ubuntu 24.04 LTS AMI
# -----------------------------------------------------------------------------
data "aws_ami" "ubuntu_24_04" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

locals {
  selected_ami_id = var.ami_id != "" ? var.ami_id : data.aws_ami.ubuntu_24_04.id
}

# -----------------------------------------------------------------------------
# 3. AWS Key Pair for SSH Authentication
# -----------------------------------------------------------------------------
resource "aws_key_pair" "gamebot_key" {
  key_name   = var.key_name
  public_key = file(var.ssh_public_key_path)

  tags = {
    Project     = "Game Recommendation Bot"
    Environment = "College DevOps Project"
    ManagedBy   = "Terraform"
  }
}

# -----------------------------------------------------------------------------
# 4. Security Group
# Inbound Rules:
#   - Port 22: SSH restricted to administrator IP
#   - Port 80: HTTP for Game Recommendation Bot website
#   - Port 443: HTTPS
# Note: Port 5000, MongoDB port 27017, and Redis port 6379 are NOT exposed publicly
# -----------------------------------------------------------------------------
resource "aws_security_group" "gamebot_sg" {
  name        = "gamebot-security-group"
  description = "Security group for Game Recommendation Bot EC2 instance"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH access restricted to administrator IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_ip_cidr]
  }

  ingress {
    description = "HTTP access for Game Recommendation Bot website"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS access"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "gamebot-sg"
    Project     = "Game Recommendation Bot"
    Environment = "College DevOps Project"
    ManagedBy   = "Terraform"
  }
}

# -----------------------------------------------------------------------------
# 5. One AWS EC2 Instance (Ubuntu 24.04 LTS)
# -----------------------------------------------------------------------------
resource "aws_instance" "gamebot_ec2" {
  ami                         = local.selected_ami_id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.gamebot_key.key_name
  vpc_security_group_ids      = [aws_security_group.gamebot_sg.id]
  subnet_id                   = data.aws_subnets.default.ids[0]
  associate_public_ip_address = true

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = "gp3"
    delete_on_termination = true
    tags = {
      Name    = "gamebot-root-volume"
      Project = "Game Recommendation Bot"
    }
  }

  tags = {
    Name        = "gamebot-server"
    OS          = "Ubuntu 24.04 LTS"
    Role        = "Game Recommendation Bot Host"
    Project     = "Game Recommendation Bot"
    Environment = "College DevOps Project"
    ManagedBy   = "Terraform"
  }
}

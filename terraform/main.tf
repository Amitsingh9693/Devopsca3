# =============================================================================
# Terraform - Simple AWS Infrastructure for Game Recommendation Bot
# Provisions: 1 Ubuntu 24.04 EC2 Instance in Default VPC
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
# 1. Use the AWS Default VPC
# -----------------------------------------------------------------------------
data "aws_vpc" "default" {
  default = true
}

# -----------------------------------------------------------------------------
# 2. Get the latest Ubuntu 24.04 LTS (Noble Numbat) AMI
# -----------------------------------------------------------------------------
data "aws_ami" "ubuntu_24_04" {
  most_recent = true
  owners      = ["099720109477"] # Canonical official AWS account ID

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# -----------------------------------------------------------------------------
# 3. Simple Security Group (SSH and HTTP)
# -----------------------------------------------------------------------------
resource "aws_security_group" "gamebot_sg" {
  name        = "gamebot-security-group"
  description = "Allow SSH from my IP and HTTP traffic for Game Recommendation Bot"
  vpc_id      = data.aws_vpc.default.id

  # Allow SSH access
  ingress {
    description = "SSH Access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  # Allow HTTP web traffic
  ingress {
    description = "HTTP Web Traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow direct backend access if needed
  ingress {
    description = "Backend Health / API port"
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outbound traffic (for apt packages and RAWG API)
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "gamebot-security-group"
  }
}

# -----------------------------------------------------------------------------
# 4. Single Ubuntu 24.04 EC2 Instance
# -----------------------------------------------------------------------------
resource "aws_instance" "gamebot_server" {
  ami                    = data.aws_ami.ubuntu_24_04.id
  instance_type          = var.instance_type
  key_name               = var.key_name != "" ? var.key_name : null
  vpc_security_group_ids = [aws_security_group.gamebot_sg.id]

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = {
    Name = "gamebot-server"
    OS   = "Ubuntu 24.04"
  }
}

# -----------------------------------------------------------------------------
# Data Source: Latest Ubuntu 24.04 LTS (Noble Numbat) AMI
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

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

# -----------------------------------------------------------------------------
# VPC and Networking Configuration
# -----------------------------------------------------------------------------
resource "aws_vpc" "gamebot_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

resource "aws_internet_gateway" "gamebot_igw" {
  vpc_id = aws_vpc.gamebot_vpc.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

resource "aws_subnet" "gamebot_public_subnet" {
  vpc_id                  = aws_vpc.gamebot_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "${var.aws_region}a"

  tags = {
    Name = "${var.project_name}-public-subnet"
  }
}

resource "aws_route_table" "gamebot_public_rt" {
  vpc_id = aws_vpc.gamebot_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gamebot_igw.id
  }

  tags = {
    Name = "${var.project_name}-public-rt"
  }
}

resource "aws_route_table_association" "gamebot_public_assoc" {
  subnet_id      = aws_subnet.gamebot_public_subnet.id
  route_table_id = aws_route_table.gamebot_public_rt.id
}

# -----------------------------------------------------------------------------
# SSH Key Pair
# -----------------------------------------------------------------------------
resource "aws_key_pair" "deployer_key" {
  count      = var.ssh_key_name == "" && fileexists(var.public_key_path) ? 1 : 0
  key_name   = "${var.project_name}-key"
  public_key = file(var.public_key_path)

  tags = {
    Name = "${var.project_name}-key"
  }
}

# -----------------------------------------------------------------------------
# Security Group: Allow SSH, HTTP, HTTPS, Node Backend, and Nagios
# -----------------------------------------------------------------------------
resource "aws_security_group" "gamebot_sg" {
  name        = "${var.project_name}-sg"
  description = "Security group for Game Recommendation Bot and Nagios Monitoring"
  vpc_id      = aws_vpc.gamebot_vpc.id

  # SSH Access
  ingress {
    description = "SSH Access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.allowed_ssh_cidrs
  }

  # HTTP (Nginx Web Server / React Frontend / Nagios Web)
  ingress {
    description = "HTTP Web Traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTPS Secure Web Traffic
  ingress {
    description = "HTTPS Secure Web Traffic"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Node.js Express Backend Direct Port (optional / internal debugging)
  ingress {
    description = "Node.js Express Backend API"
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound: Full Internet Access for apt, npm, and RAWG API
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-sg"
  }
}

# -----------------------------------------------------------------------------
# EC2 Virtual Machine: Ubuntu 24.04 Server
# -----------------------------------------------------------------------------
resource "aws_instance" "gamebot_server" {
  ami           = data.aws_ami.ubuntu_24_04.id
  instance_type = var.instance_type
  subnet_id     = aws_subnet.gamebot_public_subnet.id

  vpc_security_group_ids = [aws_security_group.gamebot_sg.id]

  key_name = var.ssh_key_name != "" ? var.ssh_key_name : (length(aws_key_pair.deployer_key) > 0 ? aws_key_pair.deployer_key[0].key_name : null)

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = "gp3"
    delete_on_termination = true
    encrypted             = true

    tags = {
      Name = "${var.project_name}-root-volume"
    }
  }

  user_data = <<-EOF
              #!/bin/bash
              echo "Server provisioned successfully for Game Recommendation Bot" > /var/log/bootstrap.log
              EOF

  tags = {
    Name = "${var.project_name}-server"
    OS   = "Ubuntu-24.04"
    Role = "Application-and-Monitoring-Host"
  }
}

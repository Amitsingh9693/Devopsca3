variable "aws_region" {
  description = "The AWS region to deploy the infrastructure in"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Deployment environment name (e.g. dev, staging, production)"
  type        = string
  default     = "production"
}

variable "project_name" {
  description = "Name of the project used for naming and tagging resources"
  type        = string
  default     = "game-recommendation-bot"
}

variable "instance_type" {
  description = "EC2 instance size (t3.medium recommended for Node, React, MongoDB, Redis, and Nagios)"
  type        = string
  default     = "t3.medium"
}

variable "ssh_key_name" {
  description = "Name of the pre-existing AWS EC2 key pair for SSH access"
  type        = string
  default     = ""
}

variable "public_key_path" {
  description = "Path to a local public SSH key file (used if ssh_key_name is not provided)"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "allowed_ssh_cidrs" {
  description = "CIDR blocks permitted to access the server over SSH (port 22)"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "root_volume_size" {
  description = "Size of the root EBS volume in GB"
  type        = number
  default     = 30
}

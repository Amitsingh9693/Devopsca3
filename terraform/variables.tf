# =============================================================================
# Terraform Variables - Amazon Web Services (AWS) Infrastructure Inputs
# =============================================================================

variable "aws_region" {
  description = "The AWS region where resources will be provisioned"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "The EC2 instance type (e.g. t2.micro or t3.micro)"
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "Optional custom AMI ID for Ubuntu 24.04 LTS. If empty, latest official Canonical AMI is used"
  type        = string
  default     = ""
}

variable "key_name" {
  description = "The name of the AWS EC2 SSH key pair"
  type        = string
  default     = "gamebot-key"
}

variable "ssh_public_key_path" {
  description = "Path to your local SSH public key file (~/.ssh/id_rsa.pub)"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "admin_ip_cidr" {
  description = "Administrator IP address in CIDR notation for SSH access (e.g. 203.0.113.4/32 or 0.0.0.0/0)"
  type        = string
  default     = "0.0.0.0/0"
}

variable "root_volume_size" {
  description = "Root EBS storage volume size in GB"
  type        = number
  default     = 30
}

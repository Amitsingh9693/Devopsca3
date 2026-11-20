# =============================================================================
# Terraform Variables - Simple Inputs
# =============================================================================

variable "aws_region" {
  description = "AWS region for EC2 deployment"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 instance size (t2.micro or t3.medium)"
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "Name of your AWS SSH key pair"
  type        = string
  default     = ""
}

variable "my_ip" {
  description = "Your IP address in CIDR format for SSH access (e.g. 203.0.113.4/32 or 0.0.0.0/0)"
  type        = string
  default     = "0.0.0.0/0"
}

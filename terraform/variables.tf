# =============================================================================
# Terraform Variables - Microsoft Azure Infrastructure Inputs
# =============================================================================

variable "azure_location" {
  description = "The Azure region where resources will be created"
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "The name of the Azure Resource Group"
  type        = string
  default     = "rg-gamebot-devops"
}

variable "vm_name" {
  description = "The name of the Ubuntu Virtual Machine"
  type        = string
  default     = "gamebot-vm"
}

variable "vm_size" {
  description = "The Azure Virtual Machine SKU size (e.g. Standard_B1s or Standard_B2s)"
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Administrator username for SSH access to the Linux VM"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  description = "Path to your local SSH public key file (~/.ssh/id_rsa.pub)"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "admin_ip_cidr" {
  description = "Your IP address in CIDR notation for SSH access (e.g. 203.0.113.4/32 or 0.0.0.0/0)"
  type        = string
  default     = "0.0.0.0/0"
}

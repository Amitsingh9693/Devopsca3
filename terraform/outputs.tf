# =============================================================================
# Terraform Outputs - Microsoft Azure Infrastructure
# =============================================================================

output "resource_group_name" {
  description = "Azure Resource Group name"
  value       = azurerm_resource_group.gamebot_rg.name
}

output "vm_name" {
  description = "Virtual Machine name"
  value       = azurerm_linux_virtual_machine.gamebot_vm.name
}

output "public_ip_address" {
  description = "Public IP address of the provisioned Azure Ubuntu VM"
  value       = azurerm_public_ip.gamebot_public_ip.ip_address
}

output "ssh_connection_command" {
  description = "SSH command to connect to the Azure VM"
  value       = "ssh -i <private_key_path> ${var.admin_username}@${azurerm_public_ip.gamebot_public_ip.ip_address}"
}

output "website_url" {
  description = "Web address of the deployed Game Recommendation Bot"
  value       = "http://${azurerm_public_ip.gamebot_public_ip.ip_address}"
}

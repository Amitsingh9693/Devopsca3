# =============================================================================
# Terraform Outputs
# =============================================================================

output "public_ip" {
  description = "Public IP address of the provisioned EC2 instance"
  value       = aws_instance.gamebot_server.public_ip
}

output "website_url" {
  description = "Web address of the Game Recommendation Bot"
  value       = "http://${aws_instance.gamebot_server.public_ip}"
}

output "ssh_command" {
  description = "Command to connect to the server via SSH"
  value       = "ssh -i <your-key.pem> ubuntu@${aws_instance.gamebot_server.public_ip}"
}

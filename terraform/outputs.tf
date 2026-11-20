output "server_public_ip" {
  description = "The public IP address of the provisioned Ubuntu 24.04 server"
  value       = aws_instance.gamebot_server.public_ip
}

output "server_public_dns" {
  description = "The public DNS name of the provisioned server"
  value       = aws_instance.gamebot_server.public_dns
}

output "ssh_connection_command" {
  description = "Convenience SSH command to connect to the server"
  value       = "ssh -i <path-to-private-key> ubuntu@${aws_instance.gamebot_server.public_ip}"
}

output "application_url" {
  description = "URL to access the Game Recommendation Bot web interface"
  value       = "http://${aws_instance.gamebot_server.public_ip}"
}

output "backend_health_url" {
  description = "URL for checking backend API health"
  value       = "http://${aws_instance.gamebot_server.public_ip}/api/health"
}

output "nagios_dashboard_url" {
  description = "URL to access the Nagios monitoring dashboard"
  value       = "http://${aws_instance.gamebot_server.public_ip}/nagios4"
}

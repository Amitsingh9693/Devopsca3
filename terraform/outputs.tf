# =============================================================================
# Terraform Outputs - Amazon Web Services (AWS) Infrastructure
# =============================================================================

output "instance_id" {
  description = "AWS EC2 Instance ID"
  value       = aws_instance.gamebot_ec2.id
}

output "public_ip_address" {
  description = "Public IP address of the provisioned AWS EC2 Ubuntu instance"
  value       = aws_instance.gamebot_ec2.public_ip
}

output "availability_zone" {
  description = "Availability Zone of the deployed EC2 instance"
  value       = aws_instance.gamebot_ec2.availability_zone
}

output "ssh_connection_command" {
  description = "SSH connection command to connect to the EC2 instance"
  value       = "ssh -i <private_key_path> ubuntu@${aws_instance.gamebot_ec2.public_ip}"
}

output "website_url" {
  description = "Direct Web URL for the Game Recommendation Bot"
  value       = "http://${aws_instance.gamebot_ec2.public_ip}"
}

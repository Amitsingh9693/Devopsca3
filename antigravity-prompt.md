# UPDATE PROJECT: SWITCH FROM AZURE TO AWS EC2

I want to change my existing Game Recommendation Bot DevOps project from Microsoft Azure to Amazon Web Services (AWS).

IMPORTANT: Only change the cloud infrastructure provider. Do not redesign the project or add complexity.

## 1. Remove Azure Implementation

Inspect the existing Terraform configuration and remove Azure-specific resources and configurations, including:

- Azure Resource Group
- Azure Virtual Network
- Azure Subnet
- Azure Network Security Group
- Azure Public IP
- Azure Network Interface
- Azure Virtual Machine
- AzureRM provider
- Azure CLI authentication instructions

Remove Azure-specific references from README.md and other documentation.

## 2. Implement AWS EC2 Using Terraform

Use Terraform with the official AWS provider:

hashicorp/aws

Provision ONLY the following resources:

1. One AWS EC2 instance.
2. One security group.
3. Use the default VPC and an available subnet.
4. Use an Ubuntu 24.04 LTS AMI.
5. Allocate a public IP address.

Keep the configuration simple and beginner-friendly.

### Security Group

Configure these inbound rules:

- Port 22: SSH access restricted to my public IP.
- Port 80: HTTP access for the Game Recommendation Bot.
- Port 443: HTTPS access if required.

Do not expose port 5000, MongoDB port 27017 or Redis port 6379 publicly.

### EC2 Configuration

- Operating System: Ubuntu 24.04 LTS.
- Instance type: Use a small, subscription-appropriate instance.
- Storage: Use a reasonable root volume.
- Authentication: SSH key pair.

Do not hardcode AWS credentials or private SSH keys.

## 3. Terraform Folder

Keep only these files:

terraform/
  main.tf
  variables.tf
  outputs.tf
  terraform.tfvars.example

Use variables for:

- AWS region.
- EC2 instance type.
- AMI ID.
- Key pair name.
- SSH administrator IP CIDR.
- Root volume size.

Use an appropriate Ubuntu 24.04 AMI for the selected AWS region. Prefer a configurable AMI ID or a Terraform data source.

### Terraform Outputs

Display:

- EC2 instance ID.
- Public IP address.
- Availability zone.
- SSH connection command.

## 4. AWS Authentication

Use AWS CLI authentication.

Check whether AWS CLI is installed.

Use:

aws configure

Verify authentication using:

aws sts get-caller-identity

Do not create or invent AWS access keys.

If credentials are not configured, ask me to configure them.

## 5. Ansible Integration

Keep my existing simple Ansible implementation.

After Terraform creates the EC2 instance:

1. Obtain its public IP address.
2. Update ansible/inventory.ini.
3. Connect using SSH.
4. Execute deploy.yml.
5. Install Node.js, npm and Nginx.
6. Clone or update my GitHub repository.
7. Install backend dependencies.
8. Build the React frontend.
9. Configure Nginx reverse proxy.
10. Start the backend using systemd.

Do not create multiple Ansible roles or unnecessary playbooks.

## 6. Nagios

Keep my existing Nagios implementation.

Monitor only:

1. Website HTTP availability.
2. Node.js backend health endpoint.

Do not add CPU, RAM, disk, MongoDB or Redis monitoring.

## 7. Final Project Architecture

GitHub Repository
       |
       v
Terraform
       |
       v
AWS EC2 – Ubuntu 24.04
       |
       v
Ansible
       |
       v
Install Dependencies and Deploy Application
       |
       v
Game Recommendation Bot Running
       |
       v
Nagios
       |
       v
Monitor Website and Backend

## 8. Important Restrictions

- Use AWS only. Do not use Azure.
- Do not introduce Docker.
- Do not introduce Jenkins.
- Do not introduce Kubernetes.
- Do not introduce CI/CD pipelines.
- Do not create multiple EC2 instances.
- Do not create complicated networking.
- Do not add unnecessary Ansible roles.
- Do not add unnecessary Nagios checks.
- Do not change existing frontend or backend functionality.
- Do not create unnecessary files.
- Do not delete existing application code.

## 9. Implementation Instructions

First inspect my current project and identify all Azure-specific configurations.

Then:

1. Explain which Azure files and configurations need to change.
2. Replace Azure Terraform resources with AWS EC2 resources.
3. Update Terraform variables and outputs.
4. Update Ansible inventory integration.
5. Update README documentation.
6. Validate Terraform configuration.
7. Verify that Ansible can connect to the EC2 instance.
8. Test the application deployment.
9. Verify the two Nagios monitoring checks.

Do not destroy any existing cloud infrastructure automatically.

Ask for confirmation before running terraform destroy or removing any existing cloud resources.

Do not claim success without actually executing and verifying the relevant commands.

FINAL GOAL:

A simple Game Recommendation Bot deployed on one AWS EC2 Ubuntu server using:

- Terraform for infrastructure provisioning.
- Ansible for application deployment.
- Nagios for basic monitoring.

Keep the implementation minimal, practical and suitable for a college DevOps project.
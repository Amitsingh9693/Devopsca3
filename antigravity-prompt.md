# TERRAFORM – MICROSOFT AZURE IMPLEMENTATION

Use Microsoft Azure instead of AWS.

My project must use Terraform to provision one Ubuntu 24.04 Linux Virtual Machine on Microsoft Azure.

### 1. Azure Infrastructure

Create the following resources using Terraform:

1. Azure Resource Group.
2. Azure Virtual Network.
3. One Subnet.
4. Network Security Group.
5. Public IP Address.
6. Network Interface.
7. One Ubuntu 24.04 Linux Virtual Machine.

Keep the infrastructure simple. Do not create multiple VMs or unnecessary networking resources.

### 2. Security Configuration

Configure these inbound rules:

- Port 22: SSH access restricted to my IP address.
- Port 80: HTTP access for the Game Recommendation Bot.
- Port 443: HTTPS access if required.

Do not expose backend port 5000 publicly.

### 3. Terraform Files

Create only:

terraform/
  main.tf
  variables.tf
  outputs.tf
  terraform.tfvars.example

Use the official Azure Resource Manager Terraform provider:

hashicorp/azurerm

Use variables for:
- Azure location.
- Resource group name.
- VM name.
- VM size.
- Administrator username.
- SSH public key.
- Administrator IP CIDR.

Do not hardcode credentials or private SSH keys.

### 4. Terraform Outputs

Display:
- Azure Resource Group name.
- Virtual Machine name.
- Public IP address.
- SSH connection command.

### 5. Azure Authentication

Use Azure CLI authentication.

Before running Terraform, verify that Azure CLI is installed and authenticated.

Use:

az login

Check the active subscription:

az account show

If multiple subscriptions exist, let me select the correct subscription.

Do not invent subscription IDs or credentials.

### 6. Ansible Integration

After Terraform creates the Azure VM:

1. Obtain its public IP.
2. Add the IP to the Ansible inventory.
3. Connect through SSH.
4. Execute the existing simple Ansible deployment playbook.
5. Deploy the Game Recommendation Bot.

Do not introduce additional Ansible roles or complex automation.

### 7. Remaining Tools

Keep the existing implementation unchanged:

- Ansible: Install dependencies and deploy the application.
- Nagios: Monitor website HTTP availability and backend health.

Do not use AWS EC2, AWS security groups, AWS VPC or AWS-specific Terraform resources.

The final deployment must use Microsoft Azure exclusively.

Keep the project minimal and suitable for a college DevOps practical demonstration.
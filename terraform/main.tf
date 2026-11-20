# =============================================================================
# Terraform - Microsoft Azure Infrastructure for Game Recommendation Bot
# Provisions:
#   1. Azure Resource Group
#   2. Azure Virtual Network
#   3. One Subnet
#   4. Network Security Group (Ports 22, 80, 443)
#   5. Public IP Address
#   6. Network Interface (NIC)
#   7. One Ubuntu 24.04 Linux Virtual Machine
# =============================================================================

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# -----------------------------------------------------------------------------
# 1. Azure Resource Group
# -----------------------------------------------------------------------------
resource "azurerm_resource_group" "gamebot_rg" {
  name     = var.resource_group_name
  location = var.azure_location

  tags = {
    Project     = "Game Recommendation Bot"
    Environment = "College DevOps Project"
    ManagedBy   = "Terraform"
  }
}

# -----------------------------------------------------------------------------
# 2. Azure Virtual Network
# -----------------------------------------------------------------------------
resource "azurerm_virtual_network" "gamebot_vnet" {
  name                = "${var.vm_name}-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.gamebot_rg.location
  resource_group_name = azurerm_resource_group.gamebot_rg.name

  tags = {
    Project = "Game Recommendation Bot"
  }
}

# -----------------------------------------------------------------------------
# 3. One Subnet
# -----------------------------------------------------------------------------
resource "azurerm_subnet" "gamebot_subnet" {
  name                 = "${var.vm_name}-subnet"
  resource_group_name  = azurerm_resource_group.gamebot_rg.name
  virtual_network_name = azurerm_virtual_network.gamebot_vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

# -----------------------------------------------------------------------------
# 4. Network Security Group (NSG)
# Inbound: Port 22 (SSH), Port 80 (HTTP), Port 443 (HTTPS)
# Port 5000 is intentionally NOT exposed publicly
# -----------------------------------------------------------------------------
resource "azurerm_network_security_group" "gamebot_nsg" {
  name                = "${var.vm_name}-nsg"
  location            = azurerm_resource_group.gamebot_rg.location
  resource_group_name = azurerm_resource_group.gamebot_rg.name

  security_rule {
    name                       = "Allow-SSH"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.admin_ip_cidr
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-HTTP"
    priority                   = 1002
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-HTTPS"
    priority                   = 1003
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = {
    Project = "Game Recommendation Bot"
  }
}

# -----------------------------------------------------------------------------
# 5. Public IP Address
# -----------------------------------------------------------------------------
resource "azurerm_public_ip" "gamebot_public_ip" {
  name                = "${var.vm_name}-pip"
  location            = azurerm_resource_group.gamebot_rg.location
  resource_group_name = azurerm_resource_group.gamebot_rg.name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    Project = "Game Recommendation Bot"
  }
}

# -----------------------------------------------------------------------------
# 6. Network Interface (NIC) & Security Group Association
# -----------------------------------------------------------------------------
resource "azurerm_network_interface" "gamebot_nic" {
  name                = "${var.vm_name}-nic"
  location            = azurerm_resource_group.gamebot_rg.location
  resource_group_name = azurerm_resource_group.gamebot_rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.gamebot_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.gamebot_public_ip.id
  }

  tags = {
    Project = "Game Recommendation Bot"
  }
}

resource "azurerm_network_interface_security_group_association" "gamebot_nic_nsg" {
  network_interface_id      = azurerm_network_interface.gamebot_nic.id
  network_security_group_id = azurerm_network_security_group.gamebot_nsg.id
}

# -----------------------------------------------------------------------------
# 7. One Ubuntu 24.04 Linux Virtual Machine
# -----------------------------------------------------------------------------
resource "azurerm_linux_virtual_machine" "gamebot_vm" {
  name                  = var.vm_name
  resource_group_name   = azurerm_resource_group.gamebot_rg.name
  location              = azurerm_resource_group.gamebot_rg.location
  size                  = var.vm_size
  admin_username        = var.admin_username
  network_interface_ids = [azurerm_network_interface.gamebot_nic.id]

  admin_ssh_key {
    username   = var.admin_username
    public_key = file(var.ssh_public_key_path)
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = 30
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  tags = {
    Name = var.vm_name
    OS   = "Ubuntu 24.04 LTS"
    Role = "Game Recommendation Bot Host"
  }
}

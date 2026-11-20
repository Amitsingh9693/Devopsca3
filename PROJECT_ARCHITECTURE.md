# System & DevOps Architecture – Game Recommendation Bot (Microsoft Azure)

## 1. Project Overview

The **Game Recommendation Bot (GameGuru)** is an interactive, full-stack gaming recommendation platform built using **React 19, Vite, Node.js, Express, and MongoDB**, with **Redis** response caching and the **RAWG Video Games Database API**.

The project implements a streamlined, beginner-friendly DevOps automation and monitoring architecture using:
1. **Terraform**: Cloud Infrastructure Provisioning on **Microsoft Azure** (Ubuntu 24.04 Linux Virtual Machine).
2. **Ansible**: Automated Server Configuration and Application Deployment.
3. **Nagios Core**: Real-time Monitoring for Website HTTP Availability and Backend Health.

---

## 2. High-Level Architecture Diagram

```mermaid
flowchart TD
    User["End-User Browser"] -->|Port 80 (HTTP)| Nginx["Nginx Web Server & Reverse Proxy"]

    subgraph AzureCloud ["Microsoft Azure Cloud (East US)"]
        subgraph RG ["Resource Group: rg-gamebot-devops"]
            subgraph VNet ["Virtual Network: 10.0.0.0/16"]
                subgraph Subnet ["Subnet: 10.0.1.0/24"]
                    NIC["Network Interface (NIC)"]
                    NSG["NSG: Inbound 22, 80, 443\n(Port 5000 Blocked)"]
                    PIP["Static Public IP"]
                    
                    subgraph AzureVM ["Ubuntu 24.04 Linux VM (Standard_B1s)"]
                        Nginx -->|Serve Static SPA| Frontend["React 19 Frontend (/var/www/gamebot/frontend/dist)"]
                        Nginx -->|Reverse Proxy /api/ to 127.0.0.1:5000| Backend["Node.js Express API (systemd: gamebot.service)"]
                        Backend -->|Session History| Mongo[("MongoDB :27017")]
                        Backend -->|Cache (1 hr TTL)| Redis[("Redis :6379")]
                    end
                end
            end
        end
    end

    Backend -->|Game Metadata Queries| RAWG["RAWG Video Games Database API"]

    subgraph Observability ["Nagios Core Monitoring Engine"]
        Check1["1. Website HTTP Check (Port 80)"]
        Check2["2. Backend Health Check (/health Port 5000)"]
    end

    Check1 -.->|Poll HTTP 200| Nginx
    Check2 -.->|Poll Status UP| Backend
```

---

## 3. DevOps Deployment Workflow

```mermaid
sequenceDiagram
    autonumber
    actor Dev as Developer / Student
    participant CLI as Azure CLI (az)
    participant TF as Terraform
    participant Azure as Microsoft Azure
    participant ANS as Ansible
    participant VM as Azure Ubuntu 24.04 VM
    participant NAG as Nagios Core

    Dev->>CLI: az login && az account show
    CLI-->>Dev: Active Azure Subscription Confirmed

    Dev->>TF: terraform init && terraform apply
    TF->>Azure: Provision RG, VNet, Subnet, NSG, Public IP, NIC & VM
    Azure-->>TF: Azure Infrastructure Provisioned
    TF-->>Dev: Output: public_ip_address, ssh_connection_command

    Dev->>ANS: Update inventory.ini with Azure Public IP
    Dev->>ANS: ansible-playbook deploy.yml
    ANS->>VM: 1. Update apt packages & install git, curl, ufw
    ANS->>VM: 2. Install Node.js 20.x & npm
    ANS->>VM: 3. Install Nginx web server
    ANS->>VM: 4. Clone / sync application code to /var/www/gamebot
    ANS->>VM: 5. Configure backend .env & install dependencies
    ANS->>VM: 6. Build React frontend (npm run build)
    ANS->>VM: 7. Configure Nginx reverse proxy
    ANS->>VM: 8. Register systemd service (gamebot.service)
    ANS->>VM: 9. Start & enable Nginx & backend service
    VM-->>ANS: Game Recommendation Bot is Live!

    Dev->>NAG: Deploy services.cfg to Nagios Core
    NAG->>VM: Poll Port 80 (Website HTTP) & Port 5000 (/health)
    NAG-->>Dev: Green "OK" status on Nagios Dashboard
```

---

## 4. Microsoft Azure Infrastructure Specification

The Terraform configuration in [`terraform/`](file:///C:/Users/amits/OneDrive/Desktop/Devopsca3/terraform/) provisions the 7 required Azure resources:

1. **`azurerm_resource_group`**: Resource group container named `rg-gamebot-devops` in region `eastus`.
2. **`azurerm_virtual_network`**: Virtual Network (`gamebot-vm-vnet`) with CIDR block `10.0.0.0/16`.
3. **`azurerm_subnet`**: Dedicated subnet (`gamebot-vm-subnet`) with address prefix `10.0.1.0/24`.
4. **`azurerm_network_security_group`**: NSG enforcing strict inbound traffic rules:
   - **Port 22 (SSH)**: Priority 1001, restricted to administrator IP CIDR.
   - **Port 80 (HTTP)**: Priority 1002, open for web application traffic.
   - **Port 443 (HTTPS)**: Priority 1003, open for secure traffic.
   - **Backend Port 5000**: **Blocked from public internet access** (accessible internally via Nginx reverse proxy).
5. **`azurerm_public_ip`**: Static Standard SKU public IP address.
6. **`azurerm_network_interface`**: Dynamic private IP allocation associated with the subnet and NSG.
7. **`azurerm_linux_virtual_machine`**:
   - Canonical Ubuntu 24.04 LTS (`Canonical:ubuntu-24_04-lts:server:latest`).
   - Default VM SKU: `Standard_B1s` (1 vCPU, 1 GiB RAM) or `Standard_B2s` (2 vCPU, 4 GiB RAM).
   - Admin username: `azureuser`.
   - SSH authentication using local public key (`~/.ssh/id_rsa.pub`).
   - OS disk: 30GB Standard SSD (`Standard_LRS`).

---

## 5. Security & Isolation Model

- **No Public Backend Port**: The Express API listens on `127.0.0.1:5000` and is reverse-proxied by Nginx on port 80. Port 5000 is intentionally excluded from the Azure NSG.
- **Database Boundary**: MongoDB (`27017`) and Redis (`6379`) bind strictly to localhost, protecting application data from internet exposure.
- **Credential Protection**: The RAWG API key and database strings are managed through a protected `.env` file (`chmod 0600`) and excluded via `.gitignore`.

# System & DevOps Architecture – Game Recommendation Bot (AWS EC2)

## 1. Project Overview

The **Game Recommendation Bot (GameGuru)** is an interactive, full-stack gaming recommendation platform built using **React 19, Vite, Node.js, Express, and MongoDB**, with **Redis** response caching and the **RAWG Video Games Database API**.

The project implements a streamlined, beginner-friendly DevOps automation and monitoring architecture using:
1. **Terraform**: Cloud Infrastructure Provisioning on **Amazon Web Services (AWS)** (One Ubuntu 24.04 Linux EC2 Instance).
2. **Ansible**: Automated Server Configuration and Application Deployment.
3. **Nagios Core**: Real-time Monitoring for Website HTTP Availability and Backend Health.

---

## 2. High-Level Architecture Diagram

```mermaid
flowchart TD
    User["End-User Browser"] -->|Port 80 (HTTP)| Nginx["Nginx Web Server & Reverse Proxy"]

    subgraph AWSCloud ["Amazon Web Services (AWS) - Default VPC"]
        subgraph Subnet ["Default Subnet (Publicly Accessible)"]
            SG["Security Group: gamebot-sg\nInbound: 22 (SSH), 80 (HTTP), 443 (HTTPS)\nPorts 5000, 27017, 6379 Blocked"]
            PubIP["Public IPv4 Address"]
            
            subgraph EC2Instance ["AWS EC2: Ubuntu 24.04 LTS (t2.micro / t3.micro)"]
                Nginx -->|Serve Static SPA| Frontend["React 19 Frontend (/var/www/gamebot/frontend/dist)"]
                Nginx -->|Reverse Proxy /api/ to 127.0.0.1:5000| Backend["Node.js Express API (systemd: gamebot.service)"]
                Backend -->|Session History| Mongo[("MongoDB :27017")]
                Backend -->|Cache (1 hr TTL)| Redis[("Redis :6379")]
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
    participant CLI as AWS CLI (aws)
    participant TF as Terraform
    participant AWS as Amazon Web Services (AWS)
    participant ANS as Ansible
    participant EC2 as AWS EC2 Ubuntu 24.04
    participant NAG as Nagios Core

    Dev->>CLI: aws configure && aws sts get-caller-identity
    CLI-->>Dev: Active AWS Identity Confirmed

    Dev->>TF: terraform init && terraform apply
    TF->>AWS: Provision Security Group, Key Pair, and EC2 Instance in Default VPC
    AWS-->>TF: EC2 Instance Running with Public IP
    TF-->>Dev: Output: public_ip_address, ssh_connection_command

    Dev->>ANS: Update inventory.ini with AWS Public IP (user: ubuntu)
    Dev->>ANS: ansible-playbook deploy.yml
    ANS->>EC2: 1. Update apt packages & install git, curl, ufw
    ANS->>EC2: 2. Install Node.js 20.x & npm
    ANS->>EC2: 3. Install Nginx web server
    ANS->>EC2: 4. Clone / sync application code to /var/www/gamebot
    ANS->>EC2: 5. Configure backend .env & install dependencies
    ANS->>EC2: 6. Build React frontend (npm run build)
    ANS->>EC2: 7. Configure Nginx reverse proxy
    ANS->>EC2: 8. Register systemd service (gamebot.service)
    ANS->>EC2: 9. Start & enable Nginx & backend service
    EC2-->>ANS: Game Recommendation Bot is Live!

    Dev->>NAG: Deploy services.cfg to Nagios Core
    NAG->>EC2: Poll Port 80 (Website HTTP) & Port 5000 (/health)
    NAG-->>Dev: Green "OK" status on Nagios Dashboard
```

---

## 4. AWS Infrastructure Specification

The Terraform configuration in [`terraform/`](file:///C:/Users/amits/OneDrive/Desktop/Devopsca3/terraform/) provisions the required AWS resources:

1. **`aws_security_group`**: Dedicated security group enforcing strict inbound traffic rules:
   - **Port 22 (SSH)**: Inbound restricted to administrator IP CIDR.
   - **Port 80 (HTTP)**: Inbound open for web traffic from `0.0.0.0/0`.
   - **Port 443 (HTTPS)**: Inbound open for secure web traffic.
   - **Backend Port 5000, MongoDB (27017), Redis (6379)**: **Blocked from public internet access** (accessible internally via Nginx reverse proxy / localhost).
   - **Egress**: Unrestricted outbound internet connectivity.
2. **`aws_key_pair`**: Uploads local SSH public key (`~/.ssh/id_rsa.pub`) to AWS for secure key-based authentication.
3. **`aws_instance`**:
   - Operating System: Canonical Ubuntu 24.04 LTS (`amd64`).
   - Default Instance Type: `t2.micro` or `t3.micro`.
   - Default VPC & Subnet: Utilizes standard default VPC for simple, zero-overhead connectivity.
   - Public IP: Directly allocated (`associate_public_ip_address = true`).
   - Root EBS Volume: 30 GB `gp3` solid-state storage.
   - Admin Username: `ubuntu`.

---

## 5. Security & Isolation Model

- **No Public Backend Port**: The Express API listens on `127.0.0.1:5000` and is reverse-proxied by Nginx on port 80. Port 5000 is intentionally excluded from the AWS Security Group.
- **Database Boundary**: MongoDB (`27017`) and Redis (`6379`) bind strictly to localhost, protecting application data from internet exposure.
- **Credential Protection**: The RAWG API key and database strings are managed through a protected `.env` file (`chmod 0600`) and excluded via `.gitignore`.

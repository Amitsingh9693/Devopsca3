# Game Recommendation Bot – DevOps Automation and Monitoring Using Terraform, Ansible and Nagios

A modern, enterprise-ready full-stack gaming recommendation platform powered by React, Node.js Express, MongoDB, and Redis, automated end-to-end using **Terraform (Infrastructure as Code)**, **Ansible (Configuration Management & Application Deployment)**, and **Nagios Core (Infrastructure & Application Monitoring)** on **Ubuntu 24.04**.

---

## 1. Project Introduction

**Game Recommendation Bot (GameGuru)** is an interactive, responsive web application that helps gamers discover top-rated games tailored to their preferences. Users converse with a friendly bot interface, dynamically filter games across genres, gaming platforms, and community tags, and receive rich recommendation cards containing metacritic scores, ratings, descriptions, and cover art.

This repository implements the full DevOps lifecycle: provisioning production-grade cloud infrastructure, automating server dependencies and zero-downtime deployment, and configuring proactive health and resource monitoring.

---

## 2. Problem Statement

Manual deployment and maintenance of multi-tier web applications face severe challenges in real-world IT environments:
- **Environment Drift**: Inconsistent system packages across development and production servers lead to the classic "it works on my machine" failure.
- **Slow & Error-Prone Deployments**: Manually configuring reverse proxies, installing database engines, building frontend single-page apps, and managing system services increases downtime risks.
- **Lack of Observability**: When an API endpoint fails, database crashes, or memory saturates, operators are often unaware until end-users complain.

---

## 3. Project Objectives

1. **Automate Infrastructure Provisioning**: Utilize Terraform to declare and provision an Ubuntu 24.04 virtual machine with secured firewall rules, SSH keys, and networking.
2. **Automate Server Configuration & Deployment**: Implement modular, idempotent Ansible roles to configure Node.js, MongoDB, Redis, Nginx reverse proxy, and systemd service management.
3. **Comprehensive Health & Resource Monitoring**: Configure Nagios Core to monitor website uptime, backend endpoints, database processes, CPU load, memory utilization, and storage.
4. **Preserve Application Integrity**: Retain the complete gaming recommendation features, caching optimizations, and UI aesthetics while upgrading deployment architecture.

---

## 4. Technology Stack

- **Frontend**: React 19, Vite 8, Tailwind CSS v4, Axios, Lucide React
- **Backend**: Node.js v20/v22, Express.js 5, Mongoose 9
- **Databases & Cache**: MongoDB 7.0/8.0 (Session History), Redis (API Response Cache with 1-hour TTL)
- **External Integration**: RAWG Video Games Database API
- **Web Server / Reverse Proxy**: Nginx
- **Infrastructure as Code (IaC)**: Terraform (v1.5+)
- **Configuration Management**: Ansible Core (v2.16+)
- **Operating System**: Ubuntu 24.04 LTS (Noble Numbat)
- **Monitoring & Observability**: Nagios Core 4.x & Nagios Monitoring Plugins
- **Version Control**: Git & GitHub

---

## 5. System Architecture

```mermaid
flowchart TD
    User["User Web Browser"] -->|Port 80 HTTP| Nginx["Nginx Web Server"]
    Nginx -->|Serve Static SPA| ReactApp["React 19 Frontend (/var/www/gamebot/frontend/dist)"]
    Nginx -->|Reverse Proxy /api/ to 127.0.0.1:5000| Backend["Node.js Express API (systemd: gamebot.service)"]
    
    Backend -->|History Logging| Mongo[("MongoDB :27017")]
    Backend -->|Read/Write Cache| Redis[("Redis :6379")]
    Backend -->|API Queries| RAWG["RAWG Video Games Database API"]
    
    subgraph Monitoring ["Nagios Core Monitoring Engine"]
        N1["1. Website HTTP Availability (:80)"]
        N2["2. Nginx Service (:80)"]
        N3["3. Node.js Backend API (/health :5000)"]
        N4["4. MongoDB Service (:27017)"]
        N5["5. Redis Cache Service (:6379)"]
        N6["6. CPU Utilization Check"]
        N7["7. Memory Utilization Check"]
        N8["8. Disk Utilization Check"]
    end
    
    Monitoring -.->|Monitors| Nginx
    Monitoring -.->|Monitors| Backend
    Monitoring -.->|Monitors| Mongo
    Monitoring -.->|Monitors| Redis
```

For the complete architectural design and data flow specifications, see [PROJECT_ARCHITECTURE.md](PROJECT_ARCHITECTURE.md).

---

## 6. Complete Folder Structure

```text
Devopsca3/
├── backend/                              # Node.js Express Backend
│   ├── config/                           # MongoDB & Redis client initializers
│   │   ├── db.js
│   │   └── redis.js
│   ├── controllers/                      # Recommendation & metadata logic
│   │   └── recommendationController.js
│   ├── models/                           # Mongoose data models
│   │   └── History.js
│   ├── routes/                           # Express routing declarations
│   │   └── recommendationRoutes.js
│   ├── services/                         # RAWG API & Redis caching services
│   │   ├── rawgService.js
│   │   └── redisService.js
│   ├── package.json
│   ├── package-lock.json
│   ├── server.js                         # Application entrypoint with /health
│   └── .env.example                      # Production template variables
│
├── frontend/                             # React 19 Frontend (Vite)
│   ├── public/                           # Static icons and assets
│   ├── src/                              # React components, pages, services
│   │   ├── components/                   # ChatBox, FilterSection, RecommendationCard
│   │   ├── pages/                        # Home page
│   │   ├── services/api.js               # Dynamic API client (/api)
│   │   ├── App.jsx
│   │   └── main.jsx
│   ├── package.json
│   ├── package-lock.json
│   ├── index.html
│   └── vite.config.js                    # Vite configuration with proxy
│
├── terraform/                            # Infrastructure as Code
│   ├── provider.tf                       # Provider definitions (AWS/Ubuntu 24.04)
│   ├── main.tf                           # VPC, Subnet, Security Groups, EC2
│   ├── variables.tf                      # Parametric infrastructure inputs
│   ├── outputs.tf                        # Public IP, DNS, health URLs
│   └── terraform.tfvars.example          # Sample variable configuration
│
├── ansible/                              # Configuration Management & Deployment
│   ├── ansible.cfg                       # Inventory & execution settings
│   ├── inventory/
│   │   └── hosts.ini                     # Target host definitions
│   ├── playbooks/
│   │   ├── site.yml                      # Master playbook
│   │   ├── install.yml                   # Dependencies & services
│   │   └── deploy.yml                    # Application build & service rollout
│   └── roles/
│       ├── common/                       # Apt packages, UFW firewall, timezone
│       ├── nodejs/                       # NodeSource Node.js v20 LTS & npm
│       ├── nginx/                        # Reverse proxy site configuration
│       ├── mongodb/                      # MongoDB 7.0/8.0 database service
│       ├── redis/                        # Redis caching server service
│       └── gamebot/                      # App sync, build, systemd service
│
├── nagios/                               # Proactive Infrastructure Monitoring
│   ├── commands.cfg                      # Command templates for 8 core checks
│   ├── hosts.cfg                         # Host and hostgroup definitions
│   ├── services.cfg                      # Service check configurations
│   └── README.md                         # Nagios configuration guide
│
├── scripts/                              # Operational Scripts
│   ├── start.sh                          # Service bootstrap / restart script
│   └── health-check.sh                   # Comprehensive 7-point health check
│
├── .env.example                          # Root environment template
├── .gitignore                            # Excludes secrets, terraform state, build artifacts
├── PROJECT_ARCHITECTURE.md               # Detailed architecture documentation
└── README.md                             # Master documentation
```

---

## 7. Prerequisites

Before starting, ensure the following tools are installed:
- **Terraform** (`>= 1.5.0`): [Download Terraform](https://developer.hashicorp.com/terraform/install)
- **Ansible** (`>= 2.16.0`): Available on Ubuntu / WSL via `sudo apt install ansible`
- **Node.js** (`>= 20.x`) and **npm**: [Download Node.js](https://nodejs.org/)
- **SSH Key Pair**: `ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa`
- **RAWG API Key**: A free API key obtained from [RAWG.io](https://rawg.io/apidocs)

---

## 8. Installation & Setup Instructions

### Clone the Repository
```bash
git clone https://github.com/Amitsingh9693/Devopsca3.git
cd Devopsca3
```

---

## 9. Terraform Setup & Infrastructure Commands

The Terraform configuration provisions an Ubuntu 24.04 server with appropriate security group ports (22, 80, 443, 5000):

```bash
cd terraform

# 1. Copy sample variables
cp terraform.tfvars.example terraform.tfvars

# 2. Edit terraform.tfvars with your region and key details
# nano terraform.tfvars

# 3. Initialize Terraform providers
terraform init

# 4. Validate configuration syntax
terraform validate

# 5. Review execution plan
terraform plan

# 6. Apply infrastructure changes
terraform apply -auto-approve
```

### Terraform Outputs
After successful provisioning, Terraform outputs the server connection details:
- `server_public_ip`: Public IP address of the provisioned server.
- `ssh_connection_command`: Pre-formatted SSH login command.
- `application_url`: Direct URL to the Game Recommendation Bot (`http://<IP>`).
- `backend_health_url`: Health check URL (`http://<IP>/api/health`).
- `nagios_dashboard_url`: Monitoring dashboard URL (`http://<IP>/nagios4`).

---

## 10. Ansible Setup & Server Configuration

### 1. Update Inventory
Edit `ansible/inventory/hosts.ini` and set your server's public IP address:

```ini
[gamebot_servers]
gamebot-prod ansible_host=YOUR_SERVER_PUBLIC_IP ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/id_rsa

[monitoring_servers]
monitoring-prod ansible_host=YOUR_SERVER_PUBLIC_IP ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/id_rsa
```

*(Note: For local testing in WSL or an existing Ubuntu VM, leave `ansible_connection=local` and `127.0.0.1`)*

### 2. Verify Inventory Connectivity
```bash
cd ansible
ansible -i inventory/hosts.ini all -m ping
```

### 3. Syntax Verification
```bash
ansible-playbook -i inventory/hosts.ini --syntax-check playbooks/site.yml
```

---

## 11. Application Deployment Instructions

Deploy the entire stack in one automated command:

```bash
# Execute the master orchestration playbook
ansible-playbook -i inventory/hosts.ini playbooks/site.yml
```

### Modular Playbook Execution (Optional)
- **Install foundational packages & databases only**:
  ```bash
  ansible-playbook -i inventory/hosts.ini playbooks/install.yml
  ```
- **Deploy / update application code & restart services only**:
  ```bash
  ansible-playbook -i inventory/hosts.ini playbooks/deploy.yml
  ```

---

## 12. Nagios Core Installation & Configuration

On the monitoring server (or local Ubuntu 24.04 instance):

### 1. Install Nagios Core & Plugins
```bash
sudo apt update
sudo apt install -y nagios4 nagios-plugins-contrib monitoring-plugins-basic monitoring-plugins-common
```

### 2. Create Web Console Administrator Credentials
```bash
sudo htpasswd -c /etc/nagios4/htpasswd.users nagiosadmin
```

### 3. Deploy Gamebot Monitoring Definitions
```bash
sudo mkdir -p /etc/nagios4/conf.d/gamebot
sudo cp nagios/commands.cfg /etc/nagios4/conf.d/gamebot/
sudo cp nagios/hosts.cfg /etc/nagios4/conf.d/gamebot/
sudo cp nagios/services.cfg /etc/nagios4/conf.d/gamebot/
```

### 4. Validate Configuration Syntax
```bash
sudo nagios4 -v /etc/nagios4/nagios.cfg
```

### 5. Restart Nagios Service
```bash
sudo systemctl restart nagios4
sudo systemctl enable nagios4
```

---

## 13. Monitoring Instructions

Open your browser and navigate to:
```text
http://<SERVER_IP>/nagios4
```
Log in using username `nagiosadmin` and your chosen password. Click **Services** in the navigation bar to inspect the 8 configured checks:

1. **Website HTTP Availability**: Validates that Nginx serves the React application on port 80.
2. **Nginx Web Server Service**: Verifies Nginx daemon responsiveness and process state.
3. **Node.js Backend API Service**: Queries `http://127.0.0.1:5000/health` and verifies that the payload returns `"status": "UP"`.
4. **MongoDB Database Service**: Monitors port 27017 socket responsiveness.
5. **Redis In-Memory Cache Service**: Monitors port 6379 connectivity and response time.
6. **CPU Utilization**: Warns if system load average exceeds 4.0 (critical at 8.0).
7. **Memory Utilization**: Warns if RAM usage exceeds 80% (critical at 90%).
8. **Disk Utilization**: Warns if root filesystem free space falls below 20% (critical at 10%).

---

## 14. Testing & Verification Procedures

### 1. Run Automated Health Check Script
Execute the provided health-check script on the target host:
```bash
chmod +x scripts/health-check.sh scripts/start.sh
./scripts/health-check.sh
```

### 2. Manual Backend Verification
```bash
curl -i http://localhost:5000/health
```
Expected output:
```json
{
  "status": "UP",
  "service": "game-recommendation-backend",
  "uptime": 240,
  "timestamp": "2026-11-20T12:00:00.000Z",
  "databases": {
    "mongodb": "connected",
    "redis": "connected"
  }
}
```

### 3. Verify Redis Caching
Run `redis-cli monitor` in one terminal and send a recommendation request from the frontend. The first request retrieves data from RAWG and sets the key in Redis (`SETEX recs:... 3600`); identical subsequent requests are served instantly from Redis cache (`GET recs:...`).

### 4. Verify MongoDB Query Logging
```bash
mongosh --eval "use game-recommendations; db.histories.find().sort({createdAt: -1}).limit(3);"
```

---

## 15. Troubleshooting Guide

| Issue | Probable Cause | Resolution |
|-------|----------------|------------|
| Nginx returns `502 Bad Gateway` | Node.js backend is down or restarting | Check systemd service status: `sudo systemctl status gamebot`. Inspect logs with `sudo journalctl -u gamebot -n 50`. |
| Nagios reports `CRITICAL - Socket timeout` on MongoDB | MongoDB daemon is not running | Run `sudo systemctl restart mongod` and check port via `ss -tulpn \| grep 27017`. |
| Redis cache errors in backend logs | Redis not listening on 127.0.0.1:6379 | Verify Redis status: `sudo systemctl status redis-server` and test with `redis-cli ping`. |
| Frontend displays blank page on refresh | Nginx missing SPA fallback rule | Ensure `try_files $uri $uri/ /index.html;` is present in `/etc/nginx/sites-available/gamebot.conf`. |
| Ansible playbook fails on `apt` lock | Background unattended upgrades running | Run `sudo killall apt apt-get` or wait 1-2 minutes, then re-run the playbook. |

---

## 16. Screenshots to Capture for Project Demonstration

When presenting or submitting your project evaluation, capture screenshots of the following views:

1. **Terraform Execution**: Terminal screenshot showing `terraform apply` output with completed outputs (`server_public_ip`, `application_url`).
2. **Ansible Playbook Run**: Terminal screenshot showing `ansible-playbook playbooks/site.yml` completing with `PLAY RECAP` showing zero failed tasks.
3. **Application Home Screen**: Browser showing the GameGuru chatbot greeting and filter buttons.
4. **Recommendation Results**: Browser showing game recommendation cards populated with cover images, ratings, and descriptions.
5. **Nagios Dashboard Overview**: Browser showing the Nagios Core web interface (`/nagios4`) with host `gamebot-server` in `UP` state.
6. **Nagios Services Grid**: Browser showing all 8 service checks with green `OK` status indicators.
7. **Health Check Script**: Terminal screenshot showing `./scripts/health-check.sh` passing all 7 verification steps.
8. **Systemd Service Status**: Terminal screenshot showing `systemctl status gamebot` running active (running).

---

## 17. Security & Best Practices

- All secrets (API keys, database strings) are loaded strictly via environment variables.
- Production environment files are permission-restricted (`chmod 0600`).
- No private keys, cloud credentials, or state files are tracked in version control.
- Nginx acts as a reverse proxy shield, keeping Node.js, MongoDB, and Redis off public-facing ports.

---

## 👨‍💻 Author & Maintainer

**Amit Kumar**  
Lead DevOps & Full-Stack Developer  
[GitHub Profile](https://github.com/Amitsingh9693)

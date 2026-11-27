# Game Recommendation Bot – AWS EC2 DevOps Project

A full-stack, beginner-friendly DevOps automation project for the **Game Recommendation Bot (GameGuru)**. This project demonstrates cloud infrastructure provisioning, automated configuration management, and application monitoring using:

1. **Terraform**: Provisions one **Ubuntu 24.04 Linux EC2 Instance on Amazon Web Services (AWS)**.
2. **Ansible**: Automated Server Configuration & Application Deployment via a single playbook.
3. **Nagios Core**: Real-time Monitoring for Website HTTP Availability and Backend Health.

---

## 1. Project Introduction

**Game Recommendation Bot (GameGuru)** is an interactive web application that recommends top-rated games based on user-selected genres, platforms, and community tags. It features:
- **Frontend**: React 19 single-page application built with Vite and Tailwind CSS.
- **Backend**: Node.js Express REST API.
- **Database**: MongoDB for session search history tracking.
- **Cache**: Redis for 1-hour recommendation query caching.
- **External API**: RAWG Video Games Database API.

---

## 2. Why These DevOps Tools Are Used

- **Why Terraform on AWS?**
  Terraform provides **Infrastructure as Code (IaC)** using the official `hashicorp/aws` provider. Instead of clicking around the AWS Management Console, Terraform provisions the Security Group, SSH Key Pair, and Ubuntu 24.04 EC2 instance inside the default VPC with a single command (`terraform apply`).

- **Why Ansible?**
  Ansible automates **Configuration Management and Deployment**. With a single playbook (`deploy.yml`), Ansible connects to the AWS EC2 instance via SSH, installs Node.js 20.x, builds the React frontend, configures Nginx, and registers the backend systemd service.

- **Why Nagios Core?**
  Nagios Core provides **Continuous Monitoring**. It automatically checks the website on port 80 and the backend health endpoint `/health` every minute, notifying administrators immediately if downtime occurs.

---

## 3. Technology Stack

| Category | Technology | Purpose |
|---|---|---|
| **Frontend** | React 19, Vite, Tailwind CSS | Chatbot UI and interactive game filters |
| **Backend** | Node.js, Express.js | REST API routing and logic |
| **Database** | MongoDB | Stores user session filter history |
| **Cache** | Redis | Caches RAWG API queries for 1 hour |
| **External API** | RAWG API | Provides real-time game data |
| **Web Server** | Nginx | Reverse proxy & static frontend web host |
| **Cloud Provider** | Amazon Web Services (AWS) | Hosts the Ubuntu 24.04 EC2 Instance |
| **IaC** | Terraform (v1.5+) | Provisions AWS infrastructure (`hashicorp/aws`) |
| **Config Management** | Ansible (v2.16+) | Automates server setup & deployment |
| **Monitoring** | Nagios Core | Monitors website & backend health |
| **OS** | Ubuntu 24.04 LTS | Target server operating system |

---

## 4. Final Project Directory Structure

```text
Devopsca3/
│
├── backend/                              # Node.js Express REST API
│   ├── config/                           # MongoDB & Redis client initializers
│   ├── controllers/                      # Recommendation controller
│   ├── models/                           # History Mongoose schema
│   ├── routes/                           # API routes
│   ├── services/                         # RAWG & Redis services
│   ├── package.json
│   ├── package-lock.json
│   ├── server.js                         # Server entrypoint with /health endpoint
│   └── .env.example
│
├── frontend/                             # React 19 Single Page App (Vite)
│   ├── public/                           # Static icons
│   ├── src/                              # React components, pages, services
│   ├── package.json
│   ├── package-lock.json
│   ├── index.html
│   └── vite.config.js
│
├── terraform/                            # Stage 1: AWS EC2 Infrastructure
│   ├── main.tf                           # EC2 instance, Security Group, SSH Key Pair
│   ├── variables.tf                      # AWS region, instance type, AMI, key pair
│   ├── outputs.tf                        # Public IP, instance ID, AZ, SSH command
│   └── terraform.tfvars.example          # Sample configuration values
│
├── ansible/                              # Stage 2: Configuration & Deployment
│   ├── inventory.ini                     # Target AWS EC2 public IP address
│   ├── deploy.yml                        # Single deployment playbook (9 tasks)
│   └── ansible.cfg                       # Inventory and privilege configuration
│
├── nagios/                               # Stage 3: Real-Time Monitoring
│   └── services.cfg                      # Website & backend health checks
│
├── .gitignore                            # Excludes node_modules, .env, secrets
├── .env.example                          # Root environment template
├── PROJECT_ARCHITECTURE.md               # AWS system architecture guide
└── README.md                             # Project documentation
```

---

## 5. Prerequisites & AWS Authentication

### 1. Install AWS CLI
- **Windows**: Run `winget install -e --id Amazon.AWSCLI` or download from [aws.amazon.com/cli](https://aws.amazon.com/cli/).
- **Ubuntu / WSL**: Run `sudo apt install awscli` or use the official AWS installer.

### 2. Authenticate with Amazon Web Services
Run the configure command and input your AWS credentials:
```bash
aws configure
```
Prompts:
- **AWS Access Key ID**: Your access key
- **AWS Secret Access Key**: Your secret key
- **Default region name**: `us-east-1` (or your preferred region)
- **Default output format**: `json`

Verify authentication using:
```bash
aws sts get-caller-identity
```

### 3. Generate an SSH Key Pair (if not existing)
```bash
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa
```

---

## 6. Stage 1: Terraform Commands (AWS EC2)

Navigate to the `terraform/` directory:

```bash
cd terraform

# 1. Copy sample variables
cp terraform.tfvars.example terraform.tfvars

# 2. (Optional) Customize region or instance type in terraform.tfvars:
# nano terraform.tfvars

# 3. Initialize the AWS provider plugin
terraform init

# 4. Validate configuration syntax
terraform validate

# 5. Preview the infrastructure plan
terraform plan

# 6. Provision the AWS EC2 infrastructure
terraform apply
```

### Terraform Outputs
After confirmation, Terraform provisions the resources and outputs:
- `instance_id`: The EC2 Instance ID (e.g., `i-0123456789abcdef0`).
- `public_ip_address`: Public IP address of the EC2 instance.
- `availability_zone`: The AWS Availability Zone (e.g., `us-east-1a`).
- `ssh_connection_command`: Pre-formatted SSH connection command:
  ```bash
  ssh -i ~/.ssh/id_rsa ubuntu@<AWS_PUBLIC_IP>
  ```
- `website_url`: Direct URL (`http://<AWS_PUBLIC_IP>`).

---

## 7. Stage 2: Ansible Commands (Deployment)

Navigate to the `ansible/` directory:

```bash
cd ../ansible

# 1. Edit inventory.ini to add your AWS EC2 Public IP:
# nano inventory.ini
# Example:
# aws-ec2 ansible_host=54.210.12.34 ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/id_rsa

# 2. Test SSH connectivity to the EC2 instance:
ansible -i inventory.ini all -m ping

# 3. Deploy the application:
ansible-playbook -i inventory.ini deploy.yml
```

### What `deploy.yml` Does:
1. Updates Ubuntu packages and installs `git`, `curl`, and `ufw`.
2. Installs **Node.js 20.x** and **npm** from NodeSource.
3. Installs **Nginx** web server.
4. Clones or syncs the application code to `/var/www/gamebot`.
5. Configures `.env` and installs backend dependencies.
6. Builds the React frontend for production (`npm run build`).
7. Configures Nginx to serve the frontend and reverse-proxy `/api/` calls.
8. Configures the backend to run as a supervised systemd service (`gamebot.service`).
9. Starts and enables Nginx and `gamebot.service`.

---

## 8. Stage 3: Nagios Monitoring & Notification Alerts

Nagios monitors two critical checks defined in `nagios/services.cfg` with **automated alert notifications enabled**:
1. **Website HTTP Check**: Verifies that Nginx and the React frontend return HTTP 200 on port 80.
2. **Backend Health Check**: Verifies that `http://127.0.0.1:5000/health` returns status `"UP"`.

### Alert Notification Features:
- **Alert Contact**: Configured in `gamebot-admin` contact object with recipient email.
- **Triggers**: Sends email alerts when a service enters `CRITICAL` or `WARNING` state, and delivers a `RECOVERY` alert once the service is restored.
- **Renotification Interval**: Resends notification every 30 minutes if the service stays down.

### Applying Configuration to Nagios:
On your monitoring host (or local Ubuntu WSL environment):

```bash
# 1. Edit nagios/services.cfg to set your alert email (line 24):
# nano nagios/services.cfg

# 2. Copy services.cfg into Nagios configuration directory
sudo cp nagios/services.cfg /etc/nagios4/conf.d/gamebot.cfg

# 3. If monitoring the remote EC2 instance, update address in gamebot.cfg to your AWS public IP

# 4. Verify Nagios configuration syntax
sudo nagios4 -v /etc/nagios4/nagios.cfg

# 5. Restart Nagios service
sudo systemctl restart nagios4
```

### Accessing the Monitoring Dashboard:
Open your browser and navigate to:
```text
http://<SERVER_IP>/nagios4
```
Log in and click **Services** in the left sidebar to see both checks displaying green **OK** status badges.

---

## 9. Verification & Testing

### 1. Test Website in Browser
Open `http://<AWS_PUBLIC_IP>` in any web browser. You should see the **GameGuru** chatbot, choose genres, platforms, and tags, and receive game recommendations.

### 2. Test Backend Health Endpoint
```bash
curl http://<AWS_PUBLIC_IP>/health
```
Expected response:
```json
{
  "status": "UP",
  "service": "game-recommendation-backend",
  "uptime": 120,
  "timestamp": "2026-11-20T12:00:00.000Z",
  "databases": {
    "mongodb": "connected",
    "redis": "connected"
  }
}
```

### 3. Test Service Status on AWS EC2 Instance
```bash
ssh -i ~/.ssh/id_rsa ubuntu@<AWS_PUBLIC_IP>
sudo systemctl status gamebot
sudo systemctl status nginx
```

---

## 10. College Demonstration Checklist

For project viva/demonstration:
1. Show `terraform/main.tf` with the AWS EC2 resources and run `terraform validate`.
2. Demonstrate AWS CLI identity verification (`aws sts get-caller-identity`).
3. Show `ansible/inventory.ini` and execute `ansible-playbook deploy.yml`.
4. Open the live Game Recommendation Bot website on the AWS Public IP.
5. Open the Nagios dashboard and show the two green **OK** service checks.

---

## Author

**Amit Kumar**  
DevOps & Full-Stack Developer  
[GitHub Profile](https://github.com/Amitsingh9693)

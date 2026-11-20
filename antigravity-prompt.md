# PROJECT: GAME RECOMMENDATION BOT – DEVOPS AUTOMATION AND MONITORING

## 1. ROLE

Act as a Senior DevOps Engineer, Full-Stack Developer and Cloud Infrastructure Engineer.

Your task is to analyze my existing Game Recommendation Bot project and transform it into a complete DevOps automation and monitoring project using:

- Terraform – Infrastructure Provisioning
- Ansible – Server Configuration and Application Deployment
- Nagios – Application and Infrastructure Monitoring

You must work directly with my existing project files. Do not create an unrelated sample project.

## 2. EXISTING PROJECT STRUCTURE

My current project structure is:

Devopsca3/
│
├── backend/
│   ├── config/
│   ├── controllers/
│   ├── models/
│   ├── routes/
│   ├── services/
│   ├── node_modules/
│   ├── .env
│   ├── Dockerfile
│   ├── package.json
│   ├── package-lock.json
│   └── server.js
│
├── frontend/
│   ├── node_modules/
│   ├── public/
│   ├── src/
│   ├── Dockerfile
│   ├── package.json
│   ├── package-lock.json
│   ├── index.html
│   └── vite.config.js
│
├── .env
├── .env.example
├── .gitignore
├── docker-compose.yml
├── Jenkinsfile
└── README.md

First inspect every important existing source file, including package.json, server.js, backend configuration, controllers, models, routes, frontend source code and environment variables.

Understand how the application currently works before making changes.

## 3. PROJECT OBJECTIVE

Transform the existing application into:

"Game Recommendation Bot – DevOps Automation and Monitoring Using Terraform, Ansible and Nagios"

The application must continue providing its existing game recommendation functionality.

The DevOps implementation must automate:

1. Infrastructure provisioning using Terraform.
2. Ubuntu server configuration using Ansible.
3. Application deployment using Ansible.
4. Website and server monitoring using Nagios.

## 4. TECHNOLOGY STACK

Frontend:
- React.js
- Vite
- HTML
- CSS
- JavaScript

Backend:
- Node.js
- Express.js

Database and Cache:
- MongoDB
- Redis

External API:
- RAWG Video Games Database API

Infrastructure:
- Terraform

Configuration Management:
- Ansible

Web Server:
- Nginx

Operating System:
- Ubuntu 24.04

Monitoring:
- Nagios Core

Version Control:
- Git and GitHub

## 5. REQUIRED FINAL FOLDER STRUCTURE

Organize the project into the following structure:

Devopsca3/
│
├── backend/
│   ├── config/
│   ├── controllers/
│   ├── models/
│   ├── routes/
│   ├── services/
│   ├── package.json
│   ├── package-lock.json
│   ├── server.js
│   └── .env.example
│
├── frontend/
│   ├── public/
│   ├── src/
│   ├── package.json
│   ├── package-lock.json
│   ├── index.html
│   └── vite.config.js
│
├── terraform/
│   ├── provider.tf
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars.example
│
├── ansible/
│   ├── ansible.cfg
│   ├── inventory/
│   │   └── hosts.ini
│   ├── playbooks/
│   │   ├── site.yml
│   │   ├── install.yml
│   │   └── deploy.yml
│   └── roles/
│       ├── common/
│       ├── nodejs/
│       ├── nginx/
│       ├── mongodb/
│       ├── redis/
│       └── gamebot/
│
├── nagios/
│   ├── commands.cfg
│   ├── hosts.cfg
│   ├── services.cfg
│   └── README.md
│
├── scripts/
│   ├── start.sh
│   └── health-check.sh
│
├── .env.example
├── .gitignore
├── README.md
└── PROJECT_ARCHITECTURE.md

## 6. REMOVE OLD DEPLOYMENT TECHNOLOGIES

This project must no longer depend on the old Docker and Jenkins deployment setup.

Remove the following files after checking their contents and confirming that they are no longer needed:

- backend/Dockerfile
- frontend/Dockerfile
- docker-compose.yml
- Jenkinsfile

Remove Docker-specific references from the documentation.

Do not remove application dependencies or source code that the application requires.

Do not delete node_modules until the application has been safely verified. Add node_modules to .gitignore.

## 7. TERRAFORM IMPLEMENTATION

Create a complete Terraform configuration.

Requirements:

- Configure the appropriate infrastructure provider.
- Provision an Ubuntu 24.04 virtual machine or cloud server.
- Configure the necessary networking and SSH access.
- Use variables instead of hardcoding infrastructure settings.
- Generate outputs such as the server IP address.
- Keep credentials and private keys out of GitHub.
- Make the configuration reusable and understandable.

Files:

provider.tf
main.tf
variables.tf
outputs.tf
terraform.tfvars.example

The target infrastructure should be suitable for hosting the Game Recommendation Bot.

If no cloud credentials or provider are available, do not invent them. First inspect the environment and propose an appropriate deployment target. Support an existing Ubuntu VM as an alternative.

## 8. ANSIBLE IMPLEMENTATION

Create Ansible roles and playbooks to automate the entire application deployment.

### Common role
- Update Ubuntu packages.
- Install required system utilities.
- Configure basic server settings.

### Node.js role
- Install a compatible Node.js version.
- Install npm.
- Verify installation.

### Nginx role
- Install Nginx.
- Configure Nginx as a reverse proxy.
- Serve the React production build.
- Forward API requests to the Node.js backend.
- Enable and start the Nginx service.

### MongoDB role
- Install MongoDB using a supported installation method.
- Enable the service.
- Verify database availability.

### Redis role
- Install Redis.
- Enable the service.
- Verify Redis connectivity.

### Gamebot role
- Clone or update the GitHub repository.
- Install backend dependencies.
- Install frontend dependencies.
- Build the React frontend.
- Configure backend environment variables securely.
- Create a systemd service for the Node.js backend.
- Start and enable the backend service.
- Configure application directories and permissions.

### Playbooks

site.yml:
Run all required roles in the correct order.

install.yml:
Install and configure server dependencies.

deploy.yml:
Deploy or update the Game Recommendation Bot.

Ensure the playbooks are idempotent and can safely be executed more than once.

Use Ansible Vault or another secure mechanism for secrets.

## 9. NAGIOS MONITORING IMPLEMENTATION

Configure Nagios Core to monitor the deployed application.

Create monitoring checks for:

1. Website HTTP availability.
2. Nginx service.
3. Node.js backend service.
4. MongoDB service.
5. Redis service.
6. CPU utilization.
7. Memory utilization.
8. Disk utilization.

Requirements:

- Configure the monitored Ubuntu host.
- Define appropriate host and service objects.
- Use standard Nagios plugins wherever possible.
- Create custom checks only when necessary.
- Configure warning and critical thresholds.
- Display service status in the Nagios dashboard.
- Provide meaningful alert messages.

Nagios must monitor the actual deployed services, not just display dummy monitoring results.

If Nagios is installed on the same server, clearly distinguish local checks from remote host checks.

## 10. APPLICATION FUNCTIONALITY MUST BE PRESERVED

This is extremely important.

Do not redesign or unnecessarily modify the existing Game Recommendation Bot.

Preserve:

- Existing React pages and components.
- Existing UI and styling.
- Existing backend APIs.
- Existing controllers and routes.
- Existing MongoDB models.
- Existing RAWG API integration.
- Existing recommendation functionality.
- Existing authentication functionality, if implemented.

Only modify application code when required for deployment, environment configuration, health checks or production compatibility.

Do not replace real application logic with dummy data.

## 11. ENVIRONMENT VARIABLES AND SECURITY

Create appropriate .env.example files.

Requirements:

- Never expose RAWG API keys.
- Never commit MongoDB credentials.
- Never commit private SSH keys.
- Do not hardcode passwords in Terraform or Ansible.
- Use environment variables and Ansible Vault.
- Keep .env files out of GitHub.
- Verify that frontend environment variables do not expose backend secrets.

## 12. DEPLOYMENT WORKFLOW

The final deployment workflow must be:

GitHub Repository
        |
        v
Terraform
        |
        v
Ubuntu Server Provisioning
        |
        v
Ansible
        |
        v
Install Dependencies
        |
        v
Configure MongoDB and Redis
        |
        v
Deploy Backend and Frontend
        |
        v
Configure Nginx
        |
        v
Game Recommendation Bot Running
        |
        v
Nagios Monitoring

Application workflow:

User Browser
     |
     v
Nginx + React Frontend
     |
     v
Node.js + Express API
     |
     v
Redis + MongoDB
     |
     v
RAWG API
     |
     v
Game Recommendation Results

Nagios must independently monitor website availability, application services and server resources.

## 13. TESTING AND VERIFICATION

Do not consider the project complete just because the configuration files have been created.

Perform the following tests wherever the required environment is available:

Terraform:
- terraform init
- terraform validate
- terraform plan
- Verify provisioned infrastructure.

Ansible:
- ansible-inventory --list
- ansible-playbook --syntax-check playbooks/site.yml
- Execute the playbook.
- Verify that services are running.

Application:
- Verify backend health endpoint.
- Verify frontend availability.
- Verify API communication.
- Verify MongoDB connection.
- Verify Redis connection.
- Verify RAWG API integration.

Nagios:
- Validate Nagios configuration.
- Verify host monitoring.
- Verify service checks.
- Verify HTTP monitoring.
- Verify CPU, memory and disk checks.

Never report a successful test unless it has actually been executed and passed.

## 14. DOCUMENTATION

Create a detailed README.md containing:

1. Project introduction.
2. Problem statement.
3. Objectives.
4. Technology stack.
5. System architecture.
6. Complete folder structure.
7. Prerequisites.
8. Installation instructions.
9. Terraform setup and commands.
10. Ansible setup and commands.
11. Application deployment instructions.
12. Nagios installation and configuration.
13. Monitoring instructions.
14. Testing procedures.
15. Troubleshooting.
16. Screenshots to capture for project demonstration.

Also create PROJECT_ARCHITECTURE.md containing the complete DevOps architecture and application workflow.

## 15. EXECUTION RULES – VERY IMPORTANT

Follow these rules throughout implementation:

1. First inspect my existing project completely.
2. Do not start deleting files immediately.
3. Identify the existing application dependencies and architecture.
4. Create a backup or use Git before making destructive changes.
5. Explain the proposed changes before applying major modifications.
6. Work directly inside my existing project directory.
7. Create actual working files, not just code examples in the chat.
8. Use real configurations, not placeholders for working functionality.
9. Never invent cloud credentials, server IP addresses or API keys.
10. Ask me when an essential deployment decision or credential is missing.
11. Keep the code beginner-friendly and well-commented.
12. Verify each major stage before moving to the next.
13. Do not modify unrelated application functionality.
14. Do not claim that deployment or monitoring works without testing it.

## 16. FINAL EXPECTED DELIVERABLE

At completion, I should have:

- A working Game Recommendation Bot.
- Terraform infrastructure configuration.
- Ansible automation and deployment playbooks.
- Nagios monitoring configuration.
- Nginx reverse proxy configuration.
- MongoDB and Redis integration.
- Secure environment variable management.
- Complete documentation.
- A tested end-to-end deployment workflow.

The final implementation must match the project synopsis titled:

"Game Recommendation Bot – DevOps Automation and Monitoring Using Terraform, Ansible and Nagios"

## 17. START NOW

Begin by scanning my existing project directory.

First provide:
1. Existing project architecture analysis.
2. Existing dependencies and application workflow.
3. Files that need to be preserved.
4. Files that need modification.
5. Files that can be removed.
6. Missing configurations.
7. Proposed implementation plan.

Do not make destructive changes during the initial inspection.

After presenting the analysis, proceed with implementation stage by stage, verifying each stage before continuing.
# Game Recommendation Bot – System & DevOps Architecture

## 1. Executive Summary

The **Game Recommendation Bot (GameGuru)** DevOps Automation and Monitoring project represents an enterprise-grade transition from container-based local orchestration to cloud-native Infrastructure-as-Code (IaC), automated configuration management, and centralized infrastructure observability.

The platform provides intelligent game recommendations tailored to gamer preferences (genres, platforms, and thematic tags) backed by the **RAWG Video Games Database**, utilizing **Redis** for in-memory response caching and **MongoDB** for query persistence.

---

## 2. High-Level System Architecture

```mermaid
flowchart TD
    subgraph ClientLayer ["Client Layer"]
        User["End User Browser"]
    end

    subgraph EdgeLayer ["Web & Reverse Proxy Layer (Ubuntu 24.04)"]
        Nginx["Nginx Reverse Proxy :80"]
        StaticReact["Static React 19 Single Page App\n/var/www/gamebot/frontend/dist"]
    end

    subgraph AppLayer ["Application Runtime Layer"]
        NodeAPI["Node.js Express API :5000\nsystemd: gamebot.service"]
    end

    subgraph DataLayer ["Data & Caching Layer"]
        RedisDB[("Redis Server :6379\nIn-Memory Cache (TTL 3600s)")]
        MongoDB[("MongoDB Daemon :27017\nSession History Collection")]
    end

    subgraph ExternalServices ["External Services"]
        RAWGAPI["RAWG Video Games Database API\n(api.rawg.io)"]
    end

    subgraph ObservabilityLayer ["Observability Layer"]
        NagiosCore["Nagios Core 4.x Monitoring Engine"]
        Plugins["Nagios Plugins\n(HTTP, TCP, Procs, Disk, Memory, Load)"]
    end

    User -->|HTTP GET :80| Nginx
    Nginx -->|Serve SPA| StaticReact
    User -->|API Calls /api/*| Nginx
    Nginx -->|Reverse Proxy /api/ to 127.0.0.1:5000| NodeAPI
    
    NodeAPI -->|1. Check Cache| RedisDB
    NodeAPI -->|2. Miss -> Fetch Data| RAWGAPI
    NodeAPI -->|3. Save Search History| MongoDB
    NodeAPI -->|4. Store Response (1 hr)| RedisDB

    Plugins -->|Poll Port 80 & /health| Nginx
    Plugins -->|Poll Port 5000 /health| NodeAPI
    Plugins -->|TCP Ping Port 27017| MongoDB
    Plugins -->|Redis Ping Port 6379| RedisDB
    Plugins -->|Resource Metrics| NagiosCore
```

---

## 3. DevOps Continuous Provisioning & Deployment Workflow

```mermaid
sequenceDiagram
    autonumber
    actor Admin as DevOps Engineer
    participant Git as GitHub Repository
    participant TF as Terraform Engine
    participant AWS as AWS / Cloud Provider
    participant Ans as Ansible Automation
    participant Svr as Ubuntu 24.04 Target Host
    participant Mon as Nagios Core Engine

    Admin->>Git: Commit Application Code & IaC Configs
    Admin->>TF: terraform init & apply
    TF->>AWS: Provision VPC, Subnet, SG, & Ubuntu 24.04 EC2
    AWS-->>TF: Return Public IP & Host Metadata
    TF-->>Admin: Output Server Public IP Address
    
    Admin->>Ans: ansible-playbook playbooks/site.yml
    Ans->>Svr: Common Role (update apt, security, ufw)
    Ans->>Svr: Node.js Role (NodeSource LTS v20, npm)
    Ans->>Svr: Database Roles (MongoDB 7.0 & Redis-Server)
    Ans->>Svr: Nginx Role (Reverse proxy & site config)
    Ans->>Svr: Gamebot Role (Sync code, npm build, systemd service)
    Svr-->>Ans: Application Started & Health Check Verified (HTTP 200)

    Admin->>Mon: Deploy Nagios host & service definitions
    Mon->>Svr: Continuous polling of 8 critical health checks
    Mon-->>Admin: Real-time Dashboard & Alert Status
```

---

## 4. Component Deep Dive

### 4.1. Infrastructure Layer (Terraform)
- **Target OS**: Ubuntu 24.04 LTS (Noble Numbat).
- **Security Group Topology**:
  - `Port 22`: Restricted to administrator IP CIDR blocks for secure SSH management.
  - `Port 80`: Ingress for HTTP web traffic (React frontend and Nginx reverse proxy).
  - `Port 443`: Ingress for TLS/SSL traffic.
  - `Port 5000`: Internal Node.js API port (proxied via Nginx).
- **Storage**: 30GB GP3 root block storage with volume encryption enabled.
- **Modularity**: Fully parameterized via `variables.tf` and `terraform.tfvars`.

### 4.2. Configuration Management Layer (Ansible)
- **Modularity**: Structured into six specialized roles:
  1. `common`: Package index refreshes, baseline utilities, and UFW firewall configuration.
  2. `nodejs`: NodeSource repository integration and verified Node.js v20 LTS deployment.
  3. `mongodb`: Official MongoDB Community Edition repository configuration and systemd service management.
  4. `redis`: Redis server installation, service supervision, and connectivity verification.
  5. `nginx`: Site definition templating, reverse proxy rules, and SPA fallback routing.
  6. `gamebot`: Application build orchestration, systemd unit generation, and secure environment injection.
- **Idempotency**: All plays can be safely executed repeatedly without causing configuration drift or unintended service interruptions.

### 4.3. Application Runtime Layer (Node.js & React)
- **Frontend SPA**: React 19 application compiled into static HTML/CSS/JavaScript bundles via Vite and hosted by Nginx.
- **Backend Service**: Node.js Express server managed by systemd (`gamebot.service`), running under a dedicated non-root user (`www-data`) with `NoNewPrivileges=true` and `PrivateTmp=true`.
- **Health Check Endpoint**: `/health` and `/api/health` providing real-time diagnostics:
  ```json
  {
    "status": "UP",
    "service": "game-recommendation-backend",
    "uptime": 1284,
    "timestamp": "2026-11-20T12:00:00.000Z",
    "databases": {
      "mongodb": "connected",
      "redis": "connected"
    }
  }
  ```

### 4.4. Monitoring Layer (Nagios Core)
The monitoring tier provides proactive fault detection across all architectural boundaries:

```text
+--------------------------------------------------------------------------+
|                      NAGIOS CORE 4 MONITORING CHECKS                     |
+---+----------------------------+------------------------+----------------+
| # | Service Check Description  | Target Endpoint / Port | Metric Checked |
+---+----------------------------+------------------------+----------------+
| 1 | Website Availability       | HTTP :80 /             | HTTP 200 OK    |
| 2 | Nginx Reverse Proxy        | TCP Port 80            | Latency / Conn |
| 3 | Node.js Backend API Health | HTTP :5000 /health     | String "UP"    |
| 4 | MongoDB Database Service   | TCP Port 27017         | Socket Open    |
| 5 | Redis Cache Service        | TCP Port 6379          | Socket / Ping  |
| 6 | Server CPU Utilization     | System Load Average    | Load < 4.0/8.0 |
| 7 | Server Memory Utilization  | System RAM Buffer      | RAM < 80%/90%  |
| 8 | Root Storage Utilization   | Mount Point /          | Disk > 10% free|
+---+----------------------------+------------------------+----------------+
```

---

## 5. Security Architecture

1. **Privilege Separation**: The backend runs as unprivileged user `www-data` through systemd security sandboxing.
2. **Credential Segregation**:
   - RAWG API keys and database strings are managed through restricted environment files (`chmod 0600`).
   - Terraform and Ansible configurations use template variables (`.tfvars`, Jinja2 templates) and exclude actual secret files from version control via `.gitignore`.
3. **Network Isolation**: Direct client access to MongoDB (`27017`) and Redis (`6379`) is blocked from public internet interfaces by binding to localhost (`127.0.0.1`).

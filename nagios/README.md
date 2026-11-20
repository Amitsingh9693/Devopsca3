# Nagios Core Monitoring Guide for Game Recommendation Bot

This directory contains the production monitoring definitions for the **Game Recommendation Bot** running on Ubuntu 24.04.

---

## 1. Monitored Services & Thresholds

| # | Monitored Target | Command | Warning Threshold | Critical Threshold | Check Purpose |
|---|------------------|---------|-------------------|--------------------|---------------|
| 1 | **Website HTTP Availability** | `check_website_http!80!/` | Response > 3s | Response > 7s / HTTP Error | Ensures Nginx and React frontend load successfully on Port 80. |
| 2 | **Nginx Web Server Service** | `check_nginx_http` | Response > 2s | Response > 5s / Connection refused | Confirms Nginx daemon is active and listening for web requests. |
| 3 | **Node.js Express Backend** | `check_gamebot_api_health` | Response > 2s | Response > 5s / Not "UP" | Hits `/health` endpoint to verify process health, MongoDB state, and Redis state. |
| 4 | **MongoDB Database** | `check_mongodb_port` | Response > 2s | Response > 5s / Port Closed | Monitors MongoDB daemon responsiveness on TCP port 27017. |
| 5 | **Redis Cache** | `check_redis_port` | Response > 2s | Response > 5s / Port Closed | Verifies Redis in-memory cache is accepting connections on TCP port 6379. |
| 6 | **CPU Utilization** | `check_server_load` | 4.0, 3.5, 3.0 (load average) | 8.0, 7.0, 6.0 | Alerts before CPU saturation impacts recommendation processing speed. |
| 7 | **Memory Utilization** | `check_server_memory` | > 80% RAM used | > 90% RAM used | Ensures Redis and Node.js do not exceed available physical RAM. |
| 8 | **Disk Utilization** | `check_root_disk` | < 20% free space | < 10% free space | Prevents database write failures caused by full storage. |

---

## 2. Quick Installation on Ubuntu 24.04

To install Nagios Core and standard monitoring plugins on the server:

```bash
sudo apt update
sudo apt install -y nagios4 nagios-plugins-contrib monitoring-plugins-basic monitoring-plugins-common
```

Set the administrative password for the Nagios web console:
```bash
sudo htpasswd -c /etc/nagios4/htpasswd.users nagiosadmin
```

---

## 3. Applying These Configuration Files

1. Copy or link these configuration files into Nagios's config directory:
```bash
# Create dedicated conf.d directory for the gamebot if not existing
sudo mkdir -p /etc/nagios4/conf.d/gamebot

# Copy configuration files
sudo cp nagios/commands.cfg /etc/nagios4/conf.d/gamebot/
sudo cp nagios/hosts.cfg /etc/nagios4/conf.d/gamebot/
sudo cp nagios/services.cfg /etc/nagios4/conf.d/gamebot/
```

2. If monitoring a remote server, update `address` in `/etc/nagios4/conf.d/gamebot/hosts.cfg` from `127.0.0.1` to the server's public IP address.

3. Verify Nagios configuration syntax:
```bash
sudo nagios4 -v /etc/nagios4/nagios.cfg
```

4. If validation reports **0 Errors and 0 Warnings**, restart Nagios:
```bash
sudo systemctl restart nagios4
sudo systemctl enable nagios4
```

---

## 4. Accessing the Nagios Dashboard

Open your web browser and navigate to:
```text
http://<SERVER_IP>/nagios4
```
- **Username**: `nagiosadmin`
- **Password**: *(The password configured via `htpasswd`)*

Click **Services** in the left sidebar to view real-time status indicators for all 8 monitored components.

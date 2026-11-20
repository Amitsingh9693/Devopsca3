#!/usr/bin/env bash
# =============================================================================
# Script: start.sh
# Purpose: Start or restart Game Recommendation Bot services on Ubuntu 24.04
# =============================================================================

set -e

echo "=========================================================="
echo " Starting Game Recommendation Bot Services..."
echo "=========================================================="

# 1. MongoDB Service
if command -v mongod >/dev/null 2>&1 || systemctl list-unit-files | grep -q mongod; then
    echo "[*] Ensuring MongoDB service is running..."
    sudo systemctl restart mongod || true
    echo "    MongoDB status: $(systemctl is-active mongod 2>/dev/null || echo 'unknown')"
fi

# 2. Redis Service
if command -v redis-server >/dev/null 2>&1 || systemctl list-unit-files | grep -q redis; then
    echo "[*] Ensuring Redis service is running..."
    sudo systemctl restart redis-server || sudo systemctl restart redis || true
    echo "    Redis status: $(systemctl is-active redis-server 2>/dev/null || systemctl is-active redis 2>/dev/null || echo 'unknown')"
fi

# 3. Gamebot Backend Service (systemd)
if systemctl list-unit-files | grep -q gamebot.service; then
    echo "[*] Restarting gamebot backend systemd service..."
    sudo systemctl restart gamebot
    echo "    Gamebot Backend status: $(systemctl is-active gamebot)"
else
    echo "[!] gamebot.service not registered with systemd. Starting backend directly in background..."
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    cd "$SCRIPT_DIR/../backend"
    nohup node server.js > /tmp/gamebot-backend.log 2>&1 &
    echo "    Backend started in background. Logs: /tmp/gamebot-backend.log"
fi

# 4. Nginx Web Server
if command -v nginx >/dev/null 2>&1; then
    echo "[*] Ensuring Nginx is running..."
    sudo systemctl restart nginx || true
    echo "    Nginx status: $(systemctl is-active nginx 2>/dev/null || echo 'unknown')"
fi

echo "=========================================================="
echo " All services processed. Running health-check..."
echo "=========================================================="
"$(dirname "${BASH_SOURCE[0]}")/health-check.sh"

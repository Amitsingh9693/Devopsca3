#!/usr/bin/env bash
# =============================================================================
# Script: health-check.sh
# Purpose: Comprehensive health check for Game Recommendation Bot stack
# =============================================================================

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}==========================================================${NC}"
echo -e "${BLUE} Game Recommendation Bot - System & Service Health Check ${NC}"
echo -e "${BLUE}==========================================================${NC}"

FAILURES=0

# 1. Nginx Reverse Proxy Check
echo -n "[1/7] Checking Nginx Web Server (Port 80)... "
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://127.0.0.1/ || echo "000")
if [ "$HTTP_CODE" -eq 200 ] || [ "$HTTP_CODE" -eq 304 ]; then
    echo -e "${GREEN}OK (HTTP $HTTP_CODE)${NC}"
else
    echo -e "${RED}FAILED (HTTP $HTTP_CODE)${NC}"
    FAILURES=$((FAILURES + 1))
fi

# 2. Node.js Backend API Service Check
echo -n "[2/7] Checking Node.js Backend Health Endpoint (Port 5000)... "
HEALTH_RESP=$(curl -s http://127.0.0.1:5000/health || echo "")
if echo "$HEALTH_RESP" | grep -q "UP"; then
    echo -e "${GREEN}OK (Backend is UP)${NC}"
    echo "      Response: $HEALTH_RESP"
else
    echo -e "${RED}FAILED (Unable to reach /health)${NC}"
    FAILURES=$((FAILURES + 1))
fi

# 3. MongoDB Database Service Check
echo -n "[3/7] Checking MongoDB Service (Port 27017)... "
if (echo > /dev/tcp/127.0.0.1/27017) >/dev/null 2>&1; then
    echo -e "${GREEN}OK (Port 27017 accepting connections)${NC}"
else
    echo -e "${RED}FAILED (Port 27017 not reachable)${NC}"
    FAILURES=$((FAILURES + 1))
fi

# 4. Redis In-Memory Cache Check
echo -n "[4/7] Checking Redis Cache Service (Port 6379)... "
if command -v redis-cli >/dev/null 2>&1; then
    PONG=$(redis-cli ping 2>/dev/null || echo "")
    if [ "$PONG" = "PONG" ]; then
        echo -e "${GREEN}OK (PONG received)${NC}"
    else
        echo -e "${RED}FAILED (Redis did not return PONG)${NC}"
        FAILURES=$((FAILURES + 1))
    fi
elif (echo > /dev/tcp/127.0.0.1/6379) >/dev/null 2>&1; then
    echo -e "${GREEN}OK (Port 6379 open)${NC}"
else
    echo -e "${RED}FAILED (Redis port 6379 not reachable)${NC}"
    FAILURES=$((FAILURES + 1))
fi

# 5. External RAWG API Connectivity Check
echo -n "[5/7] Checking RAWG Video Games Database API Reachability... "
RAWG_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "https://api.rawg.io/api/genres?key=ae1cc50a0ccd4a0da6d2c7da5f14f98f" || echo "000")
if [ "$RAWG_STATUS" -eq 200 ]; then
    echo -e "${GREEN}OK (RAWG API responded with HTTP 200)${NC}"
else
    echo -e "${YELLOW}WARNING (RAWG API HTTP $RAWG_STATUS - check network/key)${NC}"
fi

# 6. CPU Load & Memory Health
echo -n "[6/7] Checking System Resources... "
CPU_LOAD=$(uptime | awk -F'load average:' '{ print $2 }' | cut -d, -f1 | tr -d ' ')
MEM_AVAILABLE=$(free -m | awk '/^Mem:/ {print $7}')
echo -e "${GREEN}OK (1m Load: $CPU_LOAD, Avail RAM: ${MEM_AVAILABLE}MB)${NC}"

# 7. Root Disk Space Check
echo -n "[7/7] Checking Root Disk Utilization... "
DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}')
echo -e "${GREEN}OK (Root Disk Used: $DISK_USAGE)${NC}"

echo -e "${BLUE}==========================================================${NC}"
if [ $FAILURES -eq 0 ]; then
    echo -e "${GREEN}All Core Services Are Healthy!${NC}"
    exit 0
else
    echo -e "${RED}$FAILURES check(s) reported issues. Check systemd logs: sudo journalctl -u gamebot -n 50${NC}"
    exit 1
fi

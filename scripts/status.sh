#!/bin/bash

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_section() {
  echo ""
  echo -e "${GREEN}=== $1 ===${NC}"
}

NS="local-dev"

log_section "Pod Status"
kubectl get pods -n $NS -o wide

log_section "Service Status"
kubectl get svc -n $NS

log_section "Port-Forward Status"
if pgrep -f "kubectl port-forward" > /dev/null; then
  echo -e "${GREEN}✓ Port-forwards are active${NC}"
  pgrep -f "kubectl port-forward" | wc -l | xargs echo "  Active forwards:"
else
  echo -e "${RED}✗ No port-forwards running${NC}"
fi

log_section "Service Health Check"
echo "Testing connectivity to services..."
echo ""

# MongoDB
if nc -z localhost 27017 2>/dev/null; then
  echo -e "${GREEN}✓ MongoDB${NC}       http://localhost:27017"
else
  echo -e "${RED}✗ MongoDB${NC}       (port-forward not ready)"
fi

# PostgreSQL
if nc -z localhost 5432 2>/dev/null; then
  echo -e "${GREEN}✓ PostgreSQL${NC}    postgresql://devuser:devpass@localhost:5432/devdb"
else
  echo -e "${RED}✗ PostgreSQL${NC}    (port-forward not ready)"
fi

# Redis
if nc -z localhost 6379 2>/dev/null; then
  echo -e "${GREEN}✓ Redis${NC}        redis://localhost:6379"
else
  echo -e "${RED}✗ Redis${NC}        (port-forward not ready)"
fi

# MinIO
if nc -z localhost 9100 2>/dev/null; then
  echo -e "${GREEN}✓ MinIO API${NC}    http://localhost:9100"
else
  echo -e "${RED}✗ MinIO API${NC}    (port-forward not ready)"
fi

if nc -z localhost 9090 2>/dev/null; then
  echo -e "${GREEN}✓ MinIO Console${NC} http://localhost:9090 (user: root, pass: secretkey)"
else
  echo -e "${RED}✗ MinIO Console${NC} (port-forward not ready)"
fi

# Mailpit
if nc -z localhost 8025 2>/dev/null; then
  echo -e "${GREEN}✓ Mailpit UI${NC}    http://localhost:8025"
else
  echo -e "${RED}✗ Mailpit UI${NC}    (port-forward not ready)"
fi

if nc -z localhost 1025 2>/dev/null; then
  echo -e "${GREEN}✓ Mailpit SMTP${NC}  localhost:1025"
else
  echo -e "${RED}✗ Mailpit SMTP${NC}  (port-forward not ready)"
fi

# SigNoz
if nc -z localhost 3301 2>/dev/null; then
  echo -e "${GREEN}✓ SigNoz${NC}       http://localhost:3301"
else
  echo -e "${RED}✗ SigNoz${NC}       (port-forward not ready)"
fi

# SigNoz OTEL
if nc -z localhost 4317 2>/dev/null; then
  echo -e "${GREEN}✓ SigNoz OTEL (gRPC)${NC}  localhost:4317"
else
  echo -e "${RED}✗ SigNoz OTEL (gRPC)${NC}  (port-forward not ready)"
fi

if nc -z localhost 4318 2>/dev/null; then
  echo -e "${GREEN}✓ SigNoz OTEL (HTTP)${NC}  localhost:4318"
else
  echo -e "${RED}✗ SigNoz OTEL (HTTP)${NC}  (port-forward not ready)"
fi

echo ""

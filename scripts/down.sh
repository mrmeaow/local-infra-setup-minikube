#!/bin/bash
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

log_info() {
  echo -e "${GREEN}[INFO]${NC} $1"
}

log_info "Stopping port-forwards..."
pkill -f "kubectl port-forward" || true
sleep 1

log_info "Uninstalling all releases from local-dev namespace..."
helm uninstall mongo postgres redis minio mailpit signoz -n local-dev --wait || true

log_info "All services stopped and uninstalled. 👋"

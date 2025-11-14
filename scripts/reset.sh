#!/bin/bash
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_warn() {
  echo -e "${YELLOW}[WARN]${NC} $1"
}

log_info() {
  echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn "This will delete all services and their data!"
read -p "Are you sure? (type 'yes' to confirm): " -r
echo
if [[ ! $REPLY =~ ^yes$ ]]; then
  log_info "Reset cancelled."
  exit 0
fi

log_info "Tearing down services..."
./scripts/down.sh

log_info "Deleting local-dev namespace..."
kubectl delete namespace local-dev --ignore-not-found=true

log_info "Waiting for namespace to be deleted..."
kubectl wait --for=delete namespace/local-dev --timeout=30s 2>/dev/null || true

log_info "Reset complete! Run './scripts/up.sh' to start fresh."

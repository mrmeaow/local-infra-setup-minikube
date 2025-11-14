#!/bin/bash
set -e
NS="local-dev"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() {
  echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
  echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
  echo -e "${RED}[ERROR]${NC} $1"
}

# Create namespace
log_info "Creating namespace $NS..."
kubectl create namespace $NS --dry-run=client -o yaml | kubectl apply -f - >/dev/null

# Add Helm repositories
log_info "Adding Helm repositories..."
helm repo add bitnami https://charts.bitnami.com/bitnami >/dev/null 2>&1 || true
helm repo add signoz https://charts.signoz.io >/dev/null 2>&1 || true
helm repo add jouve https://jouve.github.io/charts >/dev/null 2>&1 || true
helm repo add minio https://charts.min.io >/dev/null 2>&1 || true
helm repo update >/dev/null 2>&1

# Install services with dependency order and waiting
log_info "Installing core stack..."

log_info "1/6 Installing MongoDB..."
helm upgrade --install mongo bitnami/mongodb -n $NS -f ./values/mongodb.yaml --wait --timeout=5m >/dev/null

log_info "2/6 Installing PostgreSQL..."
helm upgrade --install postgres bitnami/postgresql -n $NS -f ./values/postgres.yaml --wait --timeout=5m >/dev/null

log_info "3/6 Installing Redis..."
helm upgrade --install redis bitnami/redis -n $NS -f ./values/redis.yaml --wait --timeout=5m >/dev/null

log_info "4/6 Installing MinIO..."
helm upgrade --install minio minio/minio -n $NS -f ./values/minio.yaml >/dev/null 2>&1

log_info "Waiting for MinIO to be ready..."
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=minio -n $NS --timeout=5m 2>/dev/null || true

log_info "5/6 Installing Mailpit..."
helm upgrade --install mailpit jouve/mailpit -n $NS --wait --timeout=5m >/dev/null

log_info "6/6 Installing SigNoz (this may take a few minutes)..."
helm upgrade --install signoz signoz/signoz -n $NS -f ./values/signoz.yaml --wait --timeout=10m >/dev/null 2>&1 || \
  (helm delete signoz -n $NS 2>/dev/null; helm install signoz signoz/signoz -n $NS -f ./values/signoz.yaml --wait --timeout=10m >/dev/null 2>&1)

log_info "Setting up port-forwards..."
./scripts/port-forward.sh

log_info "Waiting for port-forwards to establish..."
sleep 2

log_info "All services deployed successfully! 🎉"
echo ""
echo -e "${GREEN}Connection Details:${NC}"
echo "  MongoDB:      mongodb://localhost:27017"
echo "  PostgreSQL:   postgresql://devuser:devpass@localhost:5432/devdb"
echo "  Redis:        redis://localhost:6379"
echo "  MinIO API:    http://localhost:9100 (user: root, pass: secretkey)"
echo "  MinIO Console: http://localhost:9090"
echo "  Mailpit UI:   http://localhost:8025"
echo "  Mailpit SMTP: localhost:1025"
echo "  SigNoz:       http://localhost:3301"
echo ""
echo "View logs:     ./scripts/logs.sh <service-name>"
echo "Check status:  ./scripts/status.sh"
echo "Tear down:     ./scripts/down.sh"

#!/bin/bash

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
  echo -e "${GREEN}[INFO]${NC} $1"
}

log_forward() {
  echo -e "${YELLOW}→${NC} $1"
}

NS="local-dev"

log_info "Killing previous port-forward processes..."
pkill -f "kubectl port-forward" || true
sleep 1

log_info "Setting up port-forwards..."
echo ""

log_forward "MongoDB:       localhost:27017 ← pod/mongo-mongodb-0:27017"
kubectl port-forward pod/mongo-mongodb-0 27017:27017 -n $NS >/dev/null 2>&1 &

log_forward "PostgreSQL:    localhost:5432 ← svc/postgres-postgresql:5432"
kubectl port-forward svc/postgres-postgresql 5432:5432 -n $NS >/dev/null 2>&1 &

log_forward "Redis:         localhost:6379 ← svc/redis-master:6379"
kubectl port-forward svc/redis-master 6379:6379 -n $NS >/dev/null 2>&1 &

log_forward "MinIO API:     localhost:9100 ← svc/minio:9000"
kubectl port-forward svc/minio 9100:9000 -n $NS >/dev/null 2>&1 &

log_forward "MinIO Console: localhost:9090 ← svc/minio-console:9090"
kubectl port-forward svc/minio-console 9090:9090 -n $NS >/dev/null 2>&1 &

log_forward "Mailpit UI:    localhost:8025 ← svc/mailpit-http:80"
kubectl port-forward svc/mailpit-http 8025:80 -n $NS >/dev/null 2>&1 &

log_forward "Mailpit SMTP:  localhost:1025 ← svc/mailpit-smtp:25"
kubectl port-forward svc/mailpit-smtp 1025:25 -n $NS >/dev/null 2>&1 &

log_forward "SigNoz UI:     localhost:3301 ← svc/signoz:8080"
kubectl port-forward svc/signoz 3301:8080 -n $NS >/dev/null 2>&1 &

log_forward "SigNoz OTEL (gRPC):  localhost:4317 ← svc/signoz-otel-collector:4317"
kubectl port-forward svc/signoz-otel-collector 4317:4317 -n $NS >/dev/null 2>&1 &

log_forward "SigNoz OTEL (HTTP):  localhost:4318 ← svc/signoz-otel-collector:4318"
kubectl port-forward svc/signoz-otel-collector 4318:4318 -n $NS >/dev/null 2>&1 &

echo ""
log_info "Port-forwards established! Services available on localhost."

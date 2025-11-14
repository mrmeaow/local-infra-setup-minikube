#!/bin/bash

if [ -z "$1" ]; then
  echo "Usage: ./scripts/logs.sh <service-name>"
  echo ""
  echo "Available services:"
  echo "  - mongo (MongoDB)"
  echo "  - postgres (PostgreSQL)"
  echo "  - redis (Redis)"
  echo "  - minio (MinIO)"
  echo "  - mailpit (Mailpit)"
  echo "  - signoz (SigNoz)"
  exit 1
fi

NS="local-dev"
SERVICE=$1

echo "Fetching logs for $SERVICE..."
echo ""

kubectl logs -n $NS -l app.kubernetes.io/name=$SERVICE -f --all-containers=true 2>/dev/null || \
kubectl logs -n $NS -l app=$SERVICE -f --all-containers=true 2>/dev/null || \
kubectl logs -n $NS -l app.kubernetes.io/instance=$SERVICE -f --all-containers=true 2>/dev/null || \
echo "Service '$SERVICE' not found. Try one of: mongo, postgres, redis, minio, mailpit, signoz"

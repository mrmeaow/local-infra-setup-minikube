# Local Infrastructure Setup

A complete, development-friendly local infrastructure stack with Kubernetes using Helm charts. Deploy and access all services seamlessly.

## 🎯 What's Included

| Service | Purpose | Port | Credentials |
|---------|---------|------|-------------|
| **MongoDB** | NoSQL Database (Replica Set) | 27017 | No auth |
| **PostgreSQL** | SQL Database | 5432 | `devuser:devpass` |
| **Redis** | In-Memory Cache | 6379 | No auth |
| **MinIO** | S3-Compatible Object Storage | 9100/9090 | `root:secretkey` |
| **Mailpit** | Email Testing | 8025/1025 | N/A |
| **SigNoz** | Observability Platform | 3301 | N/A |

## 🚀 Quick Start

### Prerequisites
- Kubernetes cluster (minikube/k3d)
- kubectl configured
- Helm 3.x installed

### Deploy Everything
```bash
make up
```

This will:
1. Create `local-dev` namespace
2. Deploy all services with wait conditions
3. Establish port-forwards
4. Display connection details

### Check Status
```bash
make status
```

Shows:
- Pod status with readiness info
- Service availability
- Port-forward status
- Health checks for all services

## 📱 Connection Details

All services are accessible via `localhost`:

### Databases
```bash
# MongoDB (no auth)
mongodb://localhost:27017

# PostgreSQL
psql -h localhost -U devuser -d devdb
# Password: devpass

# Redis
redis-cli -h localhost
```

### Object Storage
```bash
# MinIO API (S3-compatible)
http://localhost:9100
AWS_ACCESS_KEY_ID=root
AWS_SECRET_ACCESS_KEY=secretkey

# MinIO Console (Web UI)
http://localhost:9090
User: root
Pass: secretkey
```

### Email Testing
```bash
# Mailpit Web UI
http://localhost:8025

# SMTP for testing
Host: localhost
Port: 1025
```

### Observability
```bash
# SigNoz (APM & Observability)
http://localhost:3301
```

## 🎮 Common Commands

### View Service Logs
```bash
make logs S=mongo          # MongoDB
make logs S=postgres       # PostgreSQL
make logs S=redis          # Redis
make logs S=minio          # MinIO
make logs S=mailpit        # Mailpit
make logs S=signoz         # SigNoz
```

### Manage Services
```bash
make down                  # Stop all services
make reset                 # Complete reset (deletes all data!)
make ports                 # Re-establish port-forwards
make help                  # Show this help
```

## 📊 Resource Allocation

Each service has request/limit defaults configured for minikube:
- **MongoDB**: 256Mi request, 512Mi limit
- **PostgreSQL**: 256Mi request, 512Mi limit  
- **Redis**: 64Mi request, 256Mi limit
- **MinIO**: 256Mi request, 512Mi limit
- **SigNoz**: 512Mi+ (combined components)

Adjust in `values/*.yaml` if needed for your cluster.

## 🔧 Troubleshooting

### Services Not Accessible
```bash
# Verify port-forwards
make ports

# Check pod status
make status

# View specific service logs
make logs S=<service-name>
```

### Port Already in Use
```bash
# Find and kill process using port
lsof -i :8025
kill -9 <PID>

# Re-establish port-forwards
make ports
```

### Pod Stuck in Init
Some services (especially SigNoz) have initialization phases. Wait a few minutes and check:
```bash
kubectl describe pod <pod-name> -n local-dev
kubectl logs <pod-name> -n local-dev
```

### MinIO ImagePullBackOff
Ensure your Docker/container runtime has internet access or pre-pull the image:
```bash
docker pull minio/minio:latest
```

## 📝 Configuration

Customize service configuration by editing files in `values/`:
- `values/mongodb.yaml` - MongoDB settings
- `values/postgres.yaml` - PostgreSQL settings
- `values/redis.yaml` - Redis settings
- `values/minio.yaml` - MinIO settings
- `values/signoz.yaml` - SigNoz settings

After changes, re-deploy:
```bash
make up
```

## 🧹 Clean Up

### Stop Services (Keep Data)
```bash
make down
```

### Full Reset (Delete Everything)
```bash
make reset
```

This deletes the entire `local-dev` namespace and all persistent data.

## 🔍 Advanced Usage

### Access Kubernetes Resources Directly
```bash
# List all resources
kubectl get all -n local-dev

# Describe a pod
kubectl describe pod <pod-name> -n local-dev

# Execute command in pod
kubectl exec -it <pod-name> -n local-dev -- /bin/bash

# Port-forward specific service
kubectl port-forward svc/mongo-mongodb 27017:27017 -n local-dev
```

### View All Logs
```bash
# Stream all pod logs
kubectl logs -n local-dev -f --all-containers=true -l app.kubernetes.io/instance
```

### Modify Helm Releases
```bash
# List releases
helm list -n local-dev

# Upgrade a specific release
helm upgrade mongo bitnami/mongodb -n local-dev -f values/mongodb.yaml
```

## 📚 References

- [Bitnami MongoDB Helm Chart](https://github.com/bitnami/charts/tree/main/bitnami/mongodb)
- [Bitnami PostgreSQL Helm Chart](https://github.com/bitnami/charts/tree/main/bitnami/postgresql)
- [Bitnami Redis Helm Chart](https://github.com/bitnami/charts/tree/main/bitnami/redis)
- [Bitnami MinIO Helm Chart](https://github.com/bitnami/charts/tree/main/bitnami/minio)
- [SigNoz Helm Chart](https://github.com/SigNoz/charts)
- [Mailpit](https://mailpit.axllent.org/)

## 💡 Tips

1. **First deployment takes time**: SigNoz especially can take 5-10 minutes to initialize
2. **Monitor health**: Use `make status` frequently to check service readiness
3. **Resource constraints**: Adjust limits in `values/` if you hit resource issues
4. **Persistent data**: Data is preserved until you run `make reset`
5. **Development friendly**: All credentials are simple (devuser/devpass) for local dev

## 📋 Checklist for First-Time Setup

- [ ] Clone/download this repository
- [ ] Ensure minikube/k3d is running: `kubectl cluster-info`
- [ ] Run `make up` and wait for completion
- [ ] Run `make status` to verify all services
- [ ] Test a connection: `nc -zv localhost 27017`
- [ ] Visit http://localhost:8025 (Mailpit) in browser
- [ ] Check logs if anything fails: `make logs S=<service>`

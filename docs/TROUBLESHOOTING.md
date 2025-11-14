# 🔧 Troubleshooting Guide

## General Diagnostics

### Check Overall Status
```bash
make status
```

This shows:
- Pod readiness states
- Service availability  
- Port-forward status
- Connectivity health checks

### View Service Logs
```bash
# MongoDB
make logs S=mongo

# PostgreSQL
make logs S=postgres

# Redis
make logs S=redis

# MinIO
make logs S=minio

# Mailpit
make logs S=mailpit

# SigNoz
make logs S=signoz
```

---

## Common Issues & Solutions

### 🔴 Service Won't Start

**Symptoms:**
- Pod stuck in `Pending`, `ImagePullBackOff`, or `CrashLoopBackOff`

**Diagnosis:**
```bash
kubectl describe pod <pod-name> -n local-dev
kubectl logs <pod-name> -n local-dev
```

**Solutions:**

**ImagePullBackOff (Can't download image)**
```bash
# Check internet connectivity
ping docker.io

# Pre-pull the image locally
docker pull minio/minio:latest
docker pull bitnami/mongodb:latest

# Re-deploy
make up
```

**CrashLoopBackOff (Pod keeps restarting)**
```bash
# Check pod logs for errors
make logs S=<service>

# Check resource availability
kubectl top nodes
kubectl top pods -n local-dev

# Increase resource limits in values/<service>.yaml
```

**Pending (Waiting for resources)**
```bash
# Check node capacity
kubectl describe nodes

# Check PVC status
kubectl get pvc -n local-dev
kubectl describe pvc <pvc-name> -n local-dev
```

---

### 🔴 Can't Connect to Service

**Symptoms:**
- `Connection refused` when accessing `localhost:<port>`
- Service shows `Running` but not accessible

**Diagnosis:**
```bash
# Check port-forwards
pgrep -f "kubectl port-forward"

# Test port availability
nc -zv localhost 27017

# Check service endpoints
kubectl get endpoints -n local-dev
```

**Solutions:**

**Port-forwards not running**
```bash
# Re-establish port-forwards
make ports

# Or manually for a specific service
kubectl port-forward svc/mongo-mongodb 27017:27017 -n local-dev
```

**Service has no endpoints**
```bash
# Check if pods are running
kubectl get pods -n local-dev

# Check if service selector matches pods
kubectl get svc <service-name> -n local-dev -o yaml | grep selector

# Check pod labels
kubectl get pods -n local-dev --show-labels
```

**Port already in use**
```bash
# Find what's using the port
lsof -i :8025

# Kill the process
kill -9 <PID>

# Re-establish port-forwards
make ports
```

---

### 🔴 Port Forward Keeps Dying

**Symptoms:**
- Port-forwards disconnect after a while
- Services become unreachable

**Solutions:**

**Restart port-forwards**
```bash
make ports
```

**Manual verification and restart**
```bash
# Kill all port-forwards
pkill -f "kubectl port-forward"

# Wait a moment
sleep 2

# Re-establish
./scripts/port-forward.sh

# Verify
make status
```

**Check for cluster networking issues**
```bash
# Ping a pod from your host
kubectl get pods -n local-dev -o wide
ping <pod-ip>

# Check if cluster DNS works
kubectl run debug --image=busybox -it --rm -- sh
# Inside pod: nslookup mongo-mongodb
```

---

### 🔴 MongoDB Won't Connect

**Symptoms:**
- Connection timeout
- `EAI_AGAIN` DNS errors
- Can see pod running but can't connect

**Solutions:**

**Check pod is ready**
```bash
kubectl get pods -n local-dev -l app.kubernetes.io/name=mongodb
```

**Verify service exists**
```bash
kubectl get svc mongo-mongodb -n local-dev
```

**Test connectivity from pod**
```bash
kubectl run -it --rm debug --image=busybox --restart=Never -n local-dev -- \
  nc -zv mongo-mongodb 27017
```

**Check port-forward**
```bash
make ports
sleep 2
nc -zv localhost 27017
```

---

### 🔴 PostgreSQL Won't Connect

**Symptoms:**
- `FATAL: no pg_hba.conf entry`
- `authentication failed for user`
- Connection times out

**Solutions:**

**Verify credentials**
```bash
# Check values/postgres.yaml for:
# - auth.username (should be: devuser)
# - auth.password (should be: devpass)
# - auth.database (should be: devdb)
```

**Test from pod**
```bash
kubectl exec -it postgres-postgresql-0 -n local-dev -- \
  psql -U devuser -d devdb
```

**Check port-forward**
```bash
make ports
psql -h localhost -U devuser -d devdb
# Password: devpass
```

---

### 🔴 MinIO Won't Start (ImagePullBackOff)

**Symptoms:**
- Pod stuck in `ImagePullBackOff`
- Error: `Failed to pull image`

**Root Cause:**
Docker image `bitnami/minio` may not be available or network issue

**Solutions:**

**Verify image is configured**
```bash
cat values/minio.yaml | grep -A3 "image:"
# Should show:
# image:
#   registry: docker.io
#   repository: minio/minio
#   tag: latest
```

**Pre-pull the image**
```bash
docker pull minio/minio:latest
docker tag minio/minio:latest docker.io/minio/minio:latest
```

**Check network connectivity**
```bash
# From your machine
ping docker.io
curl -I https://registry-1.docker.io

# From a pod
kubectl run -it --rm debug --image=busybox --restart=Never -- \
  wget -O- https://registry-1.docker.io
```

**Re-deploy MinIO**
```bash
helm uninstall minio -n local-dev
make up
```

---

### 🔴 SigNoz Too Slow / Won't Initialize

**Symptoms:**
- Pods stuck in `Init:0/1` or `PodInitializing`
- Very slow to become ready
- ClickHouse not starting

**Solutions:**

**Wait (SigNoz takes time)**
```bash
# Initial startup can take 5-10 minutes
# Check progress
make status

# Watch pods initializing
kubectl get pods -n local-dev -w

# View initialization logs
kubectl logs signoz-schema-migrator-async-init-* -n local-dev
```

**Check ClickHouse**
```bash
kubectl get pods -n local-dev | grep clickhouse
kubectl logs chi-signoz-clickhouse-cluster-0-0-0 -n local-dev
```

**Verify resources**
```bash
# SigNoz needs decent resources
# Check if nodes have enough memory
kubectl top nodes
kubectl top pods -n local-dev

# If low on resources, increase:
# Edit values/signoz.yaml and increase resource limits
```

**Reset if stuck**
```bash
# Delete and re-deploy SigNoz
helm uninstall signoz -n local-dev
kubectl delete pvc -l app.kubernetes.io/instance=signoz -n local-dev
make up
```

---

### 🔴 Resource Constraints / Pod Eviction

**Symptoms:**
- Pods getting `Evicted`
- Error: `Insufficient memory`
- `OOMKilled` status

**Diagnosis:**
```bash
kubectl describe node <node-name>
kubectl get events -n local-dev --sort-by='.lastTimestamp'
```

**Solutions:**

**Reduce resource requests**
Edit `values/*.yaml` and lower request/limit values:

```yaml
resources:
  requests:
    memory: "128Mi"  # Lower than default
    cpu: "50m"
  limits:
    memory: "256Mi"
    cpu: "200m"
```

**Use storage efficiently**
```bash
# Check PVC usage
kubectl exec -it postgres-postgresql-0 -n local-dev -- df -h

# Reduce persistence sizes in values/*.yaml
persistence:
  size: 1Gi  # Smaller instead of 5Gi
```

**Delete unused PVCs**
```bash
kubectl get pvc -n local-dev
kubectl delete pvc <unused-pvc> -n local-dev
```

---

### 🔴 Namespace Stuck in Terminating

**Symptoms:**
- Can't delete namespace
- Namespace shows `Terminating` for hours

**Solutions:**

**Force delete problematic resource**
```bash
kubectl get all -n local-dev
kubectl delete pvc --all -n local-dev --grace-period=0 --force

# If still stuck, find and remove finalizers
kubectl get pvc -n local-dev -o json | \
  jq '.items[].metadata.finalizers = null' | \
  kubectl replace -f -
```

**Nuclear option (last resort)**
```bash
# This is dangerous, only if namespace is truly stuck
kubectl delete namespace local-dev --ignore-not-found=true --grace-period=0 --force

# Or patch the namespace
kubectl patch namespace local-dev -p '{"metadata":{"finalizers":[]}}' --type merge
```

---

## Advanced Debugging

### Connect to Pod
```bash
kubectl exec -it <pod-name> -n local-dev -- bash
```

### Port-Forward to Specific Pod
```bash
kubectl port-forward pod/mongo-mongodb-0 27017:27017 -n local-dev
```

### Stream Logs with Filtering
```bash
# MongoDB only
kubectl logs -n local-dev -f -l app.kubernetes.io/instance=mongo

# All pods, all containers
kubectl logs -n local-dev -f --all-containers=true
```

### Get Raw YAML
```bash
kubectl get pod <name> -n local-dev -o yaml
kubectl get svc <name> -n local-dev -o yaml
kubectl get pvc <name> -n local-dev -o yaml
```

### Check Persistent Volume Claims
```bash
kubectl get pvc -n local-dev
kubectl describe pvc <pvc-name> -n local-dev
```

---

## When All Else Fails

### Nuclear Reset
```bash
# Delete everything
make reset

# Wait
sleep 30

# Start fresh
make up
```

### Check Host System
```bash
# Docker daemon
docker ps
docker logs <container-id>

# Kubernetes
kubectl cluster-info
kubectl get nodes

# Disk space
df -h
du -sh ~/.kube
```

### Collect Debug Info
```bash
# Save cluster info
kubectl get all -n local-dev > /tmp/cluster-state.txt
kubectl describe nodes > /tmp/nodes.txt
kubectl describe pods -n local-dev > /tmp/pods.txt

# View all events
kubectl get events -n local-dev --sort-by='.lastTimestamp'
```

---

## Getting Help

Before asking for help, gather:
1. Output of `make status`
2. Output of `kubectl describe pod <problem-pod> -n local-dev`
3. Logs: `make logs S=<service>`
4. System info: `kubectl cluster-info`
5. Available resources: `kubectl top nodes`

---

## Quick Commands Summary

```bash
# Diagnostics
make status                                    # Check all services
make logs S=<service>                         # View service logs
kubectl describe pod <pod> -n local-dev       # Pod details
kubectl get events -n local-dev               # Cluster events

# Recovery
make ports                                     # Restart port-forwards
make down && make up                          # Restart all services
make reset                                    # Complete reset

# Debugging
kubectl exec -it <pod> -n local-dev -- bash  # Connect to pod
kubectl logs <pod> -n local-dev -f           # Stream logs
pgrep -f "kubectl port-forward"              # Check port-forwards
```

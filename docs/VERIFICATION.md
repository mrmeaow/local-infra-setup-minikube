# ✅ Deployment & Verification Checklist

## Pre-Deployment

- [ ] Kubernetes cluster is running (`kubectl cluster-info` works)
- [ ] kubectl is configured and accessible
- [ ] Helm 3.x is installed (`helm version` shows v3.x)
- [ ] Have internet access (for Helm chart downloads)
- [ ] Cluster has at least 8GB available memory
- [ ] Cluster has at least 20GB disk space

## Deployment Execution

```bash
# Run the deployment
make up

# Expected output should show:
# ✓ Creating namespace
# ✓ Adding repositories  
# ✓ Installing each service (1/6 through 6/6)
# ✓ Setting up port-forwards
# ✓ Connection details displayed
```

- [ ] `make up` completed without errors
- [ ] Connection details displayed at end
- [ ] No "ImagePullBackOff" errors

## Post-Deployment Verification

### Run Status Check
```bash
make status
```

#### Pod Status Section
- [ ] All MongoDB pods show `1/1 Running` (3 pods + 1 arbiter)
- [ ] PostgreSQL pod shows `1/1 Running`
- [ ] Redis pod shows `1/1 Running`
- [ ] MinIO pods show `1/1 Running` (2 pods)
- [ ] Mailpit pod shows `1/1 Running`
- [ ] SigNoz main pod shows `1/1 Running`
- [ ] SigNoz helper pods show `Running` or `Completed`

#### Service Status Section
- [ ] All services listed with ClusterIP addresses
- [ ] No services stuck in "Pending" state

#### Port-Forward Status Section
- [ ] Shows "✓ Port-forwards are active"
- [ ] Shows count of active forwards

#### Health Check Section (✓/✗)
- [ ] ✓ MongoDB
- [ ] ✓ PostgreSQL
- [ ] ✓ Redis
- [ ] ✓ MinIO API
- [ ] ✓ MinIO Console
- [ ] ✓ Mailpit UI
- [ ] ✓ Mailpit SMTP
- [ ] ✓ SigNoz

### Individual Service Tests

#### MongoDB
```bash
mongo mongodb://localhost:27017
# Should connect without error
# Type: exit
```
- [ ] Connection successful

#### PostgreSQL
```bash
psql -h localhost -U devuser -d devdb
# Password: devpass
# Should show: devdb=>
# Type: \q
```
- [ ] Connection successful
- [ ] Database "devdb" accessible

#### Redis
```bash
redis-cli -h localhost
# Should show: 127.0.0.1:6379>
# Type: ping
# Should return: PONG
# Type: exit
```
- [ ] Connection successful
- [ ] Ping returns PONG

#### MinIO API
```bash
# Test if API is accessible
curl -I http://localhost:9100
# Should return HTTP 200 or 403 (auth required)
```
- [ ] API responds

#### MinIO Console
```bash
# Open in browser
http://localhost:9090
# Login with: root / secretkey
```
- [ ] Browser opens console
- [ ] Login successful
- [ ] Dashboard loads

#### Mailpit
```bash
# Open in browser
http://localhost:8025
# Should show Mailpit UI
```
- [ ] Browser opens UI
- [ ] Shows inbox (empty initially)

#### SigNoz
```bash
# Open in browser
http://localhost:3301
# May take 1-2 min on first visit
```
- [ ] Browser opens UI
- [ ] Dashboard loads
- [ ] No errors shown

## Detailed Verification (Optional)

### Kubernetes-level Checks
```bash
# Check all pods
kubectl get pods -n local-dev -o wide
# All should show READY: 1/1 and STATUS: Running (or Completed for init pods)

# Check all services
kubectl get svc -n local-dev
# All should show CLUSTER-IP (not Pending)

# Check persistent volumes
kubectl get pvc -n local-dev
# All should show BOUND status

# Check events for errors
kubectl get events -n local-dev --sort-by='.lastTimestamp'
# Should show only normal/informational events
```

- [ ] All pods ready
- [ ] All services have IPs
- [ ] All PVCs bound
- [ ] No error events

### Resource Check
```bash
kubectl top nodes
kubectl top pods -n local-dev
```

- [ ] Nodes have available resources
- [ ] Pod resource usage reasonable
- [ ] No pods close to limits

### Network Connectivity Check
```bash
# From inside a pod
kubectl exec -it mongo-mongodb-0 -n local-dev -- ping redis-master

# Should show: requests being sent
```

- [ ] Pods can communicate

## Documentation Verification

- [ ] Read `SETUP.md` Quick Start section
- [ ] Read `QUICK_REF.md` for command reference
- [ ] Bookmarked `TROUBLESHOOTING.md` for later
- [ ] Understand connection strings
- [ ] Know which credentials to use

## Troubleshooting Reference

If any checks fail, refer to:

### Service Won't Start
→ See: `TROUBLESHOOTING.md` → Service Won't Start

### Can't Connect
→ See: `TROUBLESHOOTING.md` → Can't Connect to Service

### Port in Use
→ See: `TROUBLESHOOTING.md` → Port Forward Keeps Dying

### Specific Service Issue
→ Search: `TROUBLESHOOTING.md` for service name

## Final Sign-Off

- [ ] All pods running and healthy
- [ ] All services accessible via localhost
- [ ] Can connect to each service successfully
- [ ] Port-forwards established
- [ ] Documentation reviewed
- [ ] Know how to view logs: `make logs S=<service>`
- [ ] Know how to check status: `make status`
- [ ] Know how to stop services: `make down`
- [ ] Ready for development!

---

## Daily Usage Checklist

### Start of Day
```bash
# Check if services still running from yesterday
make status

# If down, start them
make up
```

- [ ] Services started successfully

### During Development
```bash
# Check on services
make status

# View logs if needed
make logs S=mongo  # (or other service)

# Test connectivity
redis-cli -h localhost
```

- [ ] Services responding
- [ ] Can debug with logs as needed

### End of Day
```bash
# Optional: Stop services to free resources
make down

# Or keep them running for next day
```

- [ ] Decided to stop or keep running

---

## Backup & Safety

- [ ] Know that `make reset` deletes all data (requires confirmation)
- [ ] Data is persisted until you run `make reset`
- [ ] You can safely run `make down` without data loss
- [ ] To restore: run `make up` again

---

## Performance Baseline

For reference, typical deployment times:
- MongoDB: 1-2 minutes
- PostgreSQL: 1-2 minutes
- Redis: 30 seconds - 1 minute
- MinIO: 1-2 minutes
- Mailpit: 30 seconds
- SigNoz: 3-5 minutes (slowest)

**Total first deployment: 10-15 minutes** ⏱️

---

## Next Steps

After everything is verified ✅:

1. **Explore**: Try connecting to each service
2. **Create Data**: Add a test collection in MongoDB, table in PostgreSQL
3. **Reference**: Bookmark QUICK_REF.md
4. **Bookmark**: Bookmark TROUBLESHOOTING.md
5. **Develop**: Use services for local development!

---

## Success! 🎉

Your local infrastructure is:
- ✅ Deployed
- ✅ Verified
- ✅ Accessible
- ✅ Documented
- ✅ Ready for development

**Happy coding!** 🚀

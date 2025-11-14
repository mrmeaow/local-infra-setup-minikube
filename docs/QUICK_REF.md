# Quick Reference

## 🚀 One-Liners

```bash
# Deploy everything
make up

# Check status
make status

# View logs
make logs S=mongo

# Stop services
make down

# Full reset
make reset
```

## 🎯 Service Access

| Service | URL/Connection |
|---------|---|
| MongoDB | `mongodb://localhost:27017` |
| PostgreSQL | `psql -h localhost -U devuser -d devdb` (pass: devpass) |
| Redis | `redis-cli -h localhost` |
| MinIO API | `http://localhost:9100` (user: root, pass: secretkey) |
| MinIO Console | `http://localhost:9090` |
| Mailpit | `http://localhost:8025` |
| Mailpit SMTP | `localhost:1025` |
| SigNoz | `http://localhost:3301` |

## 🔍 Debugging

```bash
# See all pods
kubectl get pods -n local-dev

# Describe a pod
kubectl describe pod <name> -n local-dev

# View pod logs
kubectl logs <pod-name> -n local-dev

# Execute in pod
kubectl exec -it <pod-name> -n local-dev -- bash

# Check services
kubectl get svc -n local-dev

# Check port-forwards
pgrep -f "kubectl port-forward" | wc -l
```

## 📊 Resource Limits

- MongoDB: 256Mi request → 512Mi limit
- PostgreSQL: 256Mi request → 512Mi limit
- Redis: 64Mi request → 256Mi limit
- MinIO: 256Mi request → 512Mi limit
- SigNoz: 512Mi+ (combined)

## 🛠️ Common Issues

| Issue | Solution |
|-------|----------|
| Port in use | `lsof -i :<port>` then `kill -9 <pid>` |
| Pod won't start | `make logs S=<service>` |
| Can't connect | Run `make status` to check port-forwards |
| ImagePullBackOff | Check internet/docker, or pre-pull image |
| SigNoz slow | Wait 5-10 min, check `make status` |

## 📝 Edit Configuration

Edit files in `values/` then run `make up` to re-deploy:
- `values/mongodb.yaml`
- `values/postgres.yaml`
- `values/redis.yaml`
- `values/minio.yaml`
- `values/signoz.yaml`

## 🗑️ Clean Up

```bash
# Stop services (keeps data)
make down

# Delete everything (WARNING: deletes all data)
make reset

# Kill stuck processes
pkill -f "kubectl port-forward"
```

## 📚 Full Docs

See `SETUP.md` for complete documentation and `IMPROVEMENTS.md` for what was changed.

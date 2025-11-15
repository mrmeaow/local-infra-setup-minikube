# 🏗️ Local Infra – Minikube Dev Environment

A production-grade local development infrastructure for multi-product workloads with comprehensive documentation.

## 🚀 Quick Start

```bash
make up              # Deploy all services
make status          # Check status
make ports           # Verify port-forwards
```

All services accessible on `localhost` with full transaction support in MongoDB.

## 📦 Included Services

- ✅ **MongoDB** - 3-node replica set with transactions
- ✅ **PostgreSQL** - Single node with dev credentials
- ✅ **Redis** - Standalone caching
- ✅ **MinIO** - S3-compatible storage
- ✅ **Mailpit** - Email testing & SMTP capture
- ✅ **SigNoz** - Observability & monitoring

## 📚 Documentation

All documentation is in the `docs/` directory. Start here:

### For Node.js Developers
- [**NODEJS_QUICK_START.md**](./docs/NODEJS_QUICK_START.md) - 5-minute quick start (copy-paste code)
- [**NODEJS_MONGODB_CONNECTION.md**](./docs/NODEJS_MONGODB_CONNECTION.md) - Complete guide
- [**MONGODB_TRANSACTIONS.md**](./docs/MONGODB_TRANSACTIONS.md) - Transaction examples

### For SigNoz & Observability
- [**SIGNOZ_OTEL_INTEGRATION.md**](./docs/SIGNOZ_OTEL_INTEGRATION.md) - Send logs & traces to SigNoz
  - Node.js, Python, Java, Go examples
  - HTTP/gRPC endpoints
  - Dashboard access at `http://localhost:3301`

### For MongoDB Compass
- [**MONGODB_COMPASS_CONNECTION.md**](./docs/MONGODB_COMPASS_CONNECTION.md) - Connection setup
- Connection string: `mongodb://localhost:27017/?replicaSet=rs0&directConnection=true`

### General Documentation
- [**DOCUMENTATION_INDEX.md**](./docs/DOCUMENTATION_INDEX.md) - Master index of all docs
- [**FINAL_SETUP_COMPLETE.md**](./docs/FINAL_SETUP_COMPLETE.md) - Setup overview
- [**TROUBLESHOOTING.md**](./docs/TROUBLESHOOTING.md) - Common issues & solutions

### Deep Dives
- [**MONGODB_SOLUTION_COMPLETE.md**](./docs/MONGODB_SOLUTION_COMPLETE.md) - Technical architecture
- [**MONGODB_NODEJS_MAP.md**](./docs/MONGODB_NODEJS_MAP.md) - Navigation guide

## 🔐 Connection Strings

| Service | Connection String |
|---------|-------------------|
| MongoDB | `mongodb://localhost:27017/?replicaSet=rs0&directConnection=true` |
| PostgreSQL | `postgresql://devuser:devpass@localhost:5432/devdb` |
| Redis | `redis://localhost:6379` |
| MinIO API | `http://localhost:9100` |
| MinIO Console | `http://localhost:9090` (user: root, pass: secretkey) |
| Mailpit | `http://localhost:8025` (SMTP: localhost:1025) |
| SigNoz UI | `http://localhost:3301` |
| SigNoz OTEL (gRPC) | `localhost:4317` |
| SigNoz OTEL (HTTP) | `http://localhost:4318` |

## 📊 Project Structure

```
/home/meaow/local-infra
├── README.md                          # This file
├── Makefile                           # Automation commands
├── docs/                              # All documentation (27 files)
│   ├── NODEJS_QUICK_START.md         # Start here for Node.js
│   ├── NODEJS_MONGODB_CONNECTION.md  # Comprehensive guide
│   ├── MONGODB_*.md                  # MongoDB guides
│   └── ...                            # All other docs
├── scripts/                           # Infrastructure scripts
│   ├── up.sh                         # Deploy services
│   ├── down.sh                       # Stop services
│   ├── status.sh                     # Health check
│   ├── logs.sh                       # View logs
│   ├── reset.sh                      # Full reset
│   └── port-forward.sh               # Port management
├── k8s/                              # Kubernetes configs
├── cluster/                          # Cluster configs
└── values/                           # Helm values
    ├── mongodb.yaml
    ├── postgres.yaml
    ├── redis.yaml
    ├── minio.yaml
    └── signoz.yaml
```

## 🎯 Common Commands

```bash
# Start infrastructure
make up

# Check status and connectivity
make status

# View service logs
make logs

# Manage port-forwards
make ports

# Stop all services
make down

# Full reset (with confirmation)
make reset

# Show all available commands
make help
```

## 🔌 MongoDB Connection Example (Node.js)

```javascript
const { MongoClient } = require('mongodb');

const uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true";
const client = new MongoClient(uri);

async function transferWithTransaction() {
  const session = client.startSession();
  session.startTransaction();
  
  try {
    const db = client.db('myapp');
    const accounts = db.collection('accounts');
    
    // Both operations succeed or both rollback
    await accounts.updateOne(
      { _id: 'alice' },
      { $inc: { balance: -100 } },
      { session }
    );
    
    await accounts.updateOne(
      { _id: 'bob' },
      { $inc: { balance: 100 } },
      { session }
    );
    
    await session.commitTransaction();
    console.log('✓ Transaction committed');
  } catch (error) {
    await session.abortTransaction();
    console.error('✗ Transaction failed:', error);
  } finally {
    await session.endSession();
    await client.close();
  }
}

transferWithTransaction().catch(console.error);
```

See [NODEJS_QUICK_START.md](./docs/NODEJS_QUICK_START.md) for more examples.

## ✅ Verification

Test that everything is working:

```bash
# Check all services
make status

# Test MongoDB connection
mongosh "mongodb://localhost:27017/?directConnection=true" --eval "db.adminCommand('ping')"

# Verify port-forwards
nc -zv localhost 27017
nc -zv localhost 5432
nc -zv localhost 6379
```

## 🐛 Troubleshooting

### MongoDB Compass: `getaddrinfo EAI_AGAIN` error
**Solution:** Add `directConnection=true` to connection string
```
mongodb://localhost:27017/?replicaSet=rs0&directConnection=true
```
See [MONGODB_COMPASS_CONNECTION.md](./docs/MONGODB_COMPASS_CONNECTION.md)

### Port already in use
```bash
lsof -i :27017
kill -9 <PID>
```

### Services won't start
```bash
make reset
make up
```

For more help, see [TROUBLESHOOTING.md](./docs/TROUBLESHOOTING.md)

## 📖 Documentation Files (27 total)

All files are in the `docs/` directory:

- **Quick Start:** NODEJS_QUICK_START.md, FINAL_SETUP_COMPLETE.md
- **MongoDB:** MONGODB.md, MONGODB_COMPASS_CONNECTION.md, MONGODB_SOLUTION_COMPLETE.md, MONGODB_TRANSACTIONS.md
- **Node.js:** NODEJS_MONGODB_CONNECTION.md, MONGODB_NODEJS_MAP.md
- **Reference:** QUICK_REF.md, TROUBLESHOOTING.md, DOCUMENTATION_INDEX.md
- **Project:** DEPLOYMENT_COMPLETE.md, PROJECT_COMPLETION.md, FINAL_STATUS.md

See [docs/DOCUMENTATION_INDEX.md](./docs/DOCUMENTATION_INDEX.md) for the complete index.

## 📊 Status

- ✅ All 6 services deployed
- ✅ All 8 ports accessible on localhost
- ✅ MongoDB transactions enabled
- ✅ Full documentation (27 files, 4500+ lines)
- ✅ Production-ready for development

## 🎓 Learning Resources

- **Need MongoDB?** → [docs/MONGODB.md](./docs/MONGODB.md)
- **Building with Node.js?** → [docs/NODEJS_QUICK_START.md](./docs/NODEJS_QUICK_START.md)
- **Want transactions?** → [docs/MONGODB_TRANSACTIONS.md](./docs/MONGODB_TRANSACTIONS.md)
- **Getting started?** → [docs/DOCUMENTATION_INDEX.md](./docs/DOCUMENTATION_INDEX.md)
- **Stuck?** → [docs/TROUBLESHOOTING.md](./docs/TROUBLESHOOTING.md)

## 📞 Getting Help

1. Check [docs/TROUBLESHOOTING.md](./docs/TROUBLESHOOTING.md) for common issues
2. Review [docs/QUICK_REF.md](./docs/QUICK_REF.md) for quick commands
3. See [docs/DOCUMENTATION_INDEX.md](./docs/DOCUMENTATION_INDEX.md) for all docs

---

**Last Updated:** November 15, 2025  
**Status:** ✅ Complete and Ready for Development  
**Infrastructure Version:** 1.0

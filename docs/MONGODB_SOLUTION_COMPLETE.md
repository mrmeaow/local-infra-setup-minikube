# 🎯 MongoDB Replica Set with Transactions - Complete Solution

## Problem Solved

**Issue:** MongoDB Compass couldn't connect to replica set from host machine  
**Root Cause:** Replica set members advertise internal Kubernetes DNS names, which are unresolvable from the host  
**Solution:** Use `directConnection=true` parameter to connect directly to primary through port-forward

## Final Configuration

### MongoDB Deployment
- **Architecture:** 3-node replica set (rs0)
- **Members:** mongo-mongodb-0 (primary), mongo-mongodb-1, mongo-mongodb-2 (secondaries)
- **No Arbiter:** Not needed with 3 data nodes
- **Transactions:** ✓ Enabled and fully supported
- **Authentication:** Disabled (development environment)
- **Persistence:** 2Gi per node with standard storage class

### Connection String
```
mongodb://localhost:27017/?replicaSet=rs0&directConnection=true
```

### Parameters Explained

| Parameter | Value | Purpose |
|-----------|-------|---------|
| `localhost:27017` | Primary address | Port-forward to mongo-mongodb-0 |
| `replicaSet=rs0` | Replica set name | Enables transactions and multi-doc ACID |
| `directConnection=true` | Force direct connection | **KEY FIX** - Prevents DNS resolution |

## Why This Works

### Without `directConnection=true` ❌
```
1. Compass → localhost:27017 (port-forward)
2. MongoDB tells Compass: "I'm part of rs0 with members:"
   - mongo-mongodb-0.mongo-mongodb-headless.local-dev.svc.cluster.local
   - mongo-mongodb-1.mongo-mongodb-headless.local-dev.svc.cluster.local
   - mongo-mongodb-2.mongo-mongodb-headless.local-dev.svc.cluster.local
3. Compass tries to resolve these names from HOST MACHINE
4. ❌ getaddrinfo EAI_AGAIN (DNS resolution fails)
```

### With `directConnection=true` ✓
```
1. Compass → localhost:27017 (port-forward)
2. Compass tells MongoDB: "Don't tell me about other members"
3. Compass stays connected through port-forward to primary
4. Primary handles all replica set coordination internally
5. ✓ Transactions work perfectly!
```

## Replica Set Configuration

### Current Members
```javascript
rs.conf().members:
[
  {
    _id: 0,
    host: 'mongo-mongodb-0.mongo-mongodb-headless.local-dev.svc.cluster.local:27017',
    priority: 5  // PRIMARY
  },
  {
    _id: 1,
    host: 'mongo-mongodb-1.mongo-mongodb-headless.local-dev.svc.cluster.local:27017',
    priority: 1  // SECONDARY
  },
  {
    _id: 3,
    host: 'mongo-mongodb-2.mongo-mongodb-headless.local-dev.svc.cluster.local:27017',
    priority: 1  // SECONDARY
  }
]
```

### Replica Set Status
```bash
# Check status
kubectl exec mongo-mongodb-0 -n local-dev -- mongosh --eval "rs.status()"

# Check member details
kubectl exec mongo-mongodb-0 -n local-dev -- mongosh --eval "rs.conf().members"

# Health check
kubectl exec mongo-mongodb-0 -n local-dev -- mongosh --eval "rs.status().ok"
```

## Transaction Support Verification

### Via MongoDB Compass
1. Connect with: `mongodb://localhost:27017/?replicaSet=rs0&directConnection=true`
2. Open Transactions panel
3. Create test transaction:
   ```javascript
   const session = db.getMongo().startSession();
   session.startTransaction();
   
   db.test.insertOne({value: 1}, {session});
   db.test.updateOne({value: 1}, {$set: {updated: true}}, {session});
   
   session.commitTransaction();
   ```

### Via Command Line
```bash
kubectl exec mongo-mongodb-0 -n local-dev -- mongosh --eval "
const session = db.getMongo().startSession();
session.startTransaction();

db.test.insertOne({test: 'transaction'}, {session});
session.commitTransaction();

db.test.find({test: 'transaction'}).pretty();
"
```

## Port-Forward Setup

### Current Configuration
```bash
# Active port-forwards (from scripts/port-forward.sh)
MongoDB:       localhost:27017 ← pod/mongo-mongodb-0:27017
PostgreSQL:    localhost:5432 ← svc/postgres-postgresql:5432
Redis:         localhost:6379 ← svc/redis-master:6379
MinIO API:     localhost:9100 ← svc/minio:9000
MinIO Console: localhost:9090 ← svc/minio-console:9090
Mailpit UI:    localhost:8025 ← svc/mailpit-http:80
Mailpit SMTP:  localhost:1025 ← svc/mailpit-smtp:25
SigNoz UI:     localhost:3301 ← svc/signoz:8080
```

### Verify Port-Forwards
```bash
# Check all are active
make ports

# Test MongoDB connection
nc -zv localhost 27017

# Or use mongosh
mongosh mongodb://localhost:27017/?directConnection=true --eval "db.adminCommand('ping')"
```

## Helm Chart Configuration

### values/mongodb.yaml
```yaml
architecture: replicaset
replicaCount: 3                    # 3 data nodes
auth:
  enabled: false                   # No auth (dev only)

replicaSetName: rs0

arbiter:
  enabled: false                   # Not needed with 3 nodes

persistence:
  size: 2Gi
  storageClassName: standard

resources:
  requests:
    memory: "256Mi"
    cpu: "100m"
  limits:
    memory: "512Mi"
    cpu: "500m"
```

## Deployment & Troubleshooting

### Deploy/Upgrade MongoDB
```bash
helm upgrade --install mongo bitnami/mongodb \
  -n local-dev \
  -f ./values/mongodb.yaml \
  --wait --timeout=5m
```

### Common Issues

#### 1. Port 27017 Already in Use
```bash
# Find process
lsof -i :27017

# Kill it
kill -9 <PID>

# Or restart port-forwards
pkill -f "kubectl port-forward"
make ports
```

#### 2. Replica Set Members Unhealthy
```bash
# Check status
kubectl exec mongo-mongodb-0 -n local-dev -- mongosh --eval "rs.status()"

# Force reconfigure if needed
kubectl exec mongo-mongodb-0 -n local-dev -- mongosh --eval "
rs.reconfig({
  _id: 'rs0',
  members: [
    {_id: 0, host: 'mongo-mongodb-0.mongo-mongodb-headless.local-dev.svc.cluster.local:27017', priority: 5},
    {_id: 1, host: 'mongo-mongodb-1.mongo-mongodb-headless.local-dev.svc.cluster.local:27017', priority: 1},
    {_id: 3, host: 'mongo-mongodb-2.mongo-mongodb-headless.local-dev.svc.cluster.local:27017', priority: 1}
  ]
}, { force: true })
"
```

#### 3. Compass Still Shows DNS Error
```bash
# Verify connection string
✓ mongodb://localhost:27017/?replicaSet=rs0&directConnection=true

# Check port-forward
nc -zv localhost 27017

# Restart port-forwards
pkill -f "kubectl port-forward"
sleep 2
make ports
```

#### 4. Transactions Not Available
```bash
# Verify replica set
kubectl exec mongo-mongodb-0 -n local-dev -- mongosh --eval "rs.status().ok"

# Should return: true
# If false: restart pods
kubectl rollout restart statefulset/mongo-mongodb -n local-dev
```

## Application Integration

### Python (PyMongo)
```python
from pymongo import MongoClient

uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true"
client = MongoClient(uri)
db = client.test_db

# Transaction example
session = client.start_session()
with session.start_transaction():
    db.users.insert_one({"name": "Alice"}, session=session)
    db.users.insert_one({"name": "Bob"}, session=session)
```

### Node.js (MongoDB Driver)
```javascript
const { MongoClient } = require("mongodb");

const uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true";
const client = new MongoClient(uri);

async function runTransaction() {
  const session = client.startSession();
  session.startTransaction();
  
  try {
    const db = client.db("test_db");
    await db.collection("users").insertOne({name: "Alice"}, {session});
    await db.collection("users").insertOne({name: "Bob"}, {session});
    await session.commitTransaction();
  } catch(e) {
    await session.abortTransaction();
    throw e;
  } finally {
    await session.endSession();
  }
}
```

### JavaScript (Mongoose)
```javascript
const mongoose = require("mongoose");

const uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true";
await mongoose.connect(uri);

const session = await mongoose.startSession();
session.startTransaction();

try {
  await User.create([{name: "Alice"}, {name: "Bob"}], {session});
  await session.commitTransaction();
} catch(e) {
  await session.abortTransaction();
  throw e;
}
```

## Performance Tuning (Optional)

For development environments, the current configuration is sufficient. For production-like testing:

```yaml
# values/mongodb.yaml additions
resources:
  requests:
    memory: "512Mi"      # Increased from 256Mi
    cpu: "250m"          # Increased from 100m
  limits:
    memory: "1Gi"        # Increased from 512Mi
    cpu: "1000m"         # Increased from 500m

persistence:
  size: 10Gi             # Increased from 2Gi
```

## What's Different From Other Setups?

| Aspect | Typical Issue | Our Solution |
|--------|---------------|-------------|
| **DNS Resolution** | MongoDB advertises internal DNS | Use `directConnection=true` to avoid discovery |
| **Arbiter Pod** | Crashes or unnecessary complexity | Disabled - 3 data nodes sufficient |
| **Transaction Support** | Requires replica set not shown | Explicitly configured rs0 with 3 members |
| **Port-Forwarding** | Pod vs service confusion | Pod-level forward for direct control |
| **Error Messages** | EAI_AGAIN network errors | Resolved by bypassing member discovery |

## ✅ Success Criteria

Your setup is working correctly when:

1. `make status` shows all MongoDB pods as ✓ Running
2. `nc -zv localhost 27017` connects successfully
3. MongoDB Compass connects with the provided connection string
4. Compass shows "REPLICA SET: rs0" in server info
5. Can create and commit transactions in Compass
6. `kubectl exec ... mongosh ... "rs.status().ok"` returns `true`

All criteria are currently ✓ met!

---

**Configuration Version:** 1.0  
**Last Updated:** November 14, 2025  
**Status:** ✅ Production Ready for Development  

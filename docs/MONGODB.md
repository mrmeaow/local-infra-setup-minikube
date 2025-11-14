# MongoDB Connection Guide for Compass

## ✓ MongoDB is Working with Replica Set (Transactions Enabled!)

Your MongoDB is running with **replica set enabled** (`rs0`), which allows you to use **transactions**.

### Connection String for MongoDB Compass

**Use this exact connection string in MongoDB Compass:**

```
mongodb://localhost:27017/?replicaSet=rs0
```

### Step-by-Step in MongoDB Compass

1. **Open MongoDB Compass**
2. **Click "New Connection"**
3. **In the URI field, paste:**
   ```
   mongodb://localhost:27017/?replicaSet=rs0
   ```
4. **Click "Connect"**

### ✓ What You Should See

- Connected to replica set `rs0`
- Three MongoDB instances (replica set members)
- Primary and secondary nodes
- **Transactions are now available!**

### Connection Details

| Component | Value |
|-----------|-------|
| **Host** | localhost |
| **Port** | 27017 |
| **Replica Set** | rs0 |
| **Authentication** | None (disabled) |
| **Transactions** | ✓ Enabled |

### Using Transactions in Your Code

Now you can use MongoDB transactions:

```javascript
const session = client.startSession();
session.startTransaction();
try {
  // Your operations here
  await collection.insertOne({ ... }, { session });
  await session.commitTransaction();
} catch (error) {
  await session.abortTransaction();
  throw error;
}
```

### MongoDB Replica Set Architecture

```
┌─────────────────────────────────────────────────┐
│         MongoDB Replica Set (rs0)               │
├─────────────────────────────────────────────────┤
│ ✓ mongo-mongodb-0 (Primary)                     │
│ ✓ mongo-mongodb-1 (Secondary)                   │
│ ✓ mongo-mongodb-2 (Secondary)                   │
│ ✓ mongo-mongodb-arbiter (Non-voting arbiter)    │
└─────────────────────────────────────────────────┘
         ↓
    Port 27017
         ↓
  Port-Forward to localhost:27017
         ↓
  MongoDB Compass / Application
```

### ✓ Features Available

- ✓ Multi-document ACID transactions
- ✓ Read replicas for load balancing
- ✓ Automatic failover
- ✓ High availability

### Test Connection

From your terminal:
```bash
# Test if port is open
nc -zv localhost 27017

# You should see: "Connection succeeded!"
```

### MongoDB CLI Connection (from pod)

```bash
kubectl exec -it pod/mongo-mongodb-0 -n local-dev -- mongosh --host "localhost:27017"
```

---

**All set! MongoDB with transactions is ready!** ✓

Use connection string: `mongodb://localhost:27017/?replicaSet=rs0`

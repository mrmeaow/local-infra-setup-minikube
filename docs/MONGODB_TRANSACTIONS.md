# ✓ MongoDB Replica Set with Transactions - READY!

## Connection Details

### 🔴 IMPORTANT: Connection String Parameter

**Always include `directConnection=true` in your connection string!**

```
mongodb://localhost:27017/?replicaSet=rs0&directConnection=true
```

**Why?** Without this parameter, MongoDB will try to discover replica set members using internal Kubernetes DNS names, causing `getaddrinfo EAI_AGAIN` errors. The `directConnection=true` parameter tells the driver to stay connected to the primary through the port-forward.

### MongoDB Compass Connection String

```
mongodb://localhost:27017/?replicaSet=rs0&directConnection=true
```

### Application Connection String

```
mongodb://localhost:27017/?replicaSet=rs0&directConnection=true
```

### Replica Set Information

| Property | Value |
|----------|-------|
| **Replica Set Name** | rs0 |
| **Host** | localhost |
| **Port** | 27017 |
| **Members** | 3 data nodes (mongo-mongodb-0, mongo-mongodb-1, mongo-mongodb-2) |
| **Authentication** | Disabled (no username/password) |
| **Transactions** | ✓ ENABLED |
| **Connection Mode** | ✓ directConnection=true (REQUIRED) |

---

## Using MongoDB Transactions

### Node.js / JavaScript Example

```javascript
const { MongoClient } = require('mongodb');

// IMPORTANT: Include directConnection=true to avoid DNS errors
const uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true";
const client = new MongoClient(uri);

async function withTransaction() {
  const session = client.startSession();
  
  try {
    await session.startTransaction();
    
    // All operations here are part of the transaction
    const db = client.db('mydb');
    const collection = db.collection('mycollection');
    
    await collection.insertOne({ name: 'test' }, { session });
    await collection.updateOne(
      { _id: 123 },
      { $set: { updated: true } },
      { session }
    );
    
    // Commit the transaction
    await session.commitTransaction();
    console.log('✓ Transaction committed successfully');
    
  } catch (error) {
    // Rollback on error
    await session.abortTransaction();
    console.error('✗ Transaction failed:', error.message);
    throw error;
  } finally {
    await session.endSession();
    await client.close();
  }
}

// Run transaction
withTransaction().catch(console.error);
```

### Node.js / Mongoose Example

```javascript
const mongoose = require('mongoose');

// IMPORTANT: Include directConnection=true to avoid DNS errors
const uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true";

await mongoose.connect(uri);

const userSchema = new mongoose.Schema({
  name: String,
  balance: Number
});

const User = mongoose.model('User', userSchema);

async function transferWithTransaction() {
  const session = await mongoose.startSession();
  
  try {
    session.startTransaction();
    
    // Deduct from sender
    await User.updateOne(
      { _id: 'alice' },
      { $inc: { balance: -100 } },
      { session }
    );
    
    // Add to receiver
    await User.updateOne(
      { _id: 'bob' },
      { $inc: { balance: 100 } },
      { session }
    );
    
    await session.commitTransaction();
    console.log('✓ Transfer completed successfully');
    
  } catch (error) {
    await session.abortTransaction();
    console.error('✗ Transfer failed:', error.message);
    throw error;
  } finally {
    await session.endSession();
  }
}

transferWithTransaction().catch(console.error);
```

### Python Example

```python
from pymongo import MongoClient
from pymongo.errors import OperationFailure

# IMPORTANT: Include directConnection=true to avoid DNS errors
uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true"
client = MongoClient(uri)

def with_transaction():
    session = client.start_session()
    
    try:
        session.start_transaction()
        
        db = client['mydb']
        collection = db['mycollection']
        
        collection.insert_one({ 'name': 'test' }, session=session)
        collection.update_one(
            { '_id': 123 },
            { '$set': { 'updated': True } },
            session=session
        )
        
        session.commit_transaction()
        print('✓ Transaction committed successfully')
        
    except OperationFailure as e:
        session.abort_transaction()
        print(f'✗ Transaction failed: {e}')
        raise

with_transaction()
```

### Python / PyMongo Transfer Example

```python
from pymongo import MongoClient
from pymongo.errors import OperationFailure

# IMPORTANT: Include directConnection=true to avoid DNS errors
uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true"
client = MongoClient(uri)

def transfer_with_transaction(sender_id, receiver_id, amount):
    session = client.start_session()
    db = client['mydb']
    accounts = db['accounts']
    
    try:
        session.start_transaction()
        
        # Deduct from sender
        accounts.update_one(
            { '_id': sender_id },
            { '$inc': { 'balance': -amount } },
            session=session
        )
        
        # Add to receiver
        accounts.update_one(
            { '_id': receiver_id },
            { '$inc': { 'balance': amount } },
            session=session
        )
        
        session.commit_transaction()
        print(f'✓ Transferred {amount} from {sender_id} to {receiver_id}')
        
    except OperationFailure as e:
        session.abort_transaction()
        print(f'✗ Transfer failed: {e}')
        raise
    finally:
        session.end_session()

# Use it
transfer_with_transaction('alice', 'bob', 100)
```

### Java Example

```java
MongoClient mongoClient = MongoClients.create("mongodb://localhost:27017/?replicaSet=rs0");
MongoDatabase database = mongoClient.getDatabase("mydb");
MongoCollection<Document> collection = database.getCollection("mycollection");

ClientSession session = mongoClient.startSession();

try {
    session.startTransaction();
    
    collection.insertOne(session, new Document("name", "test"));
    collection.updateOne(
        session,
        Filters.eq("_id", 123),
        new Document("$set", new Document("updated", true))
    );
    
    session.commitTransaction();
    
} catch (Exception e) {
    session.abortTransaction();
    throw e;
} finally {
    session.close();
}
```

---

## Verifying Replica Set Status

### From Terminal

```bash
# Port-forward already established, just run:
kubectl exec -n local-dev pod/mongo-mongodb-0 -- mongosh --quiet --eval "rs.status()"
```

### From MongoDB Compass

1. Connect with: `mongodb://localhost:27017/?replicaSet=rs0`
2. Go to "Admin" database
3. Go to "command" collection
4. You'll see replica set details

---

## Replica Set Architecture

```
┌────────────────────────────────────────────────┐
│        MongoDB Replica Set: rs0                │
├────────────────────────────────────────────────┤
│  PRIMARY: mongo-mongodb-0  (localhost:27017)   │
│  SECONDARY: mongo-mongodb-1                    │
│  SECONDARY: mongo-mongodb-2                    │
│  ARBITER: mongo-mongodb-arbiter (non-voting)   │
└────────────────────────────────────────────────┘
           ↓
    Port-Forward (localhost:27017)
           ↓
    Your Application / MongoDB Compass
```

---

## Features Available

✓ **Multi-Document ACID Transactions**
- Atomicity: All-or-nothing operations
- Consistency: Database stays consistent
- Isolation: Concurrent transactions don't interfere
- Durability: Committed changes persist

✓ **Automatic Failover**
- If primary goes down, election occurs
- Secondary becomes new primary
- Applications automatically reconnect

✓ **Replica Set Replication**
- Data replicated to all members
- Read preference options (primary, secondary, etc.)
- Backup-friendly architecture

✓ **High Availability**
- 3 nodes ensure availability
- Arbiter breaks ties during election
- Automatic recovery

---

## Common Operations

### Check Replica Set Configuration

```bash
kubectl exec -n local-dev pod/mongo-mongodb-0 -- mongosh --quiet --eval "rs.conf()"
```

### View Replication Status

```bash
kubectl exec -n local-dev pod/mongo-mongodb-0 -- mongosh --quiet --eval "rs.status().members"
```

### View Logs (All Pods)

```bash
make logs S=mongo
```

---

## Troubleshooting

### Transaction Fails with "not primary"

**Issue**: Transaction fails saying "not primary"

**Solution**: Ensure you're connecting to the replica set properly with the connection string:
```
mongodb://localhost:27017/?replicaSet=rs0
```

### Can't Connect from Compass

**Issue**: `EAI_AGAIN` or DNS resolution error

**Solution**: Use `localhost:27017`, not the internal Kubernetes DNS name

**Connection String:**
```
mongodb://localhost:27017/?replicaSet=rs0
```

### Port-Forward Not Working

**Issue**: Connection refused

**Solution**: Re-establish port-forwards
```bash
./scripts/port-forward.sh
# or
make ports
```

---

## Test Connection

```bash
# Quick test
nc -zv localhost 27017

# Should see: "Connection succeeded!"
```

---

## Summary

| Feature | Status |
|---------|--------|
| MongoDB Running | ✓ |
| Replica Set Enabled | ✓ |
| Transactions Available | ✓ |
| Port-Forward Active | ✓ |
| Ready for Production Dev | ✓ |

**Connection String for Transactions:**
```
mongodb://localhost:27017/?replicaSet=rs0
```

**Everything is ready!** 🎉

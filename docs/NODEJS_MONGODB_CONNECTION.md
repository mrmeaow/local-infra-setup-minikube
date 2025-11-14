# Node.js MongoDB Connection Guide

## Quick Start

### Connection String
```javascript
const uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true";
```

**Key Parameters:**
- `localhost:27017` - Local port-forward address
- `replicaSet=rs0` - Enable transactions
- `directConnection=true` - **REQUIRED** - Avoid DNS resolution errors

---

## Installation

```bash
# Using npm
npm install mongodb

# Using yarn
yarn add mongodb

# Using Mongoose (ORM)
npm install mongoose
```

---

## Basic Connection (No Transactions)

### MongoDB Driver

```javascript
const { MongoClient } = require('mongodb');

const uri = "mongodb://localhost:27017/?directConnection=true";
const client = new MongoClient(uri);

async function connect() {
  try {
    await client.connect();
    const db = client.db('myapp');
    
    // Simple insert
    const result = await db.collection('users').insertOne({
      name: 'Alice',
      email: 'alice@example.com'
    });
    
    console.log('✓ Inserted:', result.insertedId);
    
  } finally {
    await client.close();
  }
}

connect().catch(console.error);
```

---

## Transactions (Replica Set Required)

### With MongoDB Driver

```javascript
const { MongoClient } = require('mongodb');

const uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true";
const client = new MongoClient(uri);

async function transferMoney() {
  const session = client.startSession();
  
  try {
    // Start transaction
    session.startTransaction();
    
    const db = client.db('myapp');
    const accounts = db.collection('accounts');
    
    // Step 1: Deduct from sender
    await accounts.updateOne(
      { _id: 'alice' },
      { $inc: { balance: -100 } },
      { session }
    );
    
    // Step 2: Add to receiver
    await accounts.updateOne(
      { _id: 'bob' },
      { $inc: { balance: 100 } },
      { session }
    );
    
    // Commit all changes
    await session.commitTransaction();
    console.log('✓ Transaction committed');
    
  } catch (error) {
    // Rollback everything if error
    await session.abortTransaction();
    console.error('✗ Transaction rolled back:', error.message);
    throw error;
    
  } finally {
    await session.endSession();
    await client.close();
  }
}

transferMoney().catch(console.error);
```

### With Mongoose

```javascript
const mongoose = require('mongoose');

const uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true";

await mongoose.connect(uri);

// Define schema
const accountSchema = new mongoose.Schema({
  _id: String,
  balance: Number
});

const Account = mongoose.model('Account', accountSchema);

async function transferMoney() {
  const session = await mongoose.startSession();
  
  try {
    session.startTransaction();
    
    // Deduct from sender
    await Account.updateOne(
      { _id: 'alice' },
      { $inc: { balance: -100 } },
      { session }
    );
    
    // Add to receiver
    await Account.updateOne(
      { _id: 'bob' },
      { $inc: { balance: 100 } },
      { session }
    );
    
    await session.commitTransaction();
    console.log('✓ Transaction committed');
    
  } catch (error) {
    await session.abortTransaction();
    console.error('✗ Transaction failed:', error.message);
    throw error;
    
  } finally {
    await session.endSession();
  }
}

transferMoney().catch(console.error);
```

---

## Express.js Example

### Basic Setup

```javascript
const express = require('express');
const { MongoClient } = require('mongodb');

const app = express();
app.use(express.json());

const uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true";
let client;

// Connect to MongoDB on startup
app.listen(3000, async () => {
  client = new MongoClient(uri);
  await client.connect();
  console.log('✓ Connected to MongoDB');
  console.log('✓ Server running on http://localhost:3000');
});

// GET - Fetch all users
app.get('/users', async (req, res) => {
  try {
    const db = client.db('myapp');
    const users = await db.collection('users').find({}).toArray();
    res.json(users);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// POST - Create user
app.post('/users', async (req, res) => {
  try {
    const db = client.db('myapp');
    const result = await db.collection('users').insertOne(req.body);
    res.status(201).json({
      success: true,
      insertedId: result.insertedId
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// POST - Transfer money (with transaction)
app.post('/transfer', async (req, res) => {
  const { from, to, amount } = req.body;
  const session = client.startSession();
  
  try {
    session.startTransaction();
    
    const db = client.db('myapp');
    const accounts = db.collection('accounts');
    
    await accounts.updateOne(
      { _id: from },
      { $inc: { balance: -amount } },
      { session }
    );
    
    await accounts.updateOne(
      { _id: to },
      { $inc: { balance: amount } },
      { session }
    );
    
    await session.commitTransaction();
    
    res.json({
      success: true,
      message: `Transferred ${amount} from ${from} to ${to}`
    });
    
  } catch (error) {
    await session.abortTransaction();
    res.status(500).json({ error: error.message });
    
  } finally {
    await session.endSession();
  }
});
```

---

## Connection Pool Configuration

### For Production-Like Settings

```javascript
const { MongoClient } = require('mongodb');

const uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true";

const client = new MongoClient(uri, {
  maxPoolSize: 10,
  minPoolSize: 2,
  socketTimeoutMS: 45000,
  serverSelectionTimeoutMS: 5000,
});

await client.connect();
console.log('✓ Connected with connection pool');
```

---

## Error Handling

```javascript
const { MongoClient, MongoError } = require('mongodb');

const uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true";
const client = new MongoClient(uri);

async function safeOperation() {
  try {
    await client.connect();
    
    const db = client.db('myapp');
    const result = await db.collection('users').insertOne({
      name: 'Alice'
    });
    
    console.log('✓ Success:', result.insertedId);
    
  } catch (error) {
    if (error.name === 'MongoWriteConcernError') {
      console.error('Write concern error:', error.message);
    } else if (error.name === 'MongoNetworkError') {
      console.error('Network error - check if MongoDB is running');
    } else if (error.code === 11000) {
      console.error('Duplicate key error');
    } else {
      console.error('General error:', error.message);
    }
    throw error;
    
  } finally {
    await client.close();
  }
}

safeOperation().catch(console.error);
```

---

## Testing Transactions

### Simple Test Script

```javascript
const { MongoClient } = require('mongodb');

const uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true";
const client = new MongoClient(uri);

async function testTransaction() {
  const session = client.startSession();
  
  try {
    // Verify connection
    console.log('Testing MongoDB connection...');
    const adminDb = client.db('admin');
    await adminDb.command({ ping: 1 });
    console.log('✓ Connected to MongoDB');
    
    // Verify replica set
    console.log('\nChecking replica set...');
    const replicaStatus = await adminDb.command({ replSetGetStatus: 1 });
    console.log('✓ Replica set:', replicaStatus.set);
    console.log('  Members:', replicaStatus.members.length);
    
    // Test transaction
    console.log('\nTesting transaction...');
    session.startTransaction();
    
    const db = client.db('test');
    const col = db.collection('test');
    
    await col.insertOne({ test: 'value' }, { session });
    await session.commitTransaction();
    
    console.log('✓ Transaction successful!');
    
  } catch (error) {
    await session.abortTransaction();
    console.error('✗ Error:', error.message);
    throw error;
    
  } finally {
    await session.endSession();
    await client.close();
  }
}

testTransaction().catch(console.error);
```

**Run it:**
```bash
node test-transaction.js
```

---

## Troubleshooting

### Connection Error: `EAI_AGAIN`
```
Error: getaddrinfo EAI_AGAIN mongo-mongodb-0.mongo-mongodb-headless.local-dev.svc.cluster.local
```

**Fix:** Add `directConnection=true` to connection string
```javascript
// ✗ Wrong
const uri = "mongodb://localhost:27017/?replicaSet=rs0";

// ✓ Correct
const uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true";
```

### Connection Error: Port Not Accessible
```
Error: connect ECONNREFUSED 127.0.0.1:27017
```

**Fix:** Start port-forward
```bash
make ports
# or
kubectl port-forward pod/mongo-mongodb-0 27017:27017 -n local-dev
```

### Transaction Error: Not a Replica Set
```
Error: Cannot use transactions outside a replica set
```

**Fix:** Ensure `replicaSet=rs0` is in connection string
```javascript
// ✗ Wrong
const uri = "mongodb://localhost:27017/?directConnection=true";

// ✓ Correct
const uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true";
```

---

## Best Practices

### ✅ DO
- ✓ Always include `directConnection=true` in connection string
- ✓ Use connection pooling for production
- ✓ Handle errors in transactions with try/catch
- ✓ Close connections in finally block
- ✓ Use `replicaSet=rs0` for transactions

### ❌ DON'T
- ✗ Don't forget `directConnection=true` (causes DNS errors)
- ✗ Don't create new client for each request
- ✗ Don't skip error handling in transactions
- ✗ Don't forget to end sessions
- ✗ Don't use transactions without replica set

---

## Connection String Reference

| Use Case | Connection String |
|----------|-------------------|
| Simple queries | `mongodb://localhost:27017/?directConnection=true` |
| Transactions | `mongodb://localhost:27017/?replicaSet=rs0&directConnection=true` |
| Mongoose | `mongodb://localhost:27017/?replicaSet=rs0&directConnection=true` |
| With auth | `mongodb://user:pass@localhost:27017/?replicaSet=rs0&directConnection=true` |
| Multiple options | `mongodb://localhost:27017/?replicaSet=rs0&directConnection=true&maxPoolSize=10&socketTimeoutMS=45000` |

---

## Resources

- [MongoDB Node.js Driver](https://www.mongodb.com/docs/drivers/node/)
- [Mongoose Documentation](https://mongoosejs.com/)
- [MongoDB Transactions Guide](https://www.mongodb.com/docs/manual/core/transactions/)
- `MONGODB_SOLUTION_COMPLETE.md` - Technical deep dive
- `MONGODB_COMPASS_CONNECTION.md` - Connection troubleshooting

---

**Last Updated:** November 15, 2025  
**Status:** ✅ Ready for Production Development  

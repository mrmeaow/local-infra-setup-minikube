# 🚀 Developer Quick Start - Node.js + MongoDB

## 5-Minute Setup

### 1. Ensure MongoDB is Running
```bash
make status
# Check: ✓ MongoDB
```

### 2. Install Dependencies
```bash
npm install mongodb
# or
npm install mongoose
```

### 3. Copy This Connection Code

#### Simple Queries (No Transactions)
```javascript
const { MongoClient } = require('mongodb');

const uri = "mongodb://localhost:27017/?directConnection=true";
const client = new MongoClient(uri);

async function main() {
  try {
    await client.connect();
    const db = client.db('myapp');
    
    // Insert
    await db.collection('users').insertOne({ name: 'Alice' });
    
    // Query
    const users = await db.collection('users').find({}).toArray();
    console.log(users);
    
  } finally {
    await client.close();
  }
}

main().catch(console.error);
```

#### With Transactions (Recommended)
```javascript
const { MongoClient } = require('mongodb');

const uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true";
const client = new MongoClient(uri);

async function transferMoney(from, to, amount) {
  const session = client.startSession();
  
  try {
    session.startTransaction();
    
    const db = client.db('myapp');
    const accounts = db.collection('accounts');
    
    // Both succeed or both fail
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
    console.log('✓ Transfer complete');
    
  } catch (error) {
    await session.abortTransaction();
    console.error('✗ Transfer failed:', error.message);
    throw error;
  } finally {
    await session.endSession();
    await client.close();
  }
}

transferMoney('alice', 'bob', 100).catch(console.error);
```

---

## Connection Strings

### For Development
```javascript
// Simple operations
"mongodb://localhost:27017/?directConnection=true"

// Transactions
"mongodb://localhost:27017/?replicaSet=rs0&directConnection=true"
```

### Key Parameters
| Param | Value | Why |
|-------|-------|-----|
| `localhost:27017` | Local address | Port-forward |
| `replicaSet=rs0` | Replica set name | Enables transactions |
| `directConnection=true` | Direct connection | **Prevents DNS errors** |

---

## Common Tasks

### Create Database & Collection
```javascript
const db = client.db('myapp');
const col = db.collection('users');

await col.insertOne({ name: 'Alice', email: 'alice@example.com' });
```

### Query Data
```javascript
// Find one
const user = await col.findOne({ _id: 'alice' });

// Find many
const users = await col.find({ role: 'admin' }).toArray();

// Count
const count = await col.countDocuments({ active: true });
```

### Update Data
```javascript
// Update one
await col.updateOne(
  { _id: 'alice' },
  { $set: { email: 'alice2@example.com' } }
);

// Update many
await col.updateMany(
  { role: 'user' },
  { $set: { verified: true } }
);
```

### Delete Data
```javascript
// Delete one
await col.deleteOne({ _id: 'alice' });

// Delete many
await col.deleteMany({ archived: true });
```

### Transaction Pattern
```javascript
const session = client.startSession();
session.startTransaction();

try {
  // Your operations here
  // Pass { session } to each operation
  await col.insertOne({ ... }, { session });
  await col.updateOne({ ... }, { ... }, { session });
  
  // Commit if all succeed
  await session.commitTransaction();
  
} catch (error) {
  // Rollback on any error
  await session.abortTransaction();
  throw error;
  
} finally {
  await session.endSession();
}
```

---

## Express.js Example

```javascript
const express = require('express');
const { MongoClient } = require('mongodb');

const app = express();
app.use(express.json());

const uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true";
let client;

// Initialize on startup
app.listen(3000, async () => {
  client = new MongoClient(uri);
  await client.connect();
  console.log('✓ Server running on http://localhost:3000');
});

// GET /users
app.get('/users', async (req, res) => {
  try {
    const db = client.db('myapp');
    const users = await db.collection('users').find({}).toArray();
    res.json(users);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// POST /users
app.post('/users', async (req, res) => {
  try {
    const db = client.db('myapp');
    const result = await db.collection('users').insertOne(req.body);
    res.status(201).json({ insertedId: result.insertedId });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// POST /transfer (with transaction)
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
    res.json({ success: true });
    
  } catch (error) {
    await session.abortTransaction();
    res.status(500).json({ error: error.message });
  } finally {
    await session.endSession();
  }
});
```

---

## Troubleshooting

### Error: `getaddrinfo EAI_AGAIN`
```
Missing directConnection=true in connection string
Add to your URI: ?directConnection=true
```

### Error: `Cannot use transactions outside a replica set`
```
Missing replicaSet=rs0 in connection string
Add to your URI: ?replicaSet=rs0&directConnection=true
```

### Error: `connect ECONNREFUSED`
```
MongoDB not running or port-forward not active
Run: make ports
```

### Check MongoDB is Working
```bash
# From command line
mongosh "mongodb://localhost:27017/?directConnection=true" --eval "db.adminCommand('ping')"

# Should output: { ok: 1 }
```

---

## Mongoose Setup (Optional)

### Installation
```bash
npm install mongoose
```

### Connection
```javascript
const mongoose = require('mongoose');

const uri = "mongodb://localhost:27017/?replicaSet=rs0&directConnection=true";

await mongoose.connect(uri);
console.log('✓ Connected to MongoDB via Mongoose');
```

### Define Schema
```javascript
const userSchema = new mongoose.Schema({
  name: String,
  email: String,
  balance: Number
});

const User = mongoose.model('User', userSchema);
```

### Use with Transactions
```javascript
const session = await mongoose.startSession();
session.startTransaction();

try {
  await User.updateOne(
    { _id: 'alice' },
    { $inc: { balance: -100 } },
    { session }
  );
  
  await User.updateOne(
    { _id: 'bob' },
    { $inc: { balance: 100 } },
    { session }
  );
  
  await session.commitTransaction();
} catch (error) {
  await session.abortTransaction();
  throw error;
} finally {
  await session.endSession();
}
```

---

## API Reference

### MongoClient
```javascript
const client = new MongoClient(uri, options);
await client.connect();
await client.close();
```

### Database
```javascript
const db = client.db('database-name');
const collection = db.collection('collection-name');
```

### Basic Operations
```javascript
await collection.insertOne(doc);
await collection.insertMany(docs);
await collection.findOne(filter);
await collection.find(filter).toArray();
await collection.updateOne(filter, update);
await collection.updateMany(filter, update);
await collection.deleteOne(filter);
await collection.deleteMany(filter);
```

### Transactions
```javascript
const session = client.startSession();
session.startTransaction();
// Operations with { session }
await session.commitTransaction();
await session.abortTransaction();
await session.endSession();
```

---

## Useful Links

- **Comprehensive Guide:** `NODEJS_MONGODB_CONNECTION.md`
- **Transaction Examples:** `MONGODB_TRANSACTIONS.md`
- **Compass Connection:** `MONGODB_COMPASS_CONNECTION.md`
- **All Docs:** `DOCUMENTATION_INDEX.md`
- **MongoDB Docs:** https://www.mongodb.com/docs/drivers/node/
- **Mongoose Docs:** https://mongoosejs.com/

---

## Next Steps

1. ✓ Copy connection code above
2. ✓ Run `npm install mongodb`
3. ✓ Create `app.js` with connection code
4. ✓ Run `node app.js`
5. ✓ Check console output for `✓ Connected`

You're ready to go! 🚀

---

**Last Updated:** November 15, 2025  
**Status:** ✅ Ready for Development  

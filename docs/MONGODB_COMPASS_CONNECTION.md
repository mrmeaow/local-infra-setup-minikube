# MongoDB Compass Connection Guide

## Quick Connection

**Connection String:**
```
mongodb://localhost:27017/?replicaSet=rs0&directConnection=true
```

**Key Parameters:**
- `replicaSet=rs0` - Enables transactions and multi-document ACID
- `directConnection=true` - **CRITICAL** - Connects directly to primary without DNS discovery

## Why `directConnection=true`?

When connecting to a replica set from outside Kubernetes:

1. MongoDB Compass connects to `localhost:27017`
2. Without `directConnection=true`, the primary tells Compass about all replica set members
3. The primary advertises members using internal Kubernetes DNS (e.g., `mongo-mongodb-0.mongo-mongodb-headless.local-dev.svc.cluster.local`)
4. Compass tries to connect to those internal DNS names from your host machine
5. **Result: DNS resolution fails with `EAI_AGAIN`**

With `directConnection=true`:
- Compass stays connected to the primary through the port-forward
- Doesn't attempt to discover other members
- Transactions still work because the primary handles replica set logic
- ✅ Works seamlessly!

## Connection Steps

1. **Ensure services are running:**
   ```bash
   make status
   ```
   MongoDB should show ✓

2. **Ensure port-forwards are active:**
   ```bash
   make ports
   ```
   Should show: `MongoDB: localhost:27017`

3. **In MongoDB Compass:**
   - Enter connection string: `mongodb://localhost:27017/?replicaSet=rs0&directConnection=true`
   - Click "Connect"
   - Compass should connect successfully

4. **Test Transactions:**
   - See [MONGODB_TRANSACTIONS.md](./MONGODB_TRANSACTIONS.md) for code examples
   - Transactions require a replica set - ✓ you have one
   - Transactions work with `directConnection=true`

## Troubleshooting

| Issue | Solution |
|-------|----------|
| `EAI_AGAIN` error | Add `directConnection=true` to connection string |
| Port 27017 not accessible | Run `make ports` to start port-forwards |
| Can't connect to compass | Run `make status` and verify MongoDB shows ✓ |
| Transactions not working | Verify `replicaSet=rs0` in connection string |

## Connection String Variations

All of these work for development:

```
# Basic connection (requires directConnection)
mongodb://localhost:27017/?directConnection=true

# With replica set (recommended for transactions)
mongodb://localhost:27017/?replicaSet=rs0&directConnection=true

# Alternative syntax
mongodb://localhost:27017/?replicaSet=rs0&serverSelectionTimeoutMS=5000&directConnection=true
```

## Under the Hood

**Replica Set Configuration:**
- Primary: `mongo-mongodb-0` (pod IP) → mapped to localhost:27017
- Secondary 1: `mongo-mongodb-1` (pod IP)
- Secondary 2: `mongo-mongodb-2` (pod IP)
- Arbiter: `mongo-mongodb-arbiter-0` (pod IP)

**Internal vs External:**
- **Inside Kubernetes**: All members accessible via internal DNS
- **From your host**: Only primary accessible via localhost:27017 port-forward
- **directConnection=true**: Tells driver "don't try to connect to other members"

## Example: Transaction Code

```javascript
// This works with directConnection=true!
const session = db.getMongo().startSession();
session.startTransaction();

try {
  db.users.insertOne({name: "Alice", balance: 1000}, {session});
  db.users.insertOne({name: "Bob", balance: 500}, {session});
  session.commitTransaction();
} catch(e) {
  session.abortTransaction();
  throw e;
}
```

See [MONGODB_TRANSACTIONS.md](./MONGODB_TRANSACTIONS.md) for more examples.

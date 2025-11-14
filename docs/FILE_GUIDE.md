# 📂 File Structure & Documentation Map

## Project Structure

```
local-infra/
├── 📋 Documentation
│   ├── SETUP.md                 ← START HERE: Complete setup guide
│   ├── QUICK_REF.md            ← Quick command reference
│   ├── TROUBLESHOOTING.md       ← Troubleshooting guide
│   ├── IMPROVEMENTS.md          ← What was changed
│   ├── README_IMPROVEMENTS.md   ← Executive summary
│   ├── SUMMARY.md              ← Visual before/after
│   └── FILE_GUIDE.md           ← This file
│
├── 🔨 Scripts
│   ├── up.sh                    ← Deploy all services
│   ├── down.sh                  ← Stop all services
│   ├── reset.sh                 ← Full reset (delete everything)
│   ├── status.sh                ← Check service health
│   ├── logs.sh                  ← View service logs
│   └── port-forward.sh          ← Setup port-forwards
│
├── ⚙️ Configuration
│   ├── values/
│   │   ├── mongodb.yaml         ← MongoDB settings
│   │   ├── postgres.yaml        ← PostgreSQL settings
│   │   ├── redis.yaml           ← Redis settings
│   │   ├── minio.yaml           ← MinIO settings (FIXED!)
│   │   └── signoz.yaml          ← SigNoz settings
│   ├── Makefile                 ← Command shortcuts
│   └── cluster/
│       ├── k3d/config           ← k3d cluster config
│       └── minikube/            ← minikube scripts
│
├── 🛠️ Kubernetes
│   ├── k8s/
│   │   ├── config/
│   │   │   └── app-configmap.yaml
│   │   └── networking/
│
├── 📖 References
│   └── docs/
│       └── step-by-step-setup.md
│
└── README.md                    ← Original README
```

---

## 📚 Documentation Guide

### For Different Use Cases

#### 🚀 I want to get started quickly
**Read:** `SETUP.md` → "Quick Start" section (5 minutes)
```bash
make up
make status
```

#### 🔍 I want a complete reference
**Read:** `SETUP.md` → Full document (20 minutes)
- Architecture overview
- Connection details
- Configuration options
- Advanced usage

#### ⚡ I need quick commands
**Read:** `QUICK_REF.md` (2 minutes)
- One-liners
- Service access
- Debugging commands
- Common issues

#### 🔧 Something's broken, help!
**Read:** `TROUBLESHOOTING.md` (search your issue)
- Organized by symptom
- Step-by-step solutions
- Advanced debugging
- Recovery procedures

#### 📊 What changed here?
**Read:** `IMPROVEMENTS.md` (10 minutes)
- Issues fixed
- Files changed
- Benefits
- Key improvements

#### 👀 Show me the visual before/after
**Read:** `SUMMARY.md` (5 minutes)
- Visual comparison
- Critical fixes explained
- Metrics
- Quality indicators

#### 💼 Executive summary
**Read:** `README_IMPROVEMENTS.md` (15 minutes)
- Complete overview
- What was done
- Verification checklist
- Key learnings

---

## 🔨 Scripts Reference

### `scripts/up.sh`
**Purpose:** Deploy all services  
**Usage:** `./scripts/up.sh` or `make up`  
**What it does:**
- Creates namespace
- Adds Helm repositories
- Deploys 6 services in order
- Sets up port-forwards
- Displays connection details

**Output:** Progress indicators, connection strings

---

### `scripts/down.sh`
**Purpose:** Stop all services  
**Usage:** `./scripts/down.sh` or `make down`  
**What it does:**
- Kills port-forward processes
- Uninstalls all Helm releases
- Cleans up resources

**Output:** Status messages, completion notice

---

### `scripts/reset.sh`
**Purpose:** Complete reset (deletes all data)  
**Usage:** `./scripts/reset.sh` or `make reset`  
**What it does:**
- Stops all services
- Deletes namespace
- Removes all persistent data

**Output:** Confirmation prompt, status messages

---

### `scripts/status.sh`
**Purpose:** Check service health and connectivity  
**Usage:** `./scripts/status.sh` or `make status`  
**What it does:**
- Shows pod status
- Shows service status
- Verifies port-forwards
- Tests connectivity to each service

**Output:** Color-coded health checks, connection strings for working services

---

### `scripts/logs.sh`
**Purpose:** View logs for a specific service  
**Usage:** `./scripts/logs.sh <service>` or `make logs S=<service>`  
**Services:** mongo, postgres, redis, minio, mailpit, signoz  
**What it does:**
- Streams logs from service pods
- Multiple fallback label strategies

**Output:** Real-time logs

---

### `scripts/port-forward.sh`
**Purpose:** Setup port-forwards to all services  
**Usage:** `./scripts/port-forward.sh` or `make ports`  
**What it does:**
- Kills existing port-forwards
- Establishes new port-forwards
- Maps services to localhost ports

**Output:** Visual mapping of all port-forwards

---

## ⚙️ Configuration Files

### `values/mongodb.yaml`
**Configures:** MongoDB Helm chart (bitnami)  
**Key settings:**
- Replica set with 3 replicas
- No authentication
- 2Gi persistence
- 256Mi request / 512Mi limit

---

### `values/postgres.yaml`
**Configures:** PostgreSQL Helm chart (bitnami)  
**Key settings:**
- User: `devuser`, Password: `devpass`
- Database: `devdb`
- 5Gi persistence
- 256Mi request / 512Mi limit

---

### `values/redis.yaml`
**Configures:** Redis Helm chart (bitnami)  
**Key settings:**
- Standalone mode
- No authentication
- 1Gi persistence
- 64Mi request / 256Mi limit (lightweight)

---

### `values/minio.yaml`
**Configures:** MinIO Helm chart (bitnami)  
**Key settings:**
- ✅ **FIXED:** Explicit image specification
- User: `root`, Password: `secretkey`
- 5Gi persistence
- Liveness & readiness probes
- 256Mi request / 512Mi limit

---

### `values/signoz.yaml`
**Configures:** SigNoz Helm chart  
**Key settings:**
- ClickHouse with 5Gi persistence
- Frontend enabled
- OtelCollector configured
- Proper resource allocation for all components

---

## 🎯 Makefile Targets

```makefile
help        → Show help with all commands and details
up          → Deploy all services
down        → Stop all services
reset       → Complete reset (delete everything)
status      → Check service health
logs        → View service logs (usage: make logs S=<service>)
ports       → Re-establish port-forwards
```

---

## 📖 Reading Paths

### New to the Project?
1. Read: `SETUP.md` → Quick Start
2. Run: `make up`
3. Read: `QUICK_REF.md` for commands
4. Run: `make status` to verify

### Troubleshooting an Issue?
1. Run: `make status`
2. Search: `TROUBLESHOOTING.md` for your symptom
3. Follow: Step-by-step solution
4. Check: `make status` again to verify fix

### Want to Understand Everything?
1. Read: `SUMMARY.md` for overview
2. Read: `SETUP.md` for complete guide
3. Read: `IMPROVEMENTS.md` for changes
4. Reference: `TROUBLESHOOTING.md` as needed

### Customizing the Setup?
1. Read: `SETUP.md` → Configuration section
2. Edit: `values/*.yaml` files
3. Run: `make up` to re-deploy
4. Verify: `make status` to check

---

## 🔗 Quick Links

| Need | File | Section |
|------|------|---------|
| Quick start | SETUP.md | Quick Start |
| Commands | QUICK_REF.md | One-Liners |
| Connection strings | SETUP.md | Connection Details |
| Credentials | QUICK_REF.md | Service Access |
| Troubleshooting | TROUBLESHOOTING.md | Common Issues |
| Changes | IMPROVEMENTS.md | Issues Fixed |
| Before/After | SUMMARY.md | Before & After |
| Configuration | SETUP.md | Configuration |
| Advanced | SETUP.md | Advanced Usage |

---

## 🎓 Learning Path

### Beginner (10 minutes)
1. Read: SETUP.md → Quick Start
2. Run: `make up`
3. Run: `make status`
4. Connect to one service

### Intermediate (30 minutes)
1. Read: SETUP.md → full
2. Try: Different make commands
3. View: `make logs S=<service>`
4. Modify: One values file and re-deploy

### Advanced (1+ hour)
1. Read: Kubernetes docs for Helm charts
2. Explore: `kubectl get all -n local-dev`
3. Modify: Multiple services
4. Troubleshoot: Using TROUBLESHOOTING.md

---

## ✅ Verification Checklist

After reading docs and deploying:
- [ ] Read SETUP.md Quick Start
- [ ] Ran `make up` successfully
- [ ] Ran `make status` and all services show ✓
- [ ] Can connect to at least one service
- [ ] Have QUICK_REF.md bookmarked
- [ ] Know where TROUBLESHOOTING.md is if needed

---

## 🆘 Where to Find Help

| Question | Answer |
|----------|--------|
| How do I start? | SETUP.md → Quick Start |
| What commands exist? | QUICK_REF.md or `make help` |
| How do I connect? | SETUP.md → Connection Details |
| Service won't start? | TROUBLESHOOTING.md → Common Issues |
| What changed? | IMPROVEMENTS.md |
| I'm lost | SUMMARY.md for overview |
| Advanced usage? | SETUP.md → Advanced Usage |

---

## 📊 Documentation Statistics

| Document | Lines | Purpose |
|----------|-------|---------|
| SETUP.md | 250+ | Complete guide |
| TROUBLESHOOTING.md | 400+ | Issue resolution |
| README_IMPROVEMENTS.md | 200+ | Executive summary |
| SUMMARY.md | 200+ | Visual overview |
| QUICK_REF.md | 80+ | Quick reference |
| IMPROVEMENTS.md | 100+ | Change summary |
| FILE_GUIDE.md | 300+ | This file |

**Total:** 1500+ lines of documentation!

---

## 🎉 You're Ready!

Start with:
```bash
make up
```

Then check:
```bash
make status
```

Bookmark `QUICK_REF.md` and `TROUBLESHOOTING.md` for quick access.

**Enjoy your local infrastructure!** 🚀

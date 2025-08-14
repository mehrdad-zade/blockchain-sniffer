# 🔍 Blockchain Sniffer

A comprehensive, scalable blockchain transaction monitoring system with real-time analysis and modern web interface. Built with a fully containerized, cost-effective tech stack.

## 🎯 **What It Does**

Monitor multiple blockchain networks in real-time:
- **Transaction monitoring** with real-time USD conversion  
- **Interactive dashboards** and analytics
- **Address tracking** and transaction history
- **Multi-blockchain support** (Bitcoin, Ethereum, Litecoin)
- **Modern web interface** with live updates

## 🏗️ **Key Features**

- ✅ **Multi-blockchain architecture** - Extensible design for any blockchain
- ✅ **Real-time monitoring** - Live transaction feeds and alerts
- ✅ **Cost-effective** - 60-85% cheaper than commercial APIs
- ✅ **Modern tech stack** - React + TypeScript + Node.js + PostgreSQL
- ✅ **Complete containerization** - Docker deployment with one command
- ✅ **Production monitoring** - Grafana dashboards and metrics

## � **Quick Start**

**Prerequisites:** Node.js 18+, Docker Desktop

### Option 1: PowerShell (Windows)
```powershell
# Local development with integrated terminal instructions
.\scripts\start.ps1 -Local

# Full infrastructure deployment options
.\scripts\start.ps1 -Environment dev -Services core
.\scripts\start.ps1 -Environment dev -Services core-infra  
.\scripts\start.ps1 -Clean -Environment dev -Services all
```

**PowerShell Features:**
- ✅ **Local Development:** `-Local` - Provides manual terminal setup instructions
- ✅ **Docker Services:** `-Services core|core-infra|bitcoin|ethereum|litecoin|all`
- ✅ **Environment Control:** `-Environment dev|uat|prd`
- ✅ **Clean Deployment:** `-Clean` - Removes all containers, images, volumes  
- ✅ **Force Rebuild:** `-Build` - Rebuilds Docker images from scratch
- ✅ **Node.js Backend:** `-NodeBackend` - Runs backend with Node.js instead of Docker

### Option 2: Shell Script (Cross-platform)
```bash
# Local development - starts both frontend & backend automatically
./scripts/start-dev.sh --local

# Full Docker deployment options
./scripts/start-dev.sh --environment dev --services core
./scripts/start-dev.sh --environment dev --services core-infra
./scripts/start-dev.sh --clean --environment dev --services all

# Windows batch launcher (auto-detects WSL/Git Bash)
.\scripts\start-dev.bat
```

**Shell Script Features:**
- ✅ **Local Development:** `--local` - Auto-starts frontend & backend 
- ✅ **Docker Services:** `--services core|core-infra|bitcoin|ethereum|litecoin|all`
- ✅ **Environment Control:** `--environment dev|uat|prd`  
- ✅ **Clean Deployment:** `--clean` - Removes all containers, images, volumes
- ✅ **Force Rebuild:** `--build` - Rebuilds Docker images from scratch
- ✅ **Cross-Platform:** Works on Windows (Git Bash/WSL), macOS, Linux

### 🤔 **Which Script Should I Use?**

| Scenario | Recommended | Command |
|----------|-------------|---------|
| **Windows + VS Code + PowerShell Terminal** | PowerShell | `.\scripts\start.ps1 -Local` |
| **Windows + VS Code + Git Bash Terminal** | Shell Script | `./scripts/start-dev.sh --local` |
| **Windows + WSL/Ubuntu** | Shell Script | `./scripts/start-dev.sh --local` |
| **macOS/Linux** | Shell Script | `./scripts/start-dev.sh --local` |
| **Quick Windows Setup** | Batch Launcher | `.\scripts\start-dev.bat` |
| **Docker Production Deploy** | Either | Both support full Docker deployment |

### 💡 **Quick Local Development**
The fastest way to get started:
```bash
# Automatic setup - starts both servers immediately  
./scripts/start-dev.sh --local    # Shell script (recommended)
# OR
.\scripts\start.ps1 -Local         # PowerShell (manual terminal setup)
```

## �📚 **Documentation**

| Component | Documentation | Description |
|-----------|---------------|-------------|
| 📋 **Requirements** | [docs/requirements.md](docs/requirements.md) | Technical specifications and system requirements |
| 🗓️ **Implementation** | [docs/implementation-plan.md](docs/implementation-plan.md) | Step-by-step deployment guide |
| 🗄️ **Database** | [docs/database.md](docs/database.md) | Schema design and data operations |
| ⚙️ **Backend** | [docs/backend.md](docs/backend.md) | API documentation and services |
| 🎨 **Frontend** | [docs/frontend.md](docs/frontend.md) | UI components and user interface |

## 🔧 **Prerequisites**

### **Required Software**
- **Docker Desktop** (latest version)
- **Node.js** (18+ for local development)
- **PowerShell** (5.1+ for deployment scripts)
- **Git** (for repository management)

### **System Requirements**

| Setup | CPU | RAM | Storage | Network |
|-------|-----|-----|---------|---------|
| **Development** | 4 cores | 8GB | 100GB SSD | 100Mbps |
| **Single Blockchain** | 4 cores | 16GB | 1TB SSD | 100Mbps |
| **Multi-Blockchain** | 8+ cores | 32GB+ | 2TB+ SSD | 1Gbps |

### **Blockchain Sync Times**
- **Bitcoin**: 2-7 days (500GB+ data)
- **Ethereum**: 1-3 days (1TB+ data)  
- **Litecoin**: 4-12 hours (50GB+ data)

## 🚀 **Quick Start**

### **1. Clone Repository**
```bash
git clone https://github.com/mehrdad-zade/blockchain-sniffer.git
cd blockchain-sniffer
```

### **2. Deploy with PowerShell Script**

#### **Development Environment (Infrastructure Only)**
```powershell
.\scripts\start.ps1 -Environment dev -Services core-infra
```

#### **Local Development (VS Code Terminals)**
```powershell
.\scripts\start.ps1 -Local
```

#### **Full Production Deployment**
```powershell
.\scripts\start.ps1 -Environment prd -Services all
```

#### **Specific Blockchain Setup**
```powershell
# Bitcoin only
.\scripts\start.ps1 -Environment dev -Services bitcoin

# Ethereum only  
.\scripts\start.ps1 -Environment dev -Services ethereum

# All blockchains
.\scripts\start.ps1 -Environment dev -Services all
```

### **3. Access Points**
- **Frontend Dashboard**: http://localhost:3000
- **Backend API**: http://localhost:3001/api
- **Grafana Monitoring**: http://localhost:3002 (admin/admin123)
- **Prometheus Metrics**: http://localhost:9090

## 📜 **Script Usage**

The `scripts/start.ps1` is your main deployment tool:

### **Parameters**
```powershell
.\scripts\start.ps1 [options]

-Environment <dev|uat|prd>    # Target environment
-Services <service-type>      # Services to deploy
-Local                        # Start in VS Code terminals  
-Clean                        # Clean deployment
-Build                        # Force rebuild containers
-Detached                     # Run in background
-Help                         # Show help information
```

### **Service Types**
- **`core-infra`** - PostgreSQL, Redis, Prometheus, Grafana
- **`core`** - Infrastructure + Backend API
- **`bitcoin`** - Core + Bitcoin node
- **`ethereum`** - Core + Ethereum node  
- **`litecoin`** - Core + Litecoin node
- **`all`** - All services and blockchains

### **Examples**
```powershell
# Quick local development
.\scripts\start.ps1 -Local

# Infrastructure for development
.\scripts\start.ps1 -Environment dev -Services core-infra

# Full production deployment
.\scripts\start.ps1 -Environment prd -Services all -Build

# Clean development setup
.\scripts\start.ps1 -Environment dev -Services core -Clean

# Background deployment
.\scripts\start.ps1 -Environment dev -Services bitcoin -Detached
```

## 💰 **Cost Analysis**

| Solution | Monthly Cost | Annual Savings |
|----------|--------------|----------------|
| **Commercial APIs** | $500-2000 | - |
| **Blockchain Sniffer** | $130-240 | **$4,400-20,000** |
| **Savings** | **60-85%** | ✅ **Significant ROI** |

## 🔍 **Troubleshooting**

### **Common Issues**

**Port Already in Use:**
```bash
# Kill processes on default ports
Get-Process | Where-Object {$_.ProcessName -like "*node*"} | Stop-Process -Force  # PowerShell
pkill -f "node"  # Git Bash/Linux
```

**Docker Issues:**
```bash
# Reset Docker environment
docker system prune -a --volumes  # Clean everything
docker-compose down --remove-orphans  # Clean compose setup
```

**Git Bash on Windows:**
```bash
# Set Git Bash as default in VS Code
# File → Preferences → Settings → Terminal › Integrated › Default Profile: Windows
# Select "Git Bash"
```

**Permission Issues (Linux/Mac):**
```bash
chmod +x scripts/start-dev.sh  # Make script executable
```

## 🤝 **Contributing**

1. Fork the repository
2. Create feature branch: `git checkout -b feature/enhancement`
3. Implement changes with tests
4. Update documentation
5. Submit pull request

## 📄 **License**

MIT License - Free for personal and commercial use

---

**Made with ❤️ for the blockchain community**

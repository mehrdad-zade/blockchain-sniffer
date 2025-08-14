#!/bin/bash
# Blockchain Sniffer - Development Script
# Cross-platform script with Docker and local development options

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
GRAY='\033[0;37m'
NC='\033[0m' # No Color

# Default values
ENVIRONMENT="dev"
SERVICES="core"
CLEAN=false
BUILD=false
LOCAL=false
HELP=false

# Helper functions
print_header() {
    echo -e "${MAGENTA}============================================================${NC}"
    echo -e "${MAGENTA} $1${NC}"
    echo -e "${MAGENTA}============================================================${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_info() {
    echo -e "${CYAN}$1${NC}"
}

show_docker_installation_instructions() {
    echo
    print_header "🐳 Docker Installation Instructions"
    
    # Detect OS
    if [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]] || [[ -n "$WINDIR" ]]; then
        # Windows
        print_info "📱 Windows Installation:"
        echo "   1. Download Docker Desktop from: https://docs.docker.com/desktop/install/windows-install/"
        echo "   2. Run the installer and follow the setup wizard"
        echo "   3. Restart your computer if prompted"
        echo "   4. Add Docker to PATH (usually done automatically):"
        echo "      - Default location: C:\Program Files\Docker\Docker
esources\bin"
        echo "   5. Verify installation: docker --version"
        echo
        print_info "🔧 Manual PATH Setup (if needed):"
        echo "   1. Open System Properties → Advanced → Environment Variables"
        echo "   2. Add to System PATH: C:\Program Files\Docker\Docker
esources\bin"
        echo "   3. Restart Git Bash or PowerShell"
        
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        print_info "🍎 macOS Installation:"
        echo "   1. Download Docker Desktop from: https://docs.docker.com/desktop/install/mac-install/"
        echo "   2. Drag Docker.app to Applications folder"
        echo "   3. Launch Docker Desktop from Applications"
        echo "   4. Docker should be automatically added to PATH"
        echo "   5. Verify installation: docker --version"
        echo
        print_info "🔧 Manual PATH Setup (if needed):"
        echo "   Add to ~/.zshrc or ~/.bash_profile:"
        echo "   export PATH="/Applications/Docker.app/Contents/Resources/bin:\$PATH""
        
    else
        # Linux
        print_info "🐧 Linux Installation:"
        echo "   1. Ubuntu/Debian:"
        echo "      sudo apt-get update && sudo apt-get install docker.io docker-compose"
        echo "   2. CentOS/RHEL:"
        echo "      sudo yum install docker docker-compose"
        echo "   3. Arch Linux:"
        echo "      sudo pacman -S docker docker-compose"
        echo "   4. Add user to docker group:"
        echo "      sudo usermod -aG docker \$USER"
        echo "   5. Start Docker service:"
        echo "      sudo systemctl start docker && sudo systemctl enable docker"
        echo "   6. Log out and back in, then verify: docker --version"
    fi
    echo
}

show_usage() {
    print_header "Blockchain Sniffer Development - Help"
    echo
    echo "USAGE:"
    echo "    ./scripts/start-dev.sh [OPTIONS]"
    echo
    echo "ENVIRONMENTS:"
    echo "    -e, --environment dev|uat|prd    Target environment (default: dev)"
    echo
    echo "ACTIONS:"
    echo "    -c, --clean                      Clean all Docker data before deployment"
    echo "    -b, --build                      Force rebuild of Docker images"
    echo "    -l, --local                      Start local development (no Docker)"
    echo "    -h, --help                       Show this help"
    echo
    echo "SERVICES:"
    echo "    -s, --services core              Start core services with backend in Docker"
    echo "    -s, --services core-infra        Start infrastructure only (DB, Redis, Monitoring)"
    echo "    -s, --services bitcoin           Start Bitcoin blockchain services"
    echo "    -s, --services ethereum          Start Ethereum blockchain services"
    echo "    -s, --services litecoin          Start Litecoin blockchain services"
    echo "    -s, --services all               Start all services"
    echo
    echo "EXAMPLES:"
    echo "    ./scripts/start-dev.sh --local"
    echo "    ./scripts/start-dev.sh --clean --environment dev"
    echo "    ./scripts/start-dev.sh --environment dev --services bitcoin --build"
    echo "    ./scripts/start-dev.sh --environment dev --services core-infra"
    echo
}

check_prerequisites() {
    print_info "🔍 Checking prerequisites..."
    
    # Check Node.js
    if ! command -v node &> /dev/null; then
        print_error "Node.js is not installed or not in PATH"
        echo "Please install Node.js 18+ from https://nodejs.org/"
        exit 1
    fi
    
    NODE_VERSION=$(node --version)
    print_success "Node.js: $NODE_VERSION"
    
    # Check Docker if not local mode
    if [ "$LOCAL" != true ]; then
        if ! command -v docker &> /dev/null; then
            print_error "Docker is not installed or not in PATH"
            show_docker_installation_instructions
            exit 1
        fi
        
        DOCKER_VERSION=$(docker --version)
        print_success "Docker: $DOCKER_VERSION"
        
        if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
            print_error "Docker Compose is not available"
            exit 1
        fi
        
        print_success "Docker Compose: Available"
    fi
}

start_local_development() {
    print_header "🚀 Local Development Environment"
    
    # Get script directory and project root
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
    BACKEND_PATH="$PROJECT_ROOT/backend"
    FRONTEND_PATH="$PROJECT_ROOT/frontend"
    
    # Setup backend dependencies
    if [ ! -d "$BACKEND_PATH/node_modules" ]; then
        print_info "📦 Installing backend dependencies..."
        cd "$BACKEND_PATH"
        if ! npm install; then
            print_error "Failed to install backend dependencies"
            exit 1
        fi
        cd "$PROJECT_ROOT"
    fi
    
    # Setup frontend dependencies  
    if [ ! -d "$FRONTEND_PATH/node_modules" ]; then
        print_info "📦 Installing frontend dependencies..."
        cd "$FRONTEND_PATH"
        if ! npm install; then
            print_error "Failed to install frontend dependencies"
            exit 1
        fi
        cd "$PROJECT_ROOT"
    fi
    
    print_success "Development environment ready!"
    echo
    
    print_header "🌐 Development URLs"
    print_success "  🎨 Frontend: http://localhost:3000"
    print_success "  ⚙️  Backend:  http://localhost:3001"
    print_success "  🏥 Health:   http://localhost:3001/health"
    echo
    print_info "💡 Both servers support hot reload"
    print_info "💡 Press Ctrl+C in each terminal to stop servers"
    echo
    
    # Start frontend in new terminal
    print_info "🚀 Starting frontend development server in new terminal..."
    
    # For Git Bash on Windows - use cmd to open new window
    print_info "🪟 Git Bash environment detected"
    if command -v cmd &> /dev/null; then
        # Convert to Windows path for cmd
        FRONTEND_WIN_PATH=$(cygpath -w "$FRONTEND_PATH")
        cmd //c "start cmd //k \"cd /d \"$FRONTEND_WIN_PATH\" && echo Frontend Development Server && npm start\""
        print_success "Frontend server starting in new command window!"
    else
        print_warning "Starting frontend in background"
        cd "$FRONTEND_PATH"
        nohup npm start > frontend.log 2>&1 &
        cd "$PROJECT_ROOT"
        print_info "Frontend log: $FRONTEND_PATH/frontend.log"
    fi
    
    sleep 2
    
    echo
    print_info "🔗 Now starting backend server in THIS terminal..."
    echo
    
    print_header "🔗 Backend Development Server"
    print_info "Location: $BACKEND_PATH"
    print_info "Command: npm run dev"
    print_success "URL: http://localhost:3001"
    echo
    
    # Start backend in current terminal
    cd "$BACKEND_PATH"
    exec npm run dev
}

clean_docker() {
    print_header "🧹 Cleaning Docker Environment"
    
    # Check if Docker is available
    if ! command -v docker &> /dev/null; then
        print_warning "Docker is not installed or not in PATH"
        
        # Provide OS-specific installation instructions
        show_docker_installation_instructions
        
        print_info "Skipping Docker cleanup - running in local mode only"
        return 0
    fi
    
    print_info "Stopping all containers..."
    docker stop $(docker ps -aq) 2>/dev/null || true
    
    print_info "Removing all containers..."
    docker rm $(docker ps -aq) 2>/dev/null || true
    
    print_info "Removing all images..."
    docker rmi $(docker images -q) 2>/dev/null || true
    
    print_info "Removing all volumes..."
    docker volume rm $(docker volume ls -q) 2>/dev/null || true
    
    print_info "Pruning system..."
    docker system prune -af --volumes
    
    print_success "Docker environment cleaned!"
}

start_docker_services() {
    print_header "🐳 Starting Docker Services"
    
    # Get script directory and project root
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
    INFRA_PATH="$PROJECT_ROOT/infra"
    DOCKER_COMPOSE_PATH="$INFRA_PATH/docker-compose.yml"
    
    if [ ! -f "$DOCKER_COMPOSE_PATH" ]; then
        print_error "Docker Compose file not found: $DOCKER_COMPOSE_PATH"
        exit 1
    fi
    
    cd "$INFRA_PATH"
    
    if [ "$BUILD" = true ]; then
        print_info "🔨 Building Docker images..."
        docker-compose build --no-cache
    fi
    
    print_info "🚀 Starting services: $SERVICES"
    case $SERVICES in
        "core")
            docker-compose up -d postgres redis backend
            ;;
        "core-infra")
            docker-compose up -d postgres redis prometheus grafana
            ;;
        "bitcoin")
            docker-compose up -d postgres redis bitcoin-node backend
            ;;
        "ethereum")
            docker-compose up -d postgres redis ethereum-node backend
            ;;
        "litecoin")
            docker-compose up -d postgres redis litecoin-node backend
            ;;
        "all")
            docker-compose up -d
            ;;
        *)
            print_error "Unknown service: $SERVICES"
            exit 1
            ;;
    esac
    
    print_success "Services started successfully!"
    
    # Show service URLs
    print_header "🌐 Service URLs"
    print_success "  🎨 Frontend: http://localhost:3000"
    print_success "  ⚙️  Backend:  http://localhost:3001"
    print_success "  🏥 Health:   http://localhost:3001/health"
    print_success "  📊 Grafana:  http://localhost:3001/grafana"
    print_success "  📈 Prometheus: http://localhost:9090"
    
    cd "$PROJECT_ROOT"
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -e|--environment)
            ENVIRONMENT="$2"
            shift 2
            ;;
        -s|--services)
            SERVICES="$2"
            shift 2
            ;;
        -c|--clean)
            CLEAN=true
            shift
            ;;
        -b|--build)
            BUILD=true
            shift
            ;;
        -l|--local)
            LOCAL=true
            shift
            ;;
        -h|--help)
            HELP=true
            shift
            ;;
        *)
            print_error "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
done

# Main execution
if [ "$HELP" = true ]; then
    show_usage
    exit 0
fi

print_header "Blockchain Sniffer Development"
print_info "🎯 Environment: $ENVIRONMENT"
print_info "🔧 Services: $SERVICES"

check_prerequisites

if [ "$CLEAN" = true ]; then
    clean_docker
fi

if [ "$LOCAL" = true ]; then
    start_local_development
else
    start_docker_services
fi

#!/usr/bin/env pwsh
# Blockchain Sniffer Unified Deployment Script
# Handles environment-specific deployments with Docker management

param(
    [Parameter()]
    [ValidateSet("dev", "uat", "prd")]
    [string]$Environment = "dev",
    
    [switch]$Clean,
    [switch]$Build,
    [switch]$Logs,
    [switch]$Status,
    [switch]$Stop,
    [switch]$Help,
    
    [Parameter()]
    [ValidateSet("bitcoin", "ethereum", "litecoin", "all", "core", "core-infra")]
    [string]$Services = "core",
    
    [switch]$Detached,
    [switch]$Follow,
    [switch]$VerboseOutput,
    [switch]$NodeBackend,
    [switch]$Local
)

# Script configuration
$ScriptName = "Blockchain Sniffer Deployment"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$InfraPath = Join-Path $ProjectRoot "infra"
$ConfigFile = Join-Path $InfraPath "env-config-$Environment.json"
$DockerComposePath = Join-Path $InfraPath "docker-compose.yml"

# Colors for output
$Colors = @{
    Success = [System.ConsoleColor]::Green
    Warning = [System.ConsoleColor]::Yellow
    Error = [System.ConsoleColor]::Red
    Info = [System.ConsoleColor]::Cyan
    Header = [System.ConsoleColor]::Magenta
}

function Write-ColorText {
    param([string]$Text, [System.ConsoleColor]$Color = [System.ConsoleColor]::White)
    Write-Host $Text -ForegroundColor $Color
}

function Write-Header {
    param([string]$Title)
    Write-Host ""
    Write-ColorText ("=" * 60) $Colors.Header
    Write-ColorText " $Title" $Colors.Header
    Write-ColorText ("=" * 60) $Colors.Header
}

function Show-Help {
    Write-Header "$ScriptName - Help"
    Write-Host @"
USAGE:
    .\start.ps1 [OPTIONS]

ENVIRONMENTS:
    -Environment dev|uat|prd    Target environment (default: dev)

ACTIONS:
    -Clean                      Clean all Docker data before deployment
    -Build                      Force rebuild of Docker images
    -Logs                       Show service logs
    -Status                     Show service status
    -Stop                       Stop all services
    -Help                       Show this help

SERVICES:
    -Services core              Start core services with backend in Docker
    -Services core-infra        Start infrastructure only (DB, Redis, Monitoring)
    -Services bitcoin           Start Bitcoin blockchain services
    -Services ethereum          Start Ethereum blockchain services  
    -Services litecoin          Start Litecoin blockchain services
    -Services all               Start all services

OPTIONS:
    -Detached                   Force run in background
    -Follow                     Follow logs in real-time (implies foreground)
    -VerboseOutput              Enable verbose output
    -NodeBackend                Start backend with Node.js instead of Docker (core services only)
    -Local                      Start local development environment with integrated terminal instructions

EXAMPLES:
    .\start.ps1 -Environment dev -Clean
    .\start.ps1 -Environment dev -Services bitcoin -Build
    .\start.ps1 -Environment dev -Services core -NodeBackend
    .\start.ps1 -Environment dev -Services core-infra
    .\start.ps1 -Local                          # Quick local development
    .\start.ps1 -Environment uat -Services all -Clean -VerboseOutput
    .\start.ps1 -Environment dev -Logs -Follow
    .\start.ps1 -Environment dev -Status
    .\start.ps1 -Stop

"@
    exit 0
}

function Test-Prerequisites {
    Write-ColorText "🔍 Checking prerequisites..." $Colors.Info
    
    # Common Docker installation paths
    $dockerPaths = @(
        "docker.exe",  # In PATH
        "C:\Program Files\Docker\Docker\resources\bin\docker.exe",  # Docker Desktop
        "$env:ProgramFiles\Docker\Docker\resources\bin\docker.exe"
    )
    
    $script:dockerCmd = $null
    
    # Check Docker
    foreach ($dockerPath in $dockerPaths) {
        try {
            $dockerVersion = & $dockerPath --version 2>$null
            if ($LASTEXITCODE -eq 0) {
                $script:dockerCmd = $dockerPath
                Write-ColorText "✅ Docker: $dockerVersion" $Colors.Success
                break
            }
        }
        catch {
            # Continue to next path
        }
    }
    
    if (-not $script:dockerCmd) {
        Write-ColorText "❌ Docker is not installed or not accessible" $Colors.Error
        Write-ColorText "💡 Please install Docker Desktop and try again" $Colors.Warning
        exit 1
    }
    
    # Check if Docker daemon is running by testing a simple command
    try {
        & $script:dockerCmd info 2>$null | Out-Null
        if ($LASTEXITCODE -ne 0) {
            throw "Docker daemon not running"
        }
    }
    catch {
        Write-ColorText "⚠️  Docker daemon is not running" $Colors.Warning
        
        # Try to start Docker Desktop
        $dockerDesktopPaths = @(
            "C:\Program Files\Docker\Docker\Docker Desktop.exe",
            "$env:ProgramFiles\Docker\Docker\Docker Desktop.exe",
            "$env:LOCALAPPDATA\Programs\Docker\Docker\Docker Desktop.exe"
        )
        
        $dockerDesktopFound = $false
        foreach ($desktopPath in $dockerDesktopPaths) {
            if (Test-Path $desktopPath) {
                Write-ColorText "🚀 Starting Docker Desktop..." $Colors.Info
                Start-Process -FilePath $desktopPath -WindowStyle Hidden
                $dockerDesktopFound = $true
                break
            }
        }
        
        if (-not $dockerDesktopFound) {
            Write-ColorText "❌ Docker Desktop not found. Please start Docker manually." $Colors.Error
            exit 1
        }
        
        # Wait for Docker daemon to start (with timeout)
        Write-ColorText "⏳ Waiting for Docker daemon to start (timeout: 60 seconds)..." $Colors.Info
        $timeout = 60
        $elapsed = 0
        $interval = 2
        
        while ($elapsed -lt $timeout) {
            Start-Sleep $interval
            $elapsed += $interval
            
            try {
                & $script:dockerCmd info 2>$null | Out-Null
                if ($LASTEXITCODE -eq 0) {
                    Write-ColorText "✅ Docker daemon is now running!" $Colors.Success
                    break
                }
            }
            catch { }
            
            # Show progress dots
            if ($elapsed % 10 -eq 0) {
                Write-ColorText "   Still waiting... ($elapsed/$timeout seconds)" $Colors.Info
            }
        }
        
        # Final check
        try {
            & $script:dockerCmd info 2>$null | Out-Null
            if ($LASTEXITCODE -ne 0) {
                throw "Docker daemon still not running"
            }
        }
        catch {
            Write-ColorText "❌ Docker daemon failed to start within $timeout seconds" $Colors.Error
            Write-ColorText "💡 Please start Docker Desktop manually and try again" $Colors.Warning
            exit 1
        }
    }
    
    # Check Docker Compose (modern Docker includes compose as subcommand)
    try {
        $composeVersion = & $script:dockerCmd compose version 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-ColorText "✅ Docker Compose: $composeVersion" $Colors.Success
        } else {
            # Try standalone docker-compose
            $composeVersion = docker-compose --version 2>$null
            if ($LASTEXITCODE -ne 0) { throw "Docker Compose not found" }
            Write-ColorText "✅ Docker Compose: $composeVersion" $Colors.Success
        }
    }
    catch {
        Write-ColorText "❌ Docker Compose is not installed or not accessible" $Colors.Error
        Write-ColorText "💡 Docker Compose should be included with Docker Desktop" $Colors.Warning
        exit 1
    }
    
    # Check configuration file
    if (!(Test-Path $ConfigFile)) {
        Write-ColorText "❌ Configuration file not found: $ConfigFile" $Colors.Error
        Write-ColorText "💡 Available configs:" $Colors.Warning
        Get-ChildItem -Path $InfraPath -Filter "env-config-*.json" | ForEach-Object {
            Write-ColorText "   - $($_.Name)" $Colors.Warning
        }
        exit 1
    }
    Write-ColorText "✅ Configuration: $ConfigFile" $Colors.Success
    
    # Check Docker Compose file
    if (!(Test-Path $DockerComposePath)) {
        Write-ColorText "❌ Docker Compose file not found: $DockerComposePath" $Colors.Error
        exit 1
    }
    Write-ColorText "✅ Docker Compose: $DockerComposePath" $Colors.Success
}

function Read-EnvironmentConfig {
    try {
        $config = Get-Content $ConfigFile -Raw | ConvertFrom-Json
        Write-ColorText "✅ Loaded $Environment environment configuration" $Colors.Success
        
        if ($VerboseOutput) {
            Write-ColorText "📋 Environment Details:" $Colors.Info
            Write-ColorText "   Project: $($config.docker.project_name)" $Colors.Info
            Write-ColorText "   Network: $($config.docker.network_name)" $Colors.Info
            Write-ColorText "   Database: $($config.database.postgres.database)" $Colors.Info
        }
        
        return $config
    }
    catch {
        Write-ColorText "❌ Failed to read configuration file: $($_.Exception.Message)" $Colors.Error
        exit 1
    }
}

function Set-EnvironmentVariables {
    param($Config)
    
    Write-ColorText "🔧 Setting environment variables..." $Colors.Info
    
    # Docker configuration
    $env:PROJECT_NAME = $Config.docker.project_name
    $env:ENVIRONMENT = $Config.environment
    $env:NETWORK_NAME = $Config.docker.network_name
    
    # Database configuration  
    $env:POSTGRES_DB = $Config.database.postgres.database
    $env:POSTGRES_USER = $Config.database.postgres.username
    $env:POSTGRES_PASSWORD = $Config.database.postgres.password
    $env:POSTGRES_HOST = $Config.database.postgres.host
    $env:POSTGRES_PORT = $Config.database.postgres.port
    
    # Redis configuration
    $env:REDIS_HOST = $Config.database.redis.host
    $env:REDIS_PORT = $Config.database.redis.port
    $env:REDIS_PASSWORD = $Config.database.redis.password
    
    # API configuration
    $env:BACKEND_PORT = $Config.api.backend.port
    $env:FRONTEND_PORT = $Config.frontend.port
    
    # Monitoring
    $env:GRAFANA_PORT = $Config.monitoring.grafana.port
    $env:GRAFANA_ADMIN_PASSWORD = $Config.monitoring.grafana.admin_password
    $env:PROMETHEUS_PORT = $Config.monitoring.prometheus.port
    
    # Resource Limits
    $env:POSTGRES_MEMORY_LIMIT = $Config.resources.postgres.memory
    $env:POSTGRES_CPU_LIMIT = $Config.resources.postgres.cpus
    $env:REDIS_MEMORY_LIMIT = $Config.resources.redis.memory
    $env:REDIS_CPU_LIMIT = $Config.resources.redis.cpus
    
    if ($VerboseOutput) {
        Write-ColorText "   PROJECT_NAME: $env:PROJECT_NAME" $Colors.Info
        Write-ColorText "   POSTGRES_DB: $env:POSTGRES_DB" $Colors.Info
        Write-ColorText "   BACKEND_PORT: $env:BACKEND_PORT" $Colors.Info
        Write-ColorText "   POSTGRES_MEMORY_LIMIT: $env:POSTGRES_MEMORY_LIMIT" $Colors.Info
    }
}

function Invoke-DockerClean {
    if (!$Clean) { return }
    
    Write-Header "🧹 Docker Cleanup"
    Write-ColorText "⚠️  This will remove ALL Docker data for this project!" $Colors.Warning
    
    $timeout = 30
    
    # Stop and remove containers for this project with timeout
    Write-ColorText "🛑 Stopping containers (timeout: $timeout seconds)..." $Colors.Info
    try {
        $stopJob = Start-Job -ScriptBlock {
            param($dockerCmd, $DockerComposePath, $ProjectName)
            & $dockerCmd compose -f $DockerComposePath -p $ProjectName down --remove-orphans --timeout 10 2>$null
        } -ArgumentList $script:dockerCmd, $DockerComposePath, $env:PROJECT_NAME
        
        if (Wait-Job $stopJob -Timeout $timeout) {
            Receive-Job $stopJob | Out-Null
            Write-ColorText "✅ Containers stopped" $Colors.Success
        } else {
            Write-ColorText "⚠️  Stop operation timed out, forcing removal..." $Colors.Warning
            Stop-Job $stopJob
            
            # Force remove containers
            $containers = & $script:dockerCmd ps -aq --filter "name=$env:PROJECT_NAME" 2>$null
            if ($containers) {
                & $script:dockerCmd rm -f $containers 2>$null | Out-Null
                Write-ColorText "✅ Containers force-removed" $Colors.Success
            }
        }
        Remove-Job $stopJob -ErrorAction SilentlyContinue
    }
    catch {
        Write-ColorText "⚠️  Error during container stop: $($_.Exception.Message)" $Colors.Warning
    }
    
    # Remove volumes for this project
    Write-ColorText "💾 Removing volumes..." $Colors.Info
    try {
        $volumes = & $script:dockerCmd volume ls -q --filter "name=$env:PROJECT_NAME*" 2>$null
        if ($volumes) {
            foreach ($volume in $volumes) {
                & $script:dockerCmd volume rm $volume -f 2>$null | Out-Null
                if ($LASTEXITCODE -eq 0) {
                    Write-ColorText "   Removed volume: $volume" $Colors.Success
                }
            }
        } else {
            Write-ColorText "   No volumes found for project" $Colors.Info
        }
    }
    catch {
        Write-ColorText "⚠️  Error removing volumes: $($_.Exception.Message)" $Colors.Warning
    }
    
    # Remove networks for this project
    Write-ColorText "🌐 Removing networks..." $Colors.Info
    try {
        $networks = & $script:dockerCmd network ls -q --filter "name=$env:NETWORK_NAME" 2>$null
        if ($networks) {
            foreach ($network in $networks) {
                & $script:dockerCmd network rm $network 2>$null | Out-Null
                if ($LASTEXITCODE -eq 0) {
                    Write-ColorText "   Removed network: $network" $Colors.Success
                }
            }
        } else {
            Write-ColorText "   No networks found for project" $Colors.Info
        }
    }
    catch {
        Write-ColorText "⚠️  Error removing networks: $($_.Exception.Message)" $Colors.Warning
    }
    
    # Remove images for this project (if requested)
    if ($Build) {
        Write-ColorText "🖼️ Removing images..." $Colors.Info
        try {
            $images = & $script:dockerCmd images --filter "reference=*blockchain-sniffer*" -q 2>$null
            if ($images) {
                foreach ($image in $images) {
                    & $script:dockerCmd rmi $image -f 2>$null | Out-Null
                    if ($LASTEXITCODE -eq 0) {
                        Write-ColorText "   Removed image: $image" $Colors.Success
                    }
                }
            } else {
                Write-ColorText "   No project images found" $Colors.Info
            }
        }
        catch {
            Write-ColorText "⚠️  Error removing images: $($_.Exception.Message)" $Colors.Warning
        }
    }
    
    # Quick system prune (with timeout)
    Write-ColorText "🗑️ Pruning unused resources..." $Colors.Info
    try {
        $pruneJob = Start-Job -ScriptBlock {
            param($dockerCmd)
            & $dockerCmd system prune -f 2>$null
        } -ArgumentList $script:dockerCmd
        
        if (Wait-Job $pruneJob -Timeout 15) {
            Receive-Job $pruneJob | Out-Null
            Write-ColorText "✅ System pruned" $Colors.Success
        } else {
            Write-ColorText "⚠️  Prune operation timed out" $Colors.Warning
            Stop-Job $pruneJob
        }
        Remove-Job $pruneJob -ErrorAction SilentlyContinue
    }
    catch {
        Write-ColorText "⚠️  Error during system prune: $($_.Exception.Message)" $Colors.Warning
    }
    
    Write-ColorText "✅ Docker cleanup completed" $Colors.Success
}

function Get-DockerComposeServices {
    param([string]$ServiceType)
    
    switch ($ServiceType) {
        "core" { return @("postgres", "redis", "backend", "prometheus", "grafana") }
        "core-infra" { return @("postgres", "redis", "prometheus", "grafana") }
        "bitcoin" { return @("postgres", "redis", "bitcoin-node", "backend", "frontend") }
        "ethereum" { return @("postgres", "redis", "ethereum-node", "backend", "frontend") }
        "litecoin" { return @("postgres", "redis", "litecoin-node", "backend", "frontend") }
        "all" { return @() } # Empty array means all services
        default { return @("postgres", "redis", "backend", "prometheus", "grafana") }
    }
}

function Test-DockerImages {
    param($ServiceType)
    
    # Define required images for each service type (matching docker-compose.yml exactly)
    $imageMap = @{
        "core" = @("postgres:15-alpine", "redis:7-alpine", "prom/prometheus:v2.45.0", "grafana/grafana:10.0.0")
        "blockchain" = @("postgres:15-alpine", "redis:7-alpine", "bitcoind/bitcoin:26.0", "ethereum/client-go:v1.13.0", "uphold/litecoin-core:0.21")
        "monitoring" = @("prom/prometheus:v2.45.0", "grafana/grafana:10.0.0", "prom/node-exporter:v1.6.0") 
        "all" = @("postgres:15-alpine", "redis:7-alpine", "prom/prometheus:v2.45.0", "grafana/grafana:10.0.0", "bitcoind/bitcoin:26.0", "ethereum/client-go:v1.13.0", "uphold/litecoin-core:0.21", "prom/node-exporter:v1.6.0")
    }
    
    $requiredImages = $imageMap[$ServiceType.ToLower()]
    if (-not $requiredImages) {
        $requiredImages = $imageMap["core"]  # default
    }
    
    $missingImages = @()
    
    Write-ColorText "🔍 Checking required Docker images..." $Colors.Info
    foreach ($image in $requiredImages) {
        try {
            & $script:dockerCmd images --format "{{.Repository}}:{{.Tag}}" | Where-Object { $_ -eq $image } | Out-Null
            if ($LASTEXITCODE -eq 0) {
                $existsLocally = & $script:dockerCmd images --format "{{.Repository}}:{{.Tag}}" | Where-Object { $_ -eq $image }
                if ($existsLocally) {
                    Write-ColorText "   ✅ $image" $Colors.Success
                } else {
                    Write-ColorText "   ❌ $image (missing)" $Colors.Warning
                    $missingImages += $image
                }
            } else {
                Write-ColorText "   ❌ $image (missing)" $Colors.Warning
                $missingImages += $image
            }
        }
        catch {
            Write-ColorText "   ❌ $image (missing)" $Colors.Warning
            $missingImages += $image
        }
    }
    
    if ($missingImages.Count -gt 0) {
        Write-ColorText "📥 Pulling missing images..." $Colors.Info
        foreach ($image in $missingImages) {
            Write-ColorText "   🔄 Pulling $image..." $Colors.Info
            try {
                & $script:dockerCmd pull $image 2>$null | Out-Null
                if ($LASTEXITCODE -eq 0) {
                    Write-ColorText "   ✅ $image pulled successfully" $Colors.Success
                } else {
                    Write-ColorText "   ⚠️  Failed to pull $image (will attempt during startup)" $Colors.Warning
                }
            }
            catch {
                Write-ColorText "   ⚠️  Failed to pull $image (will attempt during startup)" $Colors.Warning
            }
        }
    } else {
        Write-ColorText "✅ All required images are available locally" $Colors.Success
    }
}

function Test-BuildImages {
    param($ServiceType)
    
    # Pull base images needed for building services (to avoid credential issues)
    $buildImages = @()
    
    $services = Get-DockerComposeServices -ServiceType $ServiceType
    if ($services -contains "backend" -or $services -contains "frontend") {
        $buildImages += "node:18-alpine"
    }
    
    if ($buildImages.Count -gt 0) {
        Write-ColorText "🔧 Checking build base images..." $Colors.Info
        foreach ($image in $buildImages) {
            try {
                $imageExists = & $script:dockerCmd images --format "table {{.Repository}}:{{.Tag}}" --filter "reference=$image" 2>$null
                if (-not $imageExists -or $imageExists.Trim() -eq "") {
                    Write-ColorText "   🔄 Pulling build image $image..." $Colors.Info
                    & $script:dockerCmd pull $image 2>$null | Out-Null
                    if ($LASTEXITCODE -eq 0) {
                        Write-ColorText "   ✅ $image pulled successfully" $Colors.Success
                    } else {
                        Write-ColorText "   ⚠️  Failed to pull $image" $Colors.Warning
                    }
                } else {
                    Write-ColorText "   ✅ $image already available" $Colors.Success
                }
            }
            catch {
                Write-ColorText "   ⚠️  Failed to check/pull $image" $Colors.Warning
            }
        }
    }
}

function Start-Services {
    param($Config)
    
    Write-Header "🚀 Starting Services"
    
    # Check and pull required images
    Test-DockerImages -ServiceType $Services
    
    # Pull base images needed for building
    Test-BuildImages -ServiceType $Services
    
    $servicesToStart = Get-DockerComposeServices -ServiceType $Services
    $composeArgs = @("compose", "-f", $DockerComposePath, "-p", $env:PROJECT_NAME)
    
    if ($Build) {
        $composeArgs += @("up", "--build")
    } else {
        # Since we pre-checked images, don't pull them again
        $composeArgs += @("up", "--pull", "never")
    }
    
    # Default to detached mode unless explicitly showing logs
    if ($Detached -or (!$Follow -and !$Logs)) {
        $composeArgs += "-d"
    }
    
    if ($servicesToStart.Count -gt 0) {
        $composeArgs += $servicesToStart
        Write-ColorText "🎯 Starting services: $($servicesToStart -join ', ')" $Colors.Info
    } else {
        Write-ColorText "🎯 Starting all services" $Colors.Info
    }
    
    if ($VerboseOutput) {
        Write-ColorText "🔧 Docker Command: $script:dockerCmd $($composeArgs -join ' ')" $Colors.Info
    }
    
    & $script:dockerCmd @composeArgs
    
    if ($LASTEXITCODE -eq 0) {
        Write-ColorText "✅ Services started successfully" $Colors.Success
        Show-AccessPoints -Config $Config
    } else {
        Write-ColorText "❌ Failed to start services" $Colors.Error
        exit 1
    }
}

function Show-AccessPoints {
    param($Config)
    
    Start-Sleep 2
    Write-Header "🌐 Access Points"
    
    $frontendUrl = "http://localhost:$($Config.frontend.port)"
    $backendUrl = "http://localhost:$($Config.api.backend.port)"
    $grafanaUrl = "http://localhost:$($Config.monitoring.grafana.port)"
    $prometheusUrl = "http://localhost:$($Config.monitoring.prometheus.port)"
    
    Write-ColorText "🎨 Frontend Dashboard: $frontendUrl" $Colors.Success
    Write-ColorText "⚙️  Backend API: $backendUrl/api" $Colors.Success
    Write-ColorText "📊 Grafana Monitoring: $grafanaUrl (admin/$($Config.monitoring.grafana.admin_password))" $Colors.Success
    Write-ColorText "📈 Prometheus Metrics: $prometheusUrl" $Colors.Success
    
    Write-Host ""
    Write-ColorText "💡 Tip: Use '.\start.ps1 -Status' to check service health" $Colors.Info
}

function Show-Logs {
    Write-Header "📋 Service Logs"
    
    $composeArgs = @("compose", "-f", $DockerComposePath, "-p", $env:PROJECT_NAME, "logs")
    
    if ($Follow) {
        $composeArgs += "-f"
    }
    
    $servicesToShow = Get-DockerComposeServices -ServiceType $Services
    if ($servicesToShow.Count -gt 0) {
        $composeArgs += $servicesToShow
    }
    
    & $script:dockerCmd @composeArgs
}

function Show-Status {
    Write-Header "📊 Service Status"
    
    Write-ColorText "⏱️ Checking service status (timeout: 30 seconds)..." $Colors.Info
    
    try {
        & $script:dockerCmd compose -f $DockerComposePath -p $env:PROJECT_NAME ps
        
        if ($VerboseOutput) {
            Write-Host ""
            Write-ColorText "📈 Resource Usage:" $Colors.Info
            $containerIds = & $script:dockerCmd compose -f $DockerComposePath -p $env:PROJECT_NAME ps -q
            if ($containerIds) {
                & $script:dockerCmd stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}" $containerIds
            }
        }
    }
    catch {
        Write-ColorText "❌ Failed to get service status: $($_.Exception.Message)" $Colors.Error
    }
}

function Stop-Services {
    Write-Header "🛑 Stopping Services"
    
    & $script:dockerCmd compose -f $DockerComposePath -p $env:PROJECT_NAME down --remove-orphans
    
    if ($LASTEXITCODE -eq 0) {
        Write-ColorText "✅ Services stopped successfully" $Colors.Success
    } else {
        Write-ColorText "❌ Failed to stop services" $Colors.Error
        exit 1
    }
}

# Main execution
function Main {
    if ($Help) { Show-Help }
    
    Write-Header "$ScriptName"
    Write-ColorText "🎯 Environment: $Environment" $Colors.Info
    Write-ColorText "🔧 Services: $Services" $Colors.Info
    
    Test-Prerequisites
    $config = Read-EnvironmentConfig
    Set-EnvironmentVariables -Config $config
    
    # Change to infra directory for docker-compose
    Push-Location $InfraPath
    
    try {
        if ($Stop) {
            Stop-Services
        }
        elseif ($Status) {
            Show-Status
        }
        elseif ($Logs) {
            Show-Logs
        }
        elseif ($Local) {
            # Start local development without Docker
            Pop-Location  # Go back to project root
            Start-LocalDevelopment
            return  # Exit after starting local development
        }
        elseif ($NodeBackend) {
            # Start infrastructure first, then backend in Node.js mode
            if ($Services -eq "core") {
                $script:Services = "core-infra"  # Override to start without backend container
                Invoke-DockerClean
                Start-Services -Config $config
                
                # Pop back to project root for backend startup
                Pop-Location
                Write-ColorText "" $Colors.Info
                Start-BackendNode
                return  # Exit after backend starts (it's blocking)
            } else {
                Write-ColorText "❌ NodeBackend option is only available with 'core' services" $Colors.Error
                exit 1
            }
        }
        else {
            Invoke-DockerClean
            Start-Services -Config $config
        }
    }
    finally {
        Pop-Location
    }
}

function Start-BackendNode {
    Write-ColorText "🚀 Starting Backend in Node.js mode..." $Colors.Info
    
    $backendPath = Join-Path $ProjectRoot "backend"
    Push-Location -Path $backendPath
    try {
        # Check if Node.js is available
        $nodeVersion = node --version 2>$null
        if ($LASTEXITCODE -ne 0) {
            Write-ColorText "❌ Node.js is not installed or not in PATH" $Colors.Error
            return $false
        }
        
        Write-ColorText "✅ Node.js: $nodeVersion" $Colors.Success
        
        # Check if dependencies are installed
        if (-not (Test-Path "node_modules")) {
            Write-ColorText "📦 Installing dependencies..." $Colors.Info
            npm install
            if ($LASTEXITCODE -ne 0) {
                Write-ColorText "❌ Failed to install dependencies" $Colors.Error
                return $false
            }
        }
        
        Write-ColorText "🏃 Starting backend server..." $Colors.Info
        Write-ColorText "💡 Backend will be available at http://localhost:3001" $Colors.Warning
        Write-ColorText "💡 Press Ctrl+C to stop the server" $Colors.Warning
        
        # Start the backend in development mode
        npm run dev
        
    }
    finally {
        Pop-Location
    }
    
    return $true
}

function Start-LocalDevelopment {
    Write-Header "🚀 Starting Local Development Environment"
    
    # Check prerequisites
    $nodeVersion = node --version 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-ColorText "❌ Node.js is not installed or not in PATH" $Colors.Error
        return $false
    }
    Write-ColorText "✅ Node.js: $nodeVersion" $Colors.Success
    
    # Check VS Code
    $codeVersion = code --version 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-ColorText "⚠️  VS Code CLI not found. Terminals will open in PowerShell instead." $Colors.Warning
        $useVSCode = $false
    } else {
        Write-ColorText "✅ VS Code: Available" $Colors.Success
        $useVSCode = $true
    }
    
    Write-ColorText "🔧 Setting up local development servers..." $Colors.Info
    
    # Backend setup
    $backendPath = Join-Path $ProjectRoot "backend"
    if (-not (Test-Path (Join-Path $backendPath "node_modules"))) {
        Write-ColorText "📦 Installing backend dependencies..." $Colors.Info
        Push-Location -Path $backendPath
        try {
            npm install
            if ($LASTEXITCODE -ne 0) {
                Write-ColorText "❌ Failed to install backend dependencies" $Colors.Error
                return $false
            }
        }
        finally {
            Pop-Location
        }
    }
    
    # Frontend setup
    $frontendPath = Join-Path $ProjectRoot "frontend"
    if (-not (Test-Path (Join-Path $frontendPath "node_modules"))) {
        Write-ColorText "📦 Installing frontend dependencies..." $Colors.Info
        Push-Location -Path $frontendPath
        try {
            npm install
            if ($LASTEXITCODE -ne 0) {
                Write-ColorText "❌ Failed to install frontend dependencies" $Colors.Error
                return $false
            }
        }
        finally {
            Pop-Location
        }
    }
    
    Write-ColorText "✅ Development environment ready!" $Colors.Success
    Write-ColorText "" $Colors.Info
    
    # Provide clear instructions for integrated terminal usage  
    Write-ColorText "📋 INTEGRATED TERMINAL SETUP:" $Colors.Header
    Write-ColorText "===============================" $Colors.Header
    Write-ColorText "" $Colors.Info
    Write-ColorText "🎯 RECOMMENDED: Split Terminal Approach" $Colors.Warning
    Write-ColorText "  1. Terminal → Split Terminal (or Ctrl+Shift+5)" $Colors.Info
    Write-ColorText "  2. Left side - Backend:" $Colors.Info
    Write-ColorText "     cd backend && npm run dev" $Colors.Success
    Write-ColorText "  3. Right side - Frontend:" $Colors.Info  
    Write-ColorText "     cd frontend && npm start" $Colors.Success
    Write-ColorText "" $Colors.Info
    Write-ColorText "🎯 ALTERNATIVE: Separate Terminals" $Colors.Warning
    Write-ColorText "  1. Current terminal - Backend:" $Colors.Info
    Write-ColorText "     cd backend && npm run dev" $Colors.Success
    Write-ColorText "  2. New terminal (Ctrl+Shift+`) - Frontend:" $Colors.Info
    Write-ColorText "     cd frontend && npm start" $Colors.Success
    Write-ColorText "" $Colors.Info
    
    Write-ColorText "🌐 Development URLs:" $Colors.Header
    Write-ColorText "  🎨 Frontend: http://localhost:3000" $Colors.Success
    Write-ColorText "  ⚙️  Backend:  http://localhost:3001" $Colors.Success  
    Write-ColorText "  🏥 Health:   http://localhost:3001/health" $Colors.Success
    Write-ColorText "" $Colors.Info
    Write-ColorText "💡 Both servers support hot reload" $Colors.Warning
    Write-ColorText "💡 Press Ctrl+C in each terminal to stop servers" $Colors.Warning
    
    # Automatically start both servers
    Write-ColorText "" $Colors.Info
    Write-ColorText "🚀 Starting both development servers automatically..." $Colors.Header
    Write-ColorText "" $Colors.Info
    
    # Start backend in current terminal with frontend info
    Write-ColorText "🔗 Starting Backend Development Server" $Colors.Header
    Write-ColorText "====================================" $Colors.Header
    Write-ColorText "Location: $backendPath" $Colors.Info
    Write-ColorText "Command: npm run dev" $Colors.Info
    Write-ColorText "URL: http://localhost:3001" $Colors.Success
    Write-ColorText "" $Colors.Info
    
    # Start frontend server in a separate PowerShell terminal
    Write-ColorText "🎨 Starting Frontend Development Server in new terminal..." $Colors.Info
    $frontendScript = @"
Write-Host '🎨 Frontend Development Server' -ForegroundColor Magenta
Write-Host '===============================' -ForegroundColor Gray
Set-Location '$frontendPath'
Write-Host 'Location: $frontendPath' -ForegroundColor Gray
Write-Host 'Command: npm start' -ForegroundColor Yellow
Write-Host 'URL: http://localhost:3000' -ForegroundColor Green
Write-Host '' -ForegroundColor White
npm start
"@
    
    # Launch frontend in new terminal
    Start-Process -FilePath "pwsh" -ArgumentList "-NoExit", "-Command", $frontendScript -WindowStyle Normal
    
    Write-ColorText "✅ Frontend server starting in separate terminal!" $Colors.Success
    Write-ColorText "" $Colors.Info
    Write-ColorText "🔗 Now starting backend server in THIS terminal..." $Colors.Info
    Write-ColorText "" $Colors.Info
    
    # Start backend in current terminal
    Set-Location $backendPath
    npm run dev
    
    if ($inVSCodeTerminal -or $useVSCode) {
        Write-ColorText "� Detected VS Code environment - using integrated terminals" $Colors.Success
        
        # Method 1: Try VS Code command palette approach
        Write-ColorText "🔗 Setting up backend server terminal..." $Colors.Info
        $backendCmd = "cd /d `"$backendPath`" && npm run dev"
        
        try {
            # Create a new terminal with a specific name
            code --new-window=false --command="workbench.action.terminal.new" --args='{"name": "Backend Server"}'
            Start-Sleep -Milliseconds 500
            
            # Send the command to the terminal
            $encodedCmd = [System.Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes("cd `"$backendPath`"`rnpm run dev`r"))
            code --command="workbench.action.terminal.sendSequence" --args="{`"text`": `"$backendCmd`n`"}"
            
            Start-Sleep -Seconds 1
            
            Write-ColorText "🎨 Setting up frontend server terminal..." $Colors.Info
            $frontendCmd = "cd /d `"$frontendPath`" && npm start"
            
            # Create another terminal
            code --command="workbench.action.terminal.new" --args='{"name": "Frontend Server"}'
            Start-Sleep -Milliseconds 500
            
            # Send the frontend command
            code --command="workbench.action.terminal.sendSequence" --args="{`"text`": `"$frontendCmd`n`"}"
            
            Write-ColorText "✅ Integrated terminals created! Check Terminal panel in VS Code" $Colors.Success
        }
        catch {
            Write-ColorText "⚠️  VS Code command failed, falling back to manual approach..." $Colors.Warning
            
            # Fallback: Give user manual commands
            Write-ColorText "🔧 Please manually create terminals in VS Code and run:" $Colors.Info
            Write-ColorText "Terminal 1 (Backend): cd `"$backendPath`" && npm run dev" $Colors.Warning  
            Write-ColorText "Terminal 2 (Frontend): cd `"$frontendPath`" && npm start" $Colors.Warning
        }
    } else {
        # Fallback to PowerShell terminals
        Write-ColorText "🔗 Starting backend server..." $Colors.Info
        Start-Process -FilePath "powershell" -ArgumentList "-NoExit", "-Command", "cd `"$backendPath`"; npm run dev"
        
        Start-Sleep -Seconds 2
        
        Write-ColorText "🎨 Starting frontend server..." $Colors.Info
        Start-Process -FilePath "powershell" -ArgumentList "-NoExit", "-Command", "cd `"$frontendPath`"; npm start"
        
        Write-ColorText "✅ Development servers started in separate PowerShell windows!" $Colors.Success
    }
    
    Write-ColorText "" $Colors.Info
    Write-ColorText "============================================================" $Colors.Header
    Write-ColorText " 🌐 Local Development URLs" $Colors.Header
    Write-ColorText "============================================================" $Colors.Header
    Write-ColorText "🎨 Frontend Dashboard: http://localhost:3000" $Colors.Info
    Write-ColorText "⚙️  Backend API: http://localhost:3001" $Colors.Info
    Write-ColorText "🏥 Health Check: http://localhost:3001/health" $Colors.Info
    Write-ColorText "📡 API Endpoints: http://localhost:3001/api/*" $Colors.Info
    Write-ColorText "" $Colors.Info
    Write-ColorText "💡 Tip: Both servers support hot reload for development" $Colors.Warning
    Write-ColorText "💡 Tip: Press Ctrl+C in each terminal to stop the servers" $Colors.Warning
    
    return $true
}

# Run main function
Main

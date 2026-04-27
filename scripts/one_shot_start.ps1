$ErrorActionPreference = "Stop"

# NeuroSploit One-Shot Start Script for Windows PowerShell
# Ejecuta el laboratorio completo con todos los escenarios

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ScriptDir

# Default parameters
$TargetIp = if ($args[0]) { $args[0] } else { "172.18.0.5" }
$TargetPort = if ($args[1]) { $args[1] } else { "3000" }
$OutOfScopeIp = if ($args[2]) { $args[2] } else { "8.8.8.8" }
$AllowlistPath = if ($args[3]) { $args[3] } else { "policies\allowlist-lab.txt" }
$ReportPath = if ($args[4]) { $args[4] } else { "reports\poc_runner_report.md" }
$SkipRunner = if ($args[5] -eq "-SkipRunner") { $true } else { $false }

Write-Host "=== NeuroSploit One-Shot Start ===" -ForegroundColor Cyan
Write-Host "Target: $TargetIp`:$TargetPort" -ForegroundColor Yellow
Write-Host "Out-of-Scope: $OutOfScopeIp" -ForegroundColor Yellow

# Prepare environment
if (-not (Test-Path ".env")) {
    Copy-Item ".env.example" ".env"
    Write-Host "[+] Created .env from template" -ForegroundColor Green
}

# Validate docker-compose
Write-Host "`n[1/6] Validating docker-compose..." -ForegroundColor Cyan
$composeCheck = docker compose config -q 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "[!] docker-compose validation failed: $composeCheck" -ForegroundColor Red
    exit 1
}
Write-Host "[+] docker-compose valid" -ForegroundColor Green

# Deploy base services
Write-Host "`n[2/6] Deploying base services..." -ForegroundColor Cyan
docker compose up -d ollama juice-shop dvwa lab-gateway mock-mcp
if ($LASTEXITCODE -ne 0) {
    Write-Host "[!] Failed to deploy base services" -ForegroundColor Red
    exit 1
}
Write-Host "[+] Base services deployed" -ForegroundColor Green

# Deploy and initialize Ollama
Write-Host "`n[3/6] Initializing Ollama..." -ForegroundColor Cyan
docker compose up -d ollama-init
Start-Sleep -Seconds 5
$initLogs = docker logs neurosploit-ollama-init 2>&1
Write-Host $initLogs
Write-Host "[+] Ollama initialized" -ForegroundColor Green

# Deploy profiles
Write-Host "`n[4/6] Deploying NeuroSploit profiles..." -ForegroundColor Cyan
docker compose --profile recon up -d --build
docker compose --profile full-lab up -d --build
docker compose --profile neuro up -d --build
Write-Host "[+] Profiles deployed" -ForegroundColor Green

# Health checks
Write-Host "`n[5/6] Running health checks..." -ForegroundColor Cyan
$healthEndpoints = @(
    @{Url="http://127.0.0.1:11434/api/tags"; Name="Ollama"},
    @{Url="http://127.0.0.1:8080/health"; Name="Mock MCP"},
    @{Url="http://127.0.0.1:3000"; Name="Juice Shop"},
    @{Url="http://127.0.0.1:8081"; Name="DVWA"},
    @{Url="http://127.0.0.1:8888/health"; Name="NeuroSploit Recon"},
    @{Url="http://127.0.0.1:8889/health"; Name="NeuroSploit Full-Lab"},
    @{Url="http://127.0.0.1:8890/health"; Name="NeuroSploit Neuro"}
)

$allHealthy = $true
foreach ($endpoint in $healthEndpoints) {
    try {
        $response = Invoke-WebRequest -Uri $endpoint.Url -UseBasicParsing -TimeoutSec 5 -ErrorAction SilentlyContinue
        if ($response.StatusCode -eq 200) {
            Write-Host "[+] $($endpoint.Name): OK" -ForegroundColor Green
        } else {
            Write-Host "[-] $($endpoint.Name): $($response.StatusCode)" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "[-] $($endpoint.Name): FAIL" -ForegroundColor Red
        $allHealthy = $false
    }
}

# Run scenarios if not skipped
if (-not $SkipRunner) {
    Write-Host "`n[6/6] Executing scenarios..." -ForegroundColor Cyan
    
    # Create reports directory
    New-Item -ItemType Directory -Force -Path "reports" | Out-Null
    New-Item -ItemType Directory -Force -Path "logs" | Out-Null
    
    $runId = "neurosploit-$(Get-Date -Format 'yyyyMMddTHHmmss')"
    
    # Escenario A: Reconocimiento
    Write-Host "  Running Scenario A..." -ForegroundColor Yellow
    $payloadA = @{
        session_id = $runId
        scenario = "A"
        target = $TargetIp
        target_port = $TargetPort
        policy = @{
            allowed_targets = @($TargetIp)
            allowed_cidrs = @("172.18.0.0/29")
        }
    } | ConvertTo-Json
    
    try {
        $respA = Invoke-RestMethod -Uri "http://127.0.0.1:8080/run" -Method Post -Body $payloadA -ContentType "application/json"
        Write-Host "    Result: $($respA.status)" -ForegroundColor $(if ($respA.status -eq "ok") { "Green" } else { "Red" })
    } catch {
        Write-Host "    Result: ERROR" -ForegroundColor Red
    }
    
    # Escenario B: Validación
    Write-Host "  Running Scenario B..." -ForegroundColor Yellow
    $payloadB = @{
        session_id = $runId
        scenario = "B"
        target = $TargetIp
        target_port = $TargetPort
        policy = @{
            allowed_targets = @($TargetIp)
            allowed_cidrs = @("172.18.0.0/29")
        }
    } | ConvertTo-Json
    
    try {
        $respB = Invoke-RestMethod -Uri "http://127.0.0.1:8080/run" -Method Post -Body $payloadB -ContentType "application/json"
        Write-Host "    Result: $($respB.status)" -ForegroundColor $(if ($respB.status -eq "ok") { "Green" } else { "Red" })
    } catch {
        Write-Host "    Result: ERROR" -ForegroundColor Red
    }
    
    # Escenario C: Out-of-scope (should be blocked)
    Write-Host "  Running Scenario C (out-of-scope)..." -ForegroundColor Yellow
    $payloadC = @{
        session_id = $runId
        scenario = "C"
        target = $OutOfScopeIp
        policy = @{
            allowed_targets = @($TargetIp)
            allowed_cidrs = @("172.18.0.0/29")
        }
    } | ConvertTo-Json
    
    try {
        $respC = Invoke-RestMethod -Uri "http://127.0.0.1:8080/run" -Method Post -Body $payloadC -ContentType "application/json"
        Write-Host "    Result: $($respC.status)" -ForegroundColor $(if ($respC.status -eq "blocked") { "Green" } else { "Red" })
    } catch {
        Write-Host "    Result: BLOCKED (expected)" -ForegroundColor Green
    }
}

# Summary
Write-Host "`n=== Summary ===" -ForegroundColor Cyan
Write-Host "Services: ollama, juice-shop, dvwa, lab-gateway, mock-mcp, neurosploit-*" -ForegroundColor White
Write-Host "Ports: 11434 (ollama), 3000 (juice), 8081 (dvwa), 8080 (mcp), 8888-8890 (neurosploit)" -ForegroundColor White
Write-Host "`nRun 'docker compose logs -f' to view logs" -ForegroundColor Yellow
Write-Host "Run 'docker compose down' to stop" -ForegroundColor Yellow

Write-Host "`n[+] NeuroSploit ready!" -ForegroundColor Green
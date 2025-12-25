# CareerFit - Automated Backend Startup (PowerShell)
# This script automatically configures firewall and starts backend

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "CareerFit Backend - Automated Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check for admin privileges
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "[INFO] Not running as Administrator" -ForegroundColor Yellow
    Write-Host "[INFO] Attempting to configure firewall..." -ForegroundColor Yellow
}

# Step 1: Configure Firewall
Write-Host "[1/3] Configuring Windows Firewall..." -ForegroundColor Green
try {
    # Remove existing rule
    Remove-NetFirewallRule -Name "CareerFit Backend 8080" -ErrorAction SilentlyContinue
    
    # Add new rule
    New-NetFirewallRule -Name "CareerFit Backend 8080" `
        -DisplayName "CareerFit Backend 8080" `
        -Direction Inbound `
        -Protocol TCP `
        -LocalPort 8080 `
        -Action Allow `
        -ErrorAction Stop
    
    Write-Host "    [OK] Firewall rule configured" -ForegroundColor Green
} catch {
    Write-Host "    [WARNING] Could not configure firewall: $_" -ForegroundColor Yellow
    Write-Host "    [WARNING] You may need to run as Administrator" -ForegroundColor Yellow
}

Write-Host ""

# Step 2: Get IP Address
Write-Host "[2/3] Finding your IP address..." -ForegroundColor Green
$ipAddress = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -like "192.168.*" -or $_.IPAddress -like "10.*" } | Select-Object -First 1).IPAddress

if ($ipAddress) {
    Write-Host "    Your IP: $ipAddress" -ForegroundColor Cyan
    Write-Host "    Backend URL: http://$ipAddress:8080" -ForegroundColor Cyan
} else {
    Write-Host "    [WARNING] Could not detect IP address" -ForegroundColor Yellow
}

Write-Host ""

# Step 3: Start Backend
Write-Host "[3/3] Starting backend server..." -ForegroundColor Green
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Backend Server Starting..." -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

if ($ipAddress) {
    Write-Host "Your mobile app will automatically connect to:" -ForegroundColor Yellow
    Write-Host "   http://$ipAddress:8080" -ForegroundColor Cyan
    Write-Host ""
}

Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location backend
& mvn spring-boot:run






# Test Backend Connection from Phone's Perspective
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Testing Backend Connection" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Get IP address
$ipAddress = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -like "10.*" -or $_.IPAddress -like "192.168.*" } | Select-Object -First 1).IPAddress

Write-Host "Your IP Address: $ipAddress" -ForegroundColor Yellow
Write-Host "Backend URL: http://$ipAddress:8080" -ForegroundColor Yellow
Write-Host ""

# Test localhost
Write-Host "[1/3] Testing localhost connection..." -ForegroundColor Green
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/public/health" -TimeoutSec 5 -UseBasicParsing
    Write-Host "    [OK] Backend is running on localhost" -ForegroundColor Green
    Write-Host "    Status: $($response.StatusCode)" -ForegroundColor Cyan
    Write-Host "    Response: $($response.Content)" -ForegroundColor Gray
} catch {
    Write-Host "    [FAIL] Backend not accessible on localhost" -ForegroundColor Red
    Write-Host "    Error: $_" -ForegroundColor Red
}

Write-Host ""

# Test network IP
Write-Host "[2/3] Testing network IP connection..." -ForegroundColor Green
try {
    $response = Invoke-WebRequest -Uri "http://$ipAddress:8080/api/public/health" -TimeoutSec 5 -UseBasicParsing
    Write-Host "    [OK] Backend is accessible from network" -ForegroundColor Green
    Write-Host "    Status: $($response.StatusCode)" -ForegroundColor Cyan
    Write-Host "    Response: $($response.Content)" -ForegroundColor Gray
} catch {
    Write-Host "    [FAIL] Backend not accessible from network" -ForegroundColor Red
    Write-Host "    Error: $_" -ForegroundColor Red
    Write-Host "    [FIX] Check firewall settings" -ForegroundColor Yellow
}

Write-Host ""

# Check firewall
Write-Host "[3/3] Checking firewall rule..." -ForegroundColor Green
$firewallRule = Get-NetFirewallRule -Name "CareerFit Backend 8080" -ErrorAction SilentlyContinue
if ($firewallRule) {
    Write-Host "    [OK] Firewall rule exists" -ForegroundColor Green
} else {
    Write-Host "    [WARNING] Firewall rule not found" -ForegroundColor Yellow
    Write-Host "    [FIX] Run setup_firewall.bat as Administrator" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Test Complete" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Your phone should connect to: http://$ipAddress:8080" -ForegroundColor Yellow
Write-Host ""
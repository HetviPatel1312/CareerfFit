@echo off
REM ========================================
REM CareerFit - Setup Verification
REM ========================================
REM This script verifies everything is configured correctly
REM ========================================

echo.
echo ========================================
echo CareerFit - Setup Verification
echo ========================================
echo.

REM Check 1: Backend Configuration
echo [1/5] Checking backend configuration...
if exist "backend\src\main\resources\application.properties" (
    findstr /C:"server.address=0.0.0.0" "backend\src\main\resources\application.properties" >nul
    if %ERRORLEVEL% EQU 0 (
        echo    [OK] Backend configured to bind to all interfaces
    ) else (
        echo    [FAIL] Backend not configured for network access
        echo    [FIX]  Add: server.address=0.0.0.0 to application.properties
    )
) else (
    echo    [FAIL] application.properties not found
)

echo.

REM Check 2: Health Controller
echo [2/5] Checking health endpoint...
if exist "backend\src\main\java\com\careerfit\controller\HealthController.java" (
    echo    [OK] Health controller exists
) else (
    echo    [FAIL] Health controller missing
)

echo.

REM Check 3: Firewall Rule
echo [3/5] Checking firewall configuration...
netsh advfirewall firewall show rule name="CareerFit Backend 8080" >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo    [OK] Firewall rule exists
) else (
    echo    [WARNING] Firewall rule not found
    echo    [FIX]  Run: setup_firewall.bat as Administrator
)

echo.

REM Check 4: Network Detection
echo [4/5] Checking network detection code...
if exist "frontend\lib\utils\smart_network_detector.dart" (
    findstr /C:"api/public/health" "frontend\lib\utils\smart_network_detector.dart" >nul
    if %ERRORLEVEL% EQU 0 (
        echo    [OK] Network detector configured
    ) else (
        echo    [WARNING] Network detector may need update
    )
) else (
    echo    [FAIL] Network detector missing
)

echo.

REM Check 5: Startup Script
echo [5/5] Checking startup scripts...
if exist "start_backend.bat" (
    echo    [OK] Startup script exists
) else (
    echo    [WARNING] Startup script missing
)

echo.
echo ========================================
echo Verification Complete
echo ========================================
echo.
echo Next steps:
echo 1. Run: start_backend.bat
echo 2. Wait for "Started CareerPathwayApplication"
echo 3. Open app on your phone - it will auto-connect
echo.
pause






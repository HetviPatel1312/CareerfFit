@echo off
REM ========================================
REM CareerFit - Automated Backend Startup
REM ========================================
REM This script automatically:
REM 1. Configures Windows Firewall
REM 2. Starts the backend server
REM 3. Shows your IP address for mobile connection
REM ========================================

echo.
echo ========================================
echo CareerFit Backend - Automated Setup
echo ========================================
echo.

REM Check if running as administrator
net session >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [INFO] Not running as Administrator. Attempting to configure firewall...
    echo [INFO] If firewall setup fails, right-click this file and "Run as administrator"
    echo.
)

REM Step 1: Configure Firewall Automatically
echo [1/3] Configuring Windows Firewall...
netsh advfirewall firewall delete rule name="CareerFit Backend 8080" protocol=TCP localport=8080 >nul 2>&1
netsh advfirewall firewall add rule name="CareerFit Backend 8080" dir=in action=allow protocol=TCP localport=8080 >nul 2>&1

if %ERRORLEVEL% EQU 0 (
    echo    [OK] Firewall rule configured
) else (
    echo    [WARNING] Could not configure firewall automatically
    echo    [WARNING] You may need to run setup_firewall.bat as Administrator
)

echo.

REM Step 2: Get IP Address
echo [2/3] Finding your IP address...
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /c:"IPv4"') do (
    set IP=%%a
    goto :ipfound
)
:ipfound
set IP=%IP:~1%
echo    Your IP: %IP%
echo    Backend URL: http://%IP%:8080
echo.

REM Step 3: Start Backend
echo [3/3] Starting backend server...
echo.
echo ========================================
echo Backend Server Starting...
echo ========================================
echo.
echo Your mobile app will automatically connect to:
echo    http://%IP%:8080
echo.
echo Press Ctrl+C to stop the server
echo ========================================
echo.

cd backend
call mvn spring-boot:run


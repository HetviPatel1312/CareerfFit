@echo off
echo ========================================
echo CareerFit Backend - Firewall Setup
echo ========================================
echo.
echo This script will add a Windows Firewall rule to allow
echo incoming connections on port 8080 for the backend server.
echo.
echo IMPORTANT: You need to run this as Administrator!
echo Right-click this file and select "Run as administrator"
echo.
pause

echo.
echo Removing existing rule (if any)...
netsh advfirewall firewall delete rule name="CareerFit Backend 8080" protocol=TCP localport=8080 >nul 2>&1

echo.
echo Adding firewall rule for port 8080...
netsh advfirewall firewall add rule name="CareerFit Backend 8080" dir=in action=allow protocol=TCP localport=8080

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo SUCCESS: Firewall rule added!
    echo ========================================
    echo.
    echo Your backend should now be accessible from mobile devices.
    echo.
    echo Next steps:
    echo 1. Make sure backend is running: cd backend ^&^& mvn spring-boot:run
    echo 2. Find your IP address: ipconfig
    echo 3. Use that IP in the app: http://YOUR_IP:8080
    echo.
) else (
    echo.
    echo ========================================
    echo ERROR: Failed to add firewall rule!
    echo ========================================
    echo.
    echo Please make sure you are running this as Administrator.
    echo Right-click this file and select "Run as administrator"
    echo.
)

pause

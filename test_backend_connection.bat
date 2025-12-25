@echo off
echo ========================================
echo CareerFit Backend Connection Test
echo ========================================
echo.
echo This script will help you verify your backend setup.
echo.

REM Get the local IP address
echo Finding your IP address...
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /c:"IPv4"') do (
    set IP=%%a
    goto :found
)
:found
set IP=%IP:~1%
echo.
echo Your IP address: %IP%
echo.

echo Testing backend connection...
echo.

REM Test if backend is running on localhost
echo 1. Testing localhost connection...
curl -s -o nul -w "HTTP Status: %%{http_code}\n" http://localhost:8080/api/public/health
if %ERRORLEVEL% EQU 0 (
    echo    [OK] Backend is running on localhost
) else (
    echo    [FAIL] Backend is NOT running on localhost
    echo    Please start backend: cd backend ^&^& mvn spring-boot:run
    echo.
    pause
    exit /b 1
)

echo.
echo 2. Testing network interface binding...
curl -s -o nul -w "HTTP Status: %%{http_code}\n" http://%IP%:8080/api/public/health
if %ERRORLEVEL% EQU 0 (
    echo    [OK] Backend is accessible from network
    echo    Use this URL in your phone: http://%IP%:8080
) else (
    echo    [FAIL] Backend is NOT accessible from network
    echo    This usually means:
    echo    - Backend is not bound to 0.0.0.0 (check application.properties)
    echo    - Firewall is blocking port 8080 (run setup_firewall.bat as Admin)
    echo    - Antivirus is blocking the connection
)

echo.
echo ========================================
echo Test Complete
echo ========================================
echo.
echo If both tests passed, your backend should work from your phone.
echo Use this URL: http://%IP%:8080
echo.
pause






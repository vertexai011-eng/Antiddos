@echo off
REM Advanced Anti-DDoS Protection Script Launcher with Mikrotik Integration
REM For ISP Network Protection

echo ====================================================
echo    Advanced Anti-DDoS Protection System
echo         with Mikrotik Router Integration
echo ====================================================
echo Starting DDoS protection with Mikrotik integration...
echo.

REM Check if running as administrator
net session >nul 2>&1
if %errorLevel% == 0 (
    echo [INFO] Running with administrator privileges
) else (
    echo [ERROR] This script must be run as Administrator
    echo Please right-click and select "Run as administrator"
    pause
    exit /b
)

echo [INFO] Launching Anti-DDoS protection with Mikrotik integration...
echo Monitoring will begin in 3 seconds...
timeout /t 3 /nobreak >nul

REM Run the Anti-DDoS script with Mikrotik integration enabled
powershell.exe -ExecutionPolicy Bypass -File "%~dp0AntiDDoS.ps1" -Threshold 800 -BlockDuration 3600 -MonitoringInterval 5 -MikrotikIntegration -MikrotikIP "192.168.88.1" -MikrotikUser "admin" -MikrotikPass "" -EnableLogging

pause
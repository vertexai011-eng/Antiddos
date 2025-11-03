@echo off
REM Advanced Network Protection System Launcher
REM Black Hat Hacker Level Protection for Upstream Networks

echo ====================================================
echo    Advanced Network Protection System
echo    Black Hat Hacker Level Protection
echo ====================================================
echo Protecting upstream networks: G-Max and Fiber@Home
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

echo [INFO] Launching advanced network protection...
echo Protection will begin in 3 seconds...
timeout /t 3 /nobreak >nul

REM Run the advanced network protection script
powershell.exe -ExecutionPolicy Bypass -File "%~dp0Advanced-Network-Protection.ps1" -EnableAdvancedLogging -DeepPacketInspectionLevel 5

pause
@echo off
REM Blockchain Sniffer - Local Development Starter (Windows Batch)
REM This calls the shell script using available Unix-like environments

echo Blockchain Sniffer - Local Development
echo =====================================

REM Try WSL first (preferred)
where wsl >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo Using WSL environment...
    wsl bash ./scripts/start-dev.sh
    goto :EOF
)

REM Try Git Bash
where bash >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo Using Git Bash environment...
    bash ./scripts/start-dev.sh
    goto :EOF
)

REM Fallback message
echo ERROR: No Unix-like environment found!
echo.
echo Please install one of the following:
echo   1. WSL (Windows Subsystem for Linux) - Recommended
echo      - Run: wsl --install
echo   2. Git for Windows (includes Git Bash)
echo      - Download from: https://git-scm.com/download/win
echo.
echo Then run this script again or use:
echo   wsl bash ./scripts/start-dev.sh
echo   OR
echo   bash ./scripts/start-dev.sh
echo.
pause

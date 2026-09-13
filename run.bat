@echo off
setlocal EnableExtensions DisableDelayedExpansion
chcp 65001 >nul
cd /d "%~dp0"
title Tunnel V4.1-New - Keyboard Control Center

set "TUI=%CD%\scripts\tui.ps1"
if not exist "%TUI%" (
    echo Missing scripts\tui.ps1
    pause
    exit /b 1
)

set "CHECKER=%CD%\scripts\check-tui.ps1"
if exist "%CHECKER%" (
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%CHECKER%" -Path "%TUI%"
    if errorlevel 1 (
        echo.
        echo TUI was not started because the syntax check failed.
        exit /b 2
    )
)

powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "%TUI%"
set "RC=%ERRORLEVEL%"
endlocal & exit /b %RC%

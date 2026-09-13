@echo off
setlocal
cd /d "%~dp0"
title Tunnel V4.1-New - Setup
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File ".\scripts\cleanup-v41.ps1"
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File ".\scripts\setup.ps1"
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" pause
endlocal & exit /b %RC%

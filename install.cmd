@echo off
REM One-click wrapper: bypasses PowerShell execution policy.
REM Usage: double-click, or:  install.cmd -Scope Project
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" %*
echo.
pause

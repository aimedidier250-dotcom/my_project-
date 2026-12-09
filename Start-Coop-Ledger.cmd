@echo off
setlocal
echo Starting Co-op Ledger at http://127.0.0.1:8000
echo Keep this window open while using the app. Press Ctrl+C to stop.
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0serve-local.ps1"
if errorlevel 1 pause

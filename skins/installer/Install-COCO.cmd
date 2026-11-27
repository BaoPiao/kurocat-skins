@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install-COCO.ps1"
set "installer_status=%ERRORLEVEL%"
pause
exit /b %installer_status%

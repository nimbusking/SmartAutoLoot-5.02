@echo off
setlocal
powershell.exe -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0Build-SmartAutoLoot.ps1"
set "result=%errorlevel%"
echo(
pause
exit /b %result%

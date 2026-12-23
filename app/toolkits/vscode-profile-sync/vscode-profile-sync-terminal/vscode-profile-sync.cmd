@echo off
setlocal
chcp 65001 >nul
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0vscode-profile-sync.ps1" %*
set "SYNC_EXIT=%ERRORLEVEL%"
if "%~1"=="" (
  echo.
  pause
)
exit /b %SYNC_EXIT%

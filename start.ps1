# SkySense System Startup Script
# This script launches the AI, API, and UI in separate PowerShell windows
# and writes their output to log files in the \logs directory.

$LogDir = "$PSScriptRoot\logs"
if (-not (Test-Path $LogDir)) {
    New-Item -ItemType Directory -Path $LogDir | Out-Null
}

# Timestamp so each run gets its own log files (avoids file-lock conflicts)
$Ts = Get-Date -Format "yyyyMMdd_HHmmss"

Write-Host "=========================================" -ForegroundColor Green
Write-Host "    Starting SkySense Infrastructure    " -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""

# 1. Start Python AI Microservice
Write-Host "Starting SkySense AI (Python / Port 8000)..." -ForegroundColor Cyan
$AiCmd = "cd '$PSScriptRoot\skysense_ai'; & '$PSScriptRoot\.venv\Scripts\python.exe' -m uvicorn main:app --reload --port 8000 2>&1 | Tee-Object -FilePath '$LogDir\ai_service_$Ts.log'"
Start-Process powershell.exe -ArgumentList "-NoExit", "-Command", $AiCmd

# 2. Start Node.js API Gateway
Write-Host "Starting SkySense API (Node.js / Port 3000)..." -ForegroundColor Cyan
$ApiCmd = "cd '$PSScriptRoot\skysense_api'; npm run dev 2>&1 | Tee-Object -FilePath '$LogDir\api_service_$Ts.log'"
Start-Process powershell.exe -ArgumentList "-NoExit", "-Command", $ApiCmd

# 3. Start Flutter UI
Write-Host "Starting SkySense UI (Flutter)..." -ForegroundColor Cyan
# If multiple devices are available, Flutter will prompt you to select one.
$UiCmd = "cd '$PSScriptRoot\skysense_ui'; flutter run 2>&1 | Tee-Object -FilePath '$LogDir\ui_service_$Ts.log'"
Start-Process powershell.exe -ArgumentList "-NoExit", "-Command", $UiCmd

Write-Host ""
Write-Host "All services have been launched in separate windows!" -ForegroundColor Green
Write-Host "Live logs are also being saved to: $LogDir" -ForegroundColor Yellow

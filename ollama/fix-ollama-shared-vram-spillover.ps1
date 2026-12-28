<#
ollama/fix-ollama-shared-vram-spillover.ps1 (MIT License)
Source & full troubleshooting guide: https://www.thelifehacknexus.com/2026/12/fix-ollama-exit-status-2-shared-vram.html
#>

# ollama_vram_lock.ps1 — Fix Ollama Exit Status 2 & VRAM Spillover
Write-Host "=== Configuring Ollama VRAM Lock Environment ===" -ForegroundColor Cyan

[System.Environment]::SetEnvironmentVariable("OLLAMA_FLASH_ATTENTION", "1", "User")
[System.Environment]::SetEnvironmentVariable("OLLAMA_KV_CACHE_TYPE", "q8_0", "User")
[System.Environment]::SetEnvironmentVariable("OLLAMA_MAX_LOADED_MODELS", "1", "User")
[System.Environment]::SetEnvironmentVariable("OLLAMA_NUM_PARALLEL", "1", "User")
[System.Environment]::SetEnvironmentVariable("OLLAMA_KEEP_ALIVE", "10m", "User")

Write-Host "[OK] Environment variables written to User scope." -ForegroundColor Green
Write-Host "[ACTION] Restarting Ollama daemon cleanly..." -ForegroundColor Yellow

Stop-Process -Name "ollama" -Force -ErrorAction SilentlyContinue
Stop-Process -Name "ollama app" -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

$OllamaExe = "$env:LOCALAPPDATA\Programs\Ollama\ollama app.exe"
if (Test-Path $OllamaExe) {
    Start-Process $OllamaExe
    Start-Sleep -Seconds 3
    Write-Host "[READY] Ollama restarted with Q8_0 Flash Attention enabled." -ForegroundColor Green
} else {
    Write-Host "[INFO] Launch Ollama manually or restart systemd service on Linux." -ForegroundColor Yellow
}

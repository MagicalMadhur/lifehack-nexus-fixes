<#
fix-ollama-cuda-303.ps1 (MIT License)
Diagnostic & safe remediation script for Ollama CUDA error 303 / exit 0xc0000409
('CUDA error: shared object initialization failed').

Full technical field guide & upstream issue matrix (ollama#17380, #18232, #18276, #19122, #20655):
https://www.thelifehacknexus.com/2026/12/fix-ollama-cuda-shared-object-init.html
#>

param(
  [switch]$DisableFlashAttn,
  [ValidateRange(0, 128)]
  [int]$GpuOverheadGiB = 0,
  [switch]$PersistUserEnv,
  [switch]$Undo
)

$ErrorActionPreference = "Stop"
$varNames = @("CUDA_MODULE_LOADING", "OLLAMA_FLASH_ATTENTION", "OLLAMA_GPU_OVERHEAD")

if ($Undo) {
  Write-Host "[UNDO] Removing user-scoped Ollama CUDA overrides..." -ForegroundColor Yellow
  foreach ($k in $varNames) {
    Remove-Item "Env:$k" -ErrorAction SilentlyContinue
    [Environment]::SetEnvironmentVariable($k, $null, "User")
    $machineVal = [Environment]::GetEnvironmentVariable($k, "Machine")
    if ($machineVal) {
      Write-Warning "$k is also set at Machine (System) scope ('$machineVal'). Remove it from an elevated prompt if needed."
    }
  }
  Write-Host "[OK] User-scoped overrides cleared. Restart Ollama to return to defaults." -ForegroundColor Green
  exit 0
}

if (-not (Get-Command ollama -ErrorAction SilentlyContinue)) {
  throw "ollama executable not found on PATH. Install Ollama or open a shell with ollama on PATH before running this script."
}

Write-Host "=== Ollama CUDA 0xc0000409 Diagnostic ===" -ForegroundColor Cyan
$os = Get-CimInstance Win32_OperatingSystem
$freeRamGiB = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
$freeCommitGiB = [math]::Round($os.FreeVirtualMemory / 1MB, 2)
Write-Host ("Host Free RAM: {0} GiB | Free Commit (RAM+Pagefile): {1} GiB" -f $freeRamGiB, $freeCommitGiB)

if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) {
  nvidia-smi --query-gpu=name,driver_version,memory.free,memory.total --format=csv,noheader
}

$logPath = "$env:LOCALAPPDATA\Ollama\server.log"
if (Test-Path $logPath) {
  $hits = Get-Content -Path $logPath -Tail 500 |
    Select-String -Pattern "shared object initialization|fattn-mma|CPU model buffer|CUDA_Host|--flash-attn" |
    Select-Object -Last 8
  Write-Host "`nRecent server.log clues:" -ForegroundColor Cyan
  if ($hits) {
    foreach ($h in $hits) { Write-Host ("  " + $h.Line.Trim()) }
  } else {
    Write-Host "  (No matching error signatures in last 500 lines.)"
  }
}

# Stop background Ollama tray/daemon and any orphaned llama-server cleanly
Get-Process -Name "ollama", "ollama app", "llama-server" -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 2

$env:CUDA_MODULE_LOADING = "EAGER"
if ($PersistUserEnv) { [Environment]::SetEnvironmentVariable("CUDA_MODULE_LOADING", "EAGER", "User") }

if ($DisableFlashAttn) {
  $env:OLLAMA_FLASH_ATTENTION = "0"
  if ($PersistUserEnv) { [Environment]::SetEnvironmentVariable("OLLAMA_FLASH_ATTENTION", "0", "User") }
  Write-Host "[SET] OLLAMA_FLASH_ATTENTION=0" -ForegroundColor Green
}

if ($GpuOverheadGiB -gt 0) {
  $bytes = [int64]$GpuOverheadGiB * 1073741824
  $env:OLLAMA_GPU_OVERHEAD = "$bytes"
  if ($PersistUserEnv) { [Environment]::SetEnvironmentVariable("OLLAMA_GPU_OVERHEAD", "$bytes", "User") }
  Write-Host "[SET] OLLAMA_GPU_OVERHEAD=$bytes ($GpuOverheadGiB GiB)" -ForegroundColor Green
}

Write-Host "[SET] CUDA_MODULE_LOADING=EAGER (note: if GPU discovery hangs on your system, run -Undo)" -ForegroundColor Green
Write-Host "[START] Launching 'ollama serve' in foreground. Press Ctrl+C to stop." -ForegroundColor Cyan
ollama serve

<#
windows11/fix-windows-11-mpo-stutter.ps1 (MIT License)
Source & full troubleshooting guide: https://www.thelifehacknexus.com/2026/11/fix-windows-11-mpo-black-screen-alt-tab.html
#>

# mpo_toggle_diagnostic.ps1 — Run as Administrator in Windows PowerShell
$DwmPath = "HKLM:\SOFTWARE\Microsoft\Windows\Dwm"
$ValueName = "OverlayTestMode"

Write-Host "=== Windows 11 MPO Diagnostic & Fix Utility ===" -ForegroundColor Cyan

# Check current state
$Current = Get-ItemProperty -Path $DwmPath -Name $ValueName -ErrorAction SilentlyContinue
if ($null -eq $Current) {
    Write-Host "[STATUS] MPO is currently ENABLED (Default Windows Behavior)." -ForegroundColor Yellow
} else {
    Write-Host "[STATUS] OverlayTestMode is currently set to: $($Current.OverlayTestMode)" -ForegroundColor Green
}

# Apply Safe MPO Disable (OverlayTestMode = 5)
Write-Host "[ACTION] Applying OverlayTestMode = 5 to disable buggy MPO planes..." -ForegroundColor Cyan
if (-not (Test-Path $DwmPath)) {
    New-Item -Path $DwmPath -Force | Out-Null
}
New-ItemProperty -Path $DwmPath -Name $ValueName -Value 5 -PropertyType DWord -Force | Out-Null

# Verify write
$Verify = (Get-ItemProperty -Path $DwmPath -Name $ValueName).OverlayTestMode
if ($Verify -eq 5) {
    Write-Host "[SUCCESS] MPO Disabled (OverlayTestMode = 5). Reboot your PC to apply." -ForegroundColor Green
} else {
    Write-Host "[ERROR] Failed to write registry key. Ensure you ran as Administrator." -ForegroundColor Red
}

# To REVERT / Re-enable MPO later, run:
# Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\Dwm" -Name "OverlayTestMode" -ErrorAction SilentlyContinue

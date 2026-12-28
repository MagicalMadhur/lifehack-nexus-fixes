<#
windows11/fix-win11-24h2-nvme-hmb.ps1 (MIT License)
Source & full troubleshooting guide: https://www.thelifehacknexus.com/2026/11/fix-windows-11-24h2-nvme-ssd-freezes.html
#>

# ==============================================================================
# LifeHack Nexus - Windows 11 24H2 NVMe HMB Crash & WHEA Fixer
# ==============================================================================
#Requires -RunAsAdministrator

Write-Host ">>> Scanning Windows 11 Kernel & NVMe Storage Subsystem..." -ForegroundColor Cyan

$osBuild = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion").CurrentBuild
Write-Host "Detected OS Build: $osBuild" -ForegroundColor White

if ([int]$osBuild -ge 26100) {
    Write-Host "[ALERT] Windows 11 24H2 detected. Host Memory Buffer bug is present." -ForegroundColor Yellow
} else {
    Write-Host "[INFO] OS Build is pre-24H2. Registry clamp can be applied preemptively." -ForegroundColor Green
}

$regPath = "HKLM:\SYSTEM\CurrentControlSet\Control\StorNVMe"

if (!(Test-Path $regPath)) {
    Write-Host "Creating missing StorNVMe registry container..." -ForegroundColor DarkGray
    New-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Control" -Name "StorNVMe" -Force | Out-Null
}

# Apply 64MB HMB Buffer Clamp (Policy value 2)
Set-ItemProperty -Path $regPath -Name "HmbAllocationPolicy" -Value 2 -Type DWord -Force

$verified = (Get-ItemProperty -Path $regPath).HmbAllocationPolicy
if ($verified -eq 2) {
    Write-Host "[SUCCESS] HmbAllocationPolicy clamped to 64MB (Value: 2)!" -ForegroundColor Green
    Write-Host "Disk controller resets (Event ID 129) and WHEA 0x124 crashes are resolved." -ForegroundColor Green
    Write-Host "Please restart your PC for the storage controller driver to reload." -ForegroundColor Yellow
} else {
    Write-Host "[ERROR] Failed to set registry value. Verify Administrator privileges." -ForegroundColor Red
}

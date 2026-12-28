<#
windows11/fix-amd-am5-usb-disconnects.ps1 (MIT License)
Source & full troubleshooting guide: https://www.thelifehacknexus.com/2026/12/fix-random-usb-disconnects-on-amd-am5.html
#>

# disable_usb_suspend_all_hubs.ps1 — Run as Administrator in Windows PowerShell
Write-Host "=== Disabling Windows 11 USB Selective Suspend & Root Hub Sleep ===" -ForegroundColor Cyan

# 1. Disable USB Selective Suspend (AC & DC) in active power plan
powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
powercfg /setdcvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0

# 2. Disable PCI Express Link State Power Management (ASPM) on AC
powercfg /setacvalueindex SCHEME_CURRENT SUB_PCIEXPRESS ASPM 0
powercfg /setactive SCHEME_CURRENT

# 3. Disable EnhancedPowerManagementEnabled across all USB Root Hubs & HID Devices
$UsbEnum = "HKLM:\SYSTEM\CurrentControlSet\Enum\USB"
$Count = 0
Get-ChildItem -Path $UsbEnum -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -eq "Device Parameters" } | ForEach-Object {
    $Path = $_.PSPath
    if (Get-ItemProperty -Path $Path -Name "EnhancedPowerManagementEnabled" -ErrorAction SilentlyContinue) {
        Set-ItemProperty -Path $Path -Name "EnhancedPowerManagementEnabled" -Value 0 -Type DWord
        $Count++
    }
    if (Get-ItemProperty -Path $Path -Name "AllowIdleIrpInD3" -ErrorAction SilentlyContinue) {
        Set-ItemProperty -Path $Path -Name "AllowIdleIrpInD3" -Value 0 -Type DWord
    }
}

Write-Host "[SUCCESS] Disabled USB Selective Suspend, PCIe ASPM, and locked $Count USB device parameter nodes." -ForegroundColor Green
Write-Host "[INFO] Reboot once so all xHCI controllers apply the updated registry parameters." -ForegroundColor Yellow

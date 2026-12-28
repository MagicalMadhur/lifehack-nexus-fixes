<#
windows11/diagnose-modern-standby-drain.ps1 (MIT License)
Source & full troubleshooting guide: https://www.thelifehacknexus.com/2026/12/fix-windows-11-modern-standby-battery.html
#>

# fix_modern_standby.ps1 — Run as Administrator in Windows PowerShell
Write-Host "=== Windows 11 Modern Standby Battery & Heat Fix ===" -ForegroundColor Cyan

# 1. Inspect supported sleep states first
powercfg /a

# 2. Disable Networking Connectivity in Standby on Battery (DC = 0)
powercfg /setdcvalueindex SCHEME_CURRENT SUB_NONE CONNECTIVITYINSTANDBY 0
# Also expose and disable Standby Battery Saver thresholds aggressively
powercfg /setdcvalueindex SCHEME_CURRENT SUB_SLEEP HIBERNATEIDLE 900
# Disable Wake Timers on Battery (prevents Windows Update waking laptop in bag)
powercfg /setdcvalueindex SCHEME_CURRENT SUB_SLEEP RTCWAKE 0

# 3. Apply active power scheme changes
powercfg /setactive SCHEME_CURRENT

# 4. Generate SleepStudy report on Desktop to spot rogue drivers
$ReportPath = "$env:USERPROFILE\Desktop\sleepstudy-report.html"
powercfg /sleepstudy /output $ReportPath

Write-Host "[SUCCESS] Disconnected Standby + 15-min Auto-Hibernate + Zero Wake Timers applied!" -ForegroundColor Green
Write-Host "[INFO] Diagnostic report saved to: $ReportPath" -ForegroundColor Yellow

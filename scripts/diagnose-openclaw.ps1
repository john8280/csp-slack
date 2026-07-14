$ErrorActionPreference = "Continue"

Write-Host "=== OpenClaw Local Diagnostic ===" -ForegroundColor Cyan
Write-Host "Timestamp: $(Get-Date -Format o)"
Write-Host "Computer: $env:COMPUTERNAME"
Write-Host "User: $env:USERNAME"
Write-Host "PowerShell: $($PSVersionTable.PSVersion)"

Write-Host "`n--- Runtime ---" -ForegroundColor Yellow
try { node --version } catch { Write-Warning "Node.js not found" }
try { npm --version } catch { Write-Warning "npm not found" }
try { pnpm --version } catch { Write-Warning "pnpm not found; only required for source checkout development" }

Write-Host "`n--- OpenClaw CLI ---" -ForegroundColor Yellow
try { openclaw --version } catch { Write-Warning "OpenClaw CLI not found in PATH" }
try { openclaw gateway status } catch { Write-Warning "Gateway status failed: $($_.Exception.Message)" }
try { openclaw doctor } catch { Write-Warning "OpenClaw doctor failed: $($_.Exception.Message)" }

Write-Host "`n--- Local paths ---" -ForegroundColor Yellow
$openClawHome = Join-Path $HOME ".openclaw"
Write-Host "Expected OpenClaw home: $openClawHome"
if (Test-Path $openClawHome) {
    Get-ChildItem $openClawHome -Force | Select-Object Name, Length, LastWriteTime
} else {
    Write-Warning "OpenClaw home directory not found"
}

Write-Host "`n--- Network listeners ---" -ForegroundColor Yellow
try {
    Get-NetTCPConnection -State Listen | Where-Object { $_.LocalPort -eq 18789 } |
        Select-Object LocalAddress, LocalPort, OwningProcess
} catch {
    Write-Warning "Could not inspect TCP listeners"
}

Write-Host "`n--- Process check ---" -ForegroundColor Yellow
Get-Process | Where-Object { $_.ProcessName -match "node|openclaw" } |
    Select-Object ProcessName, Id, CPU, WorkingSet, StartTime

Write-Host "`n--- Safe next commands ---" -ForegroundColor Green
Write-Host "1. Back up $openClawHome before edits."
Write-Host "2. If CLI exists: openclaw update --channel stable"
Write-Host "3. Run: openclaw doctor"
Write-Host "4. For foreground logs: openclaw gateway stop"
Write-Host "5. Then: openclaw gateway --port 18789 --verbose"
Write-Host "6. Do not paste tokens or QR session data into issues or chat."

# 10x Marketing OS: email a day's reports through the 10x service, for Windows. The daily run calls this.
# Usage: scripts\send-report.ps1 [-Date YYYY-MM-DD]   (default: today)
# Needs config\10x-key, which setup saves when you give it a report email.

param([string]$Date = (Get-Date -Format "yyyy-MM-dd"))

$Dir = Split-Path -Parent $PSScriptRoot
$KeyFile = Join-Path $Dir "config\10x-key"
$Summary = Join-Path $Dir "reports\$Date.md"
$Base = if ($env:TENX_URL) { $env:TENX_URL } else { "https://10x.ing" }

if (-not (Test-Path $KeyFile)) { Write-Output "Report email off: no config\10x-key. Run setup with a report email to turn it on."; exit 0 }
if (-not (Test-Path $Summary)) { Write-Output "Report email not sent: no reports\$Date.md."; exit 1 }

function Read-Part($Name) {
  $Path = Join-Path $Dir "reports\$Name-$Date.md"
  if (Test-Path $Path) { Get-Content $Path -Raw -Encoding UTF8 } else { "" }
}
$Body = @{
  key = (Get-Content $KeyFile -Raw).Trim(); date = $Date; summary = (Get-Content $Summary -Raw -Encoding UTF8)
  outbound = (Read-Part "outbound"); inbound = (Read-Part "inbound"); social = (Read-Part "social")
} | ConvertTo-Json -Compress
$Bytes = [System.Text.Encoding]::UTF8.GetBytes($Body)

foreach ($Attempt in 1, 2) {
  try {
    $Response = Invoke-WebRequest -Uri "$Base/marketing-os/api/reports" -Method Post -ContentType "application/json; charset=utf-8" `
      -Body $Bytes -TimeoutSec 30 -UseBasicParsing
    Write-Output "Report email: $($Response.Content)"; exit 0
  } catch {
    $Code = 0; if ($_.Exception.Response) { $Code = [int]$_.Exception.Response.StatusCode }
    if ($Code -eq 403) { Write-Output "Report email not sent: confirm your email first (look for the 10x confirmation email)."; exit 1 }
    if ($Code -eq 410) { Write-Output "Report email not sent: you unsubscribed. Rerun setup to turn emails back on."; exit 1 }
    if (($Code -eq 0 -or $Code -ge 500) -and $Attempt -eq 1) { Start-Sleep -Seconds 60; continue }
    Write-Output "Report email not sent (HTTP $Code): $($_.Exception.Message)"; exit 1
  }
}

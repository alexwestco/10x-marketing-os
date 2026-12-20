# 10x Marketing OS: turn the daily schedule on or off, for Windows.
# Usage:
#   scripts\install-schedule.ps1 -Agent <claude|codex> -RunAt <HH:MM>   turn it on (or change it)
#   scripts\install-schedule.ps1 -Remove                                 turn it off
# The first scheduled run is the next day at HH:MM. Run /daily (or $daily) by hand for today.

param(
  [ValidateSet("claude", "codex")][string]$Agent,
  [string]$RunAt = "07:00",
  [switch]$Remove
)

$Dir = Split-Path -Parent $PSScriptRoot
$TaskName = "10x Marketing OS"

if ($Remove) {
  Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
  Remove-Item (Join-Path $Dir "config\schedule.env") -ErrorAction SilentlyContinue
  Write-Output "Daily schedule turned off."
  exit 0
}

if (-not $Agent) { Write-Output "Pass -Agent claude or -Agent codex."; exit 1 }
if ($RunAt -notmatch '^([01][0-9]|2[0-3]):[0-5][0-9]$') { Write-Output "Time must be HH:MM, like 07:00."; exit 1 }

$AgentBin = (Get-Command $Agent -ErrorAction SilentlyContinue).Source
if (-not $AgentBin) { Write-Output "Can't find '$Agent' on this computer. Install it first."; exit 1 }

# The scheduled run uses the agent's own Treg connection, not the one in a desktop app.
Push-Location $Dir
$McpList = & $AgentBin mcp list 2>$null | Out-String
Pop-Location
if ($McpList -notmatch 'treg') {
  Write-Output "TREG_MISSING: $Agent has no Treg connection for scheduled runs."
  if ($Agent -eq "claude") { Write-Output "Run: claude mcp add --transport http treg https://treg.to/mcp/   then /mcp inside Claude Code to sign in." }
  else { Write-Output "Run: codex mcp add treg --url https://treg.to/mcp/   then: codex mcp login treg" }
  exit 2
}

New-Item -ItemType Directory -Force -Path (Join-Path $Dir "config"), (Join-Path $Dir "data\logs") | Out-Null
Set-Content -Path (Join-Path $Dir "config\schedule.env") -Value @("AGENT=$Agent", "AGENT_BIN=`"$AgentBin`"", "RUN_AT=$RunAt")

# Count today as done, so turning the schedule on never starts a run (and spends) right away.
Set-Content -Path (Join-Path $Dir "data\last-run") -Value (Get-Date -Format "yyyy-MM-dd")

$Action = New-ScheduledTaskAction -Execute "powershell.exe" `
  -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$Dir\scripts\daily.ps1`"" -WorkingDirectory $Dir
$Triggers = @(
  (New-ScheduledTaskTrigger -Daily -At $RunAt),
  (New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME)
)
$TaskSettings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
  -ExecutionTimeLimit (New-TimeSpan -Hours 3)
Register-ScheduledTask -TaskName $TaskName -Action $Action -Trigger $Triggers -Settings $TaskSettings -Force | Out-Null

Write-Output "Daily schedule on: every day at $RunAt with $Agent. First run tomorrow."

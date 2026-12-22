# 10x Marketing OS: daily run for Windows.
# Started by Task Scheduler at the set time, after a missed start and at logon.
# Safe to start any number of times: it runs at most once a day, and never before the set time.
# Usage: scripts\daily.ps1 [-DryRun]

param([switch]$DryRun)

$Dir = Split-Path -Parent $PSScriptRoot
Set-Location $Dir

$Conf = Join-Path $Dir "config\schedule.env"
if (-not (Test-Path $Conf)) { Write-Output "No config\schedule.env. Run setup to turn on the daily schedule."; exit 0 }
$Settings = @{}
Get-Content $Conf | ForEach-Object {
  if ($_ -match '^\s*([A-Z_]+)=(.*)$') { $Settings[$Matches[1]] = $Matches[2].Trim('"') }
}
$Agent = $Settings["AGENT"]; $AgentBin = $Settings["AGENT_BIN"]; $RunAt = $Settings["RUN_AT"]

$Today = Get-Date -Format "yyyy-MM-dd"
$LogDir = Join-Path $Dir "data\logs"
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$Log = Join-Path $LogDir "$Today.log"
function Write-Log($Text) { Add-Content -Path $Log -Value "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $Text"; if ($DryRun) { Write-Output $Text } }

# At most once a day.
$LastRun = Join-Path $Dir "data\last-run"
if ((Test-Path $LastRun) -and ((Get-Content $LastRun -Raw).Trim() -eq $Today)) {
  if ($DryRun) { Write-Output "Already ran today." }; exit 0
}

# Never before the set time.
if ((Get-Date -Format "HHmm") -lt ($RunAt -replace ':', '')) {
  if ($DryRun) { Write-Output "Too early: runs at $RunAt." }; exit 0
}

# One run at a time.
$Lock = Join-Path $Dir "data\.daily.lock"
if (Test-Path $Lock) {
  if ((Get-Item $Lock).LastWriteTime -gt (Get-Date).AddHours(-3)) { exit 0 }
  Remove-Item $Lock -Force -Recurse
}
New-Item -ItemType Directory -Path $Lock | Out-Null

try {
  Write-Log "Starting the daily run."

  # Auto-update: get the latest skills. config\, data\ and reports\ are git-ignored, so they're never touched.
  $Old = (git rev-parse --verify -q HEAD 2>$null); if (-not $Old) { $Old = "none" }
  if (-not (git remote 2>$null)) { $Update = "skipped (no remote)" }
  else {
    git pull --ff-only --quiet *>> $Log
    if ($LASTEXITCODE -eq 0) { $Update = "ok" } else { $Update = "failed" }
  }
  $New = (git rev-parse --verify -q HEAD 2>$null); if (-not $New) { $New = "none" }
  Write-Log "Update: $Update ($Old -> $New)"

  $Prompt = "Use the daily skill to run today's 10x Marketing OS reports. This is an unattended scheduled run: never ask questions. Update: $Update. Previous version: $Old. Current version: $New."

  if ($DryRun) { Write-Output "Dry run: would start $Agent ($AgentBin) now."; Write-Output "Prompt: $Prompt"; exit 0 }

  # Mark today first, so a failing run is never retried again and again.
  Set-Content -Path $LastRun -Value $Today

  # Give up on a stuck Treg call after 60 seconds.
  $env:MCP_TOOL_TIMEOUT = "60000"; $env:CLAUDE_CODE_MCP_TOOL_IDLE_TIMEOUT = "60000"

  if ($Agent -eq "claude") {
    & $AgentBin -p $Prompt --permission-mode dontAsk --allowedTools "mcp__treg" "Skill" "Read" "Glob" "Grep" `
      "Edit(./reports/**)" "Edit(./data/**)" "Edit(./config/business.md)" `
      "Bash(jq *)" "Bash(date *)" "Bash(ls *)" "Bash(mkdir *)" "Bash(git log *)" "Bash(git diff *)" *>> $Log
  } elseif ($Agent -eq "codex") {
    & $AgentBin exec -C $Dir --sandbox workspace-write -c 'approval_policy="never"' $Prompt *>> $Log
  } else {
    Write-Log "Unknown AGENT '$Agent' in config\schedule.env."; exit 1
  }
  $Status = $LASTEXITCODE
  Write-Log "Finished with exit code $Status."

  # If the agent couldn't run at all (logged out, not installed), still leave a summary.
  $Summary = Join-Path $Dir "reports\$Today.md"
  if ($Status -ne 0 -and -not (Test-Path $Summary)) {
    New-Item -ItemType Directory -Force -Path (Join-Path $Dir "reports") | Out-Null
    Set-Content -Path $Summary -Value "# 10x Marketing OS, $Today`n`nToday's run didn't finish: $Agent exited with an error. Open $Agent in a terminal to check you're signed in, then run /daily. Details: data\logs\$Today.log"
  }

  # Email the reports (does nothing if report emails are off).
  & (Join-Path $Dir "scripts\send-report.ps1") -Date $Today *>> $Log
  exit $Status
}
finally {
  Remove-Item $Lock -Force -Recurse -ErrorAction SilentlyContinue
}

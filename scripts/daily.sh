#!/bin/bash
# 10x Marketing OS: daily run for macOS and Linux.
# Started by the system scheduler at the set time, on wake, at login and (on a Mac) every 10 minutes.
# Safe to start any number of times: it runs at most once a day, and never before the set time.
# Usage: scripts/daily.sh [--dry-run]   (--dry-run checks everything but doesn't start the agent)

set -u
DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$DIR" || exit 1

DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1

CONF="$DIR/config/schedule.env"
if [ ! -f "$CONF" ]; then
  echo "No config/schedule.env. Run setup to turn on the daily schedule."
  exit 0
fi
# shellcheck disable=SC1090
. "$CONF"   # AGENT (claude or codex), AGENT_BIN, RUN_AT (HH:MM)

TODAY="$(date +%F)"
mkdir -p "$DIR/data/logs"
LOG="$DIR/data/logs/$TODAY.log"
log() { echo "$(date '+%F %T') $*" >> "$LOG"; [ "$DRY_RUN" = 1 ] && echo "$*"; }

# At most once a day.
if [ -f "$DIR/data/last-run" ] && [ "$(cat "$DIR/data/last-run")" = "$TODAY" ]; then
  [ "$DRY_RUN" = 1 ] && echo "Already ran today."
  exit 0
fi

# Never before the set time (a login at 6am waits for the 7am run).
NOW="$(date +%H%M)"
START="$(echo "$RUN_AT" | tr -d ':')"
if [ "$((10#$NOW))" -lt "$((10#$START))" ]; then
  [ "$DRY_RUN" = 1 ] && echo "Too early: runs at $RUN_AT."
  exit 0
fi

# On a Mac, wait until it's really in use. With the lid shut it wakes for about 40 seconds
# every 15 minutes (Power Nap): too short for a run, and the screen is off (no Graphics).
if [ "$(uname -s)" = "Darwin" ] && ! pmset -g systemstate 2>/dev/null | grep -q Graphics; then
  [ "$DRY_RUN" = 1 ] && echo "Background wake: waits until the Mac is in use."
  exit 0
fi

# One run at a time (wake and login can fire together).
LOCK="$DIR/data/.daily.lock"
if ! mkdir "$LOCK" 2>/dev/null; then
  # A lock older than 3 hours is left over from a crash.
  if [ -n "$(find "$LOCK" -maxdepth 0 -mmin +180 2>/dev/null)" ]; then
    rmdir "$LOCK" && mkdir "$LOCK" || exit 0
  else
    exit 0
  fi
fi
trap 'rmdir "$LOCK" 2>/dev/null' EXIT

log "Starting the daily run."

# Auto-update: get the latest skills. config/, data/ and reports/ are git-ignored, so they're never touched.
OLD="$(git rev-parse --verify -q HEAD 2>/dev/null || echo none)"
if [ -z "$(git remote 2>/dev/null)" ]; then
  UPDATE="skipped (no remote)"
elif git pull --ff-only --quiet >> "$LOG" 2>&1; then
  UPDATE="ok"
else
  UPDATE="failed"
fi
NEW="$(git rev-parse --verify -q HEAD 2>/dev/null || echo none)"
log "Update: $UPDATE ($OLD -> $NEW)"

PROMPT="Use the daily skill to run today's 10x Marketing OS reports. This is an unattended scheduled run: never ask questions. Update: $UPDATE. Previous version: $OLD. Current version: $NEW."

if [ "$DRY_RUN" = 1 ]; then
  echo "Dry run: would start $AGENT ($AGENT_BIN) now."
  echo "Prompt: $PROMPT"
  exit 0
fi

# Give up on a Treg call after 60 seconds instead of Claude Code's 15 minutes (Codex already uses 60).
export MCP_TOOL_TIMEOUT=60000
export CLAUDE_CODE_MCP_TOOL_IDLE_TIMEOUT=60000
# On a Mac, don't let it go to sleep in the middle of a run.
KEEP_AWAKE=()
[ "$(uname -s)" = "Darwin" ] && KEEP_AWAKE=(caffeinate -i)

# Mark today first, so a failing run is never retried again and again.
echo "$TODAY" > "$DIR/data/last-run"

case "$AGENT" in
  claude)
    ${KEEP_AWAKE[@]+"${KEEP_AWAKE[@]}"} "$AGENT_BIN" -p "$PROMPT" \
      --permission-mode dontAsk \
      --allowedTools "mcp__treg" "Skill" "Read" "Glob" "Grep" \
        "Edit(./reports/**)" \
        "Edit(./data/**)" "Edit(./config/business.md)" \
        "Bash(jq *)" "Bash(date *)" "Bash(ls *)" "Bash(mkdir *)" \
        "Bash(git log *)" "Bash(git diff *)" \
      >> "$LOG" 2>&1
    ;;
  codex)
    ${KEEP_AWAKE[@]+"${KEEP_AWAKE[@]}"} "$AGENT_BIN" exec -C "$DIR" --sandbox workspace-write -c 'approval_policy="never"' "$PROMPT" >> "$LOG" 2>&1
    ;;
  *)
    log "Unknown AGENT '$AGENT' in config/schedule.env."
    exit 1
    ;;
esac
STATUS=$?
log "Finished with exit code $STATUS."

# If the agent couldn't run at all (logged out, not installed), still leave a summary.
SUMMARY="$DIR/reports/$TODAY.md"
if [ "$STATUS" != 0 ] && [ ! -f "$SUMMARY" ]; then
  mkdir -p "$DIR/reports"
  printf '# 10x Marketing OS, %s\n\nToday'"'"'s run didn'"'"'t finish: %s exited with an error. Open %s in a terminal to check you'"'"'re signed in, then run /daily. Details: data/logs/%s.log\n' \
    "$TODAY" "$AGENT" "$AGENT" "$TODAY" > "$SUMMARY"
fi

# Email the reports (does nothing if report emails are off).
bash "$DIR/scripts/send-report.sh" "$TODAY" >> "$LOG" 2>&1
exit $STATUS

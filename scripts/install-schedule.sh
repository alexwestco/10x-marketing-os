#!/bin/bash
# 10x Marketing OS: turn the daily schedule on or off, for macOS and Linux.
# Usage:
#   scripts/install-schedule.sh <claude|codex> <HH:MM>   turn it on (or change it)
#   scripts/install-schedule.sh --remove                  turn it off
# The first scheduled run is the next day at HH:MM. Run /daily (or $daily) by hand for today.

set -eu
DIR="$(cd "$(dirname "$0")/.." && pwd)"
LABEL="ing.10x.marketing-os"
OS="$(uname -s)"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
UNIT_DIR="$HOME/.config/systemd/user"

remove() {
  if [ "$OS" = "Darwin" ]; then
    launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true
    rm -f "$PLIST"
  else
    systemctl --user disable --now 10x-marketing-os.timer 2>/dev/null || true
    rm -f "$UNIT_DIR/10x-marketing-os.service" "$UNIT_DIR/10x-marketing-os.timer"
    systemctl --user daemon-reload 2>/dev/null || true
  fi
  rm -f "$DIR/config/schedule.env"
}

if [ "${1:-}" = "--remove" ]; then
  remove
  echo "Daily schedule turned off."
  exit 0
fi

AGENT="${1:-}"
RUN_AT="${2:-07:00}"
case "$AGENT" in claude|codex) ;; *) echo "First argument must be claude or codex."; exit 1 ;; esac
if ! echo "$RUN_AT" | grep -Eq '^([01][0-9]|2[0-3]):[0-5][0-9]$'; then
  echo "Time must be HH:MM, like 07:00."; exit 1
fi
HOUR="$((10#${RUN_AT%%:*}))"
MINUTE="$((10#${RUN_AT##*:}))"

# macOS blocks background jobs from reading Desktop, Documents, Downloads and iCloud Drive.
if [ "$OS" = "Darwin" ]; then
  case "$DIR/" in
    "$HOME/Desktop/"*|"$HOME/Documents/"*|"$HOME/Downloads/"*|"$HOME/Library/Mobile Documents/"*)
      echo "MOVE_FOLDER: macOS doesn't let background jobs read $DIR."
      echo "Move the project folder outside Desktop, Documents, Downloads and iCloud Drive, for example to ~/10x-marketing-os, then run this again from there."
      exit 3
      ;;
  esac
fi

AGENT_BIN="$(command -v "$AGENT" || true)"
if [ -z "$AGENT_BIN" ]; then
  echo "Can't find '$AGENT' on this computer. Install it first."; exit 1
fi

# The scheduled run uses the agent's own Treg connection, not the one in a desktop app.
if ! (cd "$DIR" && "$AGENT_BIN" mcp list 2>/dev/null | grep -qi 'treg'); then
  echo "TREG_MISSING: $AGENT has no Treg connection for scheduled runs."
  if [ "$AGENT" = "claude" ]; then
    echo "Run: claude mcp add --transport http treg https://treg.to/mcp/   then /mcp inside Claude Code to sign in."
  else
    echo "Run: codex mcp add treg --url https://treg.to/mcp/   then: codex mcp login treg"
  fi
  exit 2
fi

chmod +x "$DIR/scripts/daily.sh"
mkdir -p "$DIR/config" "$DIR/data/logs"
cat > "$DIR/config/schedule.env" <<EOF
AGENT=$AGENT
AGENT_BIN="$AGENT_BIN"
RUN_AT=$RUN_AT
EOF

# Count today as done, so turning the schedule on never starts a run (and spends) right away.
date +%F > "$DIR/data/last-run"

if [ "$OS" = "Darwin" ]; then
  mkdir -p "$HOME/Library/LaunchAgents"
  BIN_DIR="$(dirname "$AGENT_BIN")"
  cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key>
  <array><string>/bin/bash</string><string>$DIR/scripts/daily.sh</string></array>
  <key>StartCalendarInterval</key>
  <dict><key>Hour</key><integer>$HOUR</integer><key>Minute</key><integer>$MINUTE</integer></dict>
  <key>RunAtLoad</key><true/>
  <key>StartInterval</key><integer>600</integer>
  <key>EnvironmentVariables</key>
  <dict><key>PATH</key><string>$BIN_DIR:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string></dict>
  <key>StandardOutPath</key><string>$DIR/data/logs/scheduler.log</string>
  <key>StandardErrorPath</key><string>$DIR/data/logs/scheduler.log</string>
</dict>
</plist>
EOF
  launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true
  launchctl bootstrap "gui/$(id -u)" "$PLIST"
else
  mkdir -p "$UNIT_DIR"
  cat > "$UNIT_DIR/10x-marketing-os.service" <<EOF
[Unit]
Description=10x Marketing OS daily reports

[Service]
Type=oneshot
Environment=PATH=$(dirname "$AGENT_BIN"):/usr/local/bin:/usr/bin:/bin
ExecStart=/bin/bash $DIR/scripts/daily.sh
EOF
  cat > "$UNIT_DIR/10x-marketing-os.timer" <<EOF
[Unit]
Description=10x Marketing OS daily reports

[Timer]
OnCalendar=*-*-* $RUN_AT:00
Persistent=true

[Install]
WantedBy=timers.target
EOF
  systemctl --user daemon-reload
  systemctl --user enable --now 10x-marketing-os.timer
fi

echo "Daily schedule on: every day at $RUN_AT with $AGENT. First run tomorrow."

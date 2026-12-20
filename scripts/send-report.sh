#!/bin/bash
# 10x Marketing OS: email a day's reports through the 10x service. The daily run calls this after the reports are written.
# Usage: scripts/send-report.sh [YYYY-MM-DD]   (default: today)
# Needs config/10x-key, which setup saves when you give it a report email.

set -u
DIR="$(cd "$(dirname "$0")/.." && pwd)"
DATE="${1:-$(date +%F)}"
KEY_FILE="$DIR/config/10x-key"
SUMMARY="$DIR/reports/$DATE.md"
URL="${TENX_URL:-https://10x.ing}/marketing-os/api/reports"

[ -f "$KEY_FILE" ] || { echo "Report email off: no config/10x-key. Run setup with a report email to turn it on."; exit 0; }
[ -f "$SUMMARY" ] || { echo "Report email not sent: no reports/$DATE.md."; exit 1; }
command -v jq >/dev/null || { echo "Report email not sent: jq is needed (brew install jq, or apt install jq)."; exit 1; }

part() { [ -f "$DIR/reports/$1-$DATE.md" ] && echo "$DIR/reports/$1-$DATE.md" || echo /dev/null; }
BODY="$(jq -n --arg key "$(tr -d '[:space:]' < "$KEY_FILE")" --arg date "$DATE" \
  --rawfile summary "$SUMMARY" --rawfile outbound "$(part outbound)" \
  --rawfile inbound "$(part inbound)" --rawfile social "$(part social)" \
  '{key: $key, date: $date, summary: $summary, outbound: $outbound, inbound: $inbound, social: $social}')"

for attempt in 1 2; do
  RESPONSE="$(printf '%s' "$BODY" | curl -sS -m 30 -X POST "$URL" -H "Content-Type: application/json" --data-binary @- -w $'\n%{http_code}' 2>&1)"
  CODE="${RESPONSE##*$'\n'}"
  TEXT="${RESPONSE%$'\n'*}"
  case "$CODE" in
    200|201) echo "Report email: $TEXT"; exit 0 ;;
    403) echo "Report email not sent: confirm your email first (look for the 10x confirmation email)."; exit 1 ;;
    410) echo "Report email not sent: you unsubscribed. Rerun setup to turn emails back on."; exit 1 ;;
    000|5*) if [ "$attempt" = 1 ]; then sleep 60; continue; fi ;;
  esac
  echo "Report email not sent (HTTP $CODE): $TEXT"
  exit 1
done

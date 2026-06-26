#!/usr/bin/env bash
# Checks each app in targets.txt. Opens a GitHub issue (which emails you via the
# @mention) when one is down, and auto-closes it on recovery.
# "Down" = no response (000) or a 5xx. Redirects / 401 / 404 count as UP.
set -uo pipefail

ts() { date -u +'%Y-%m-%d %H:%M UTC'; }

down_count=0

while IFS='|' read -r NAME URL; do
  NAME="$(echo "${NAME:-}" | xargs)"
  URL="$(echo "${URL:-}" | xargs)"
  [ -z "$NAME" ] && continue
  case "$NAME" in \#*) continue ;; esac

  ok=0; code=000
  for _ in 1 2; do
    code=$(curl -s -o /dev/null -w '%{http_code}' -m 20 -L "$URL")
    [ -z "$code" ] && code=000
    # up = any real HTTP response below 500; 000 (no connection) and 5xx = down
    if [ "$code" -ge 100 ] && [ "$code" -lt 500 ]; then ok=1; break; fi
    sleep 5
  done

  TITLE="🔴 Uptime: ${NAME} is down"
  EXISTING=$(gh issue list --repo "$REPO" --state open \
    --search "in:title \"$TITLE\"" --json number,title \
    -q ".[] | select(.title==\"$TITLE\") | .number" | head -1)

  if [ "$ok" -eq 0 ]; then
    down_count=$((down_count + 1))
    echo "DOWN  $NAME  ($URL)  http=$code"
    if [ -z "$EXISTING" ]; then
      gh issue create --repo "$REPO" --title "$TITLE" --body "$(printf '%s **%s** failed its health check.\n\n- URL: %s\n- Result: HTTP `%s` (no response or 5xx)\n- Detected: %s\n\nThis issue auto-closes when the app recovers.' "$MENTION" "$NAME" "$URL" "$code" "$(ts)")"
    fi
  else
    echo "UP    $NAME  ($URL)  http=$code"
    if [ -n "$EXISTING" ]; then
      gh issue comment "$EXISTING" --repo "$REPO" \
        --body "✅ Recovered — \`$URL\` returned HTTP \`$code\` at $(ts). Closing."
      gh issue close "$EXISTING" --repo "$REPO"
    fi
  fi
done < targets.txt

echo "---"
echo "Apps down this run: $down_count"

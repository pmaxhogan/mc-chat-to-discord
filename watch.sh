#!/usr/bin/env bash
set -euo pipefail

: "${LOG_FILE:?Set LOG_FILE to the path INSIDE the container (e.g. /logs/latest.log)}"
: "${DISCORD_WEBHOOK_URL:?Set DISCORD_WEBHOOK_URL to your Discord webhook URL}"

if [ ! -f "$LOG_FILE" ]; then
  echo "error: LOG_FILE does not exist or is not a regular file: $LOG_FILE" >&2
  exit 1
fi

export LC_ALL=C.UTF-8

# Strictly match ONLY:
# [25Oct2025 16:50:09.151] [Server thread/INFO] [net.minecraft.server.MinecraftServer/]: <User> message...
# Notes:
# - Use character classes for literal [, ], and . to avoid gawk "escape sequence" warnings:
#     [ []  matches a literal '['
#     [] ]  matches a literal ']'
#     [.]   matches a literal '.'
# Captures:
#   (1) username, (2) message
REGEX='^[[]([0-9]{2}[A-Za-z]{3}[0-9]{4} [0-9]{2}:[0-9]{2}:[0-9]{2}[.][0-9]+)[]] [[]Server thread/INFO[]] [[]net[.]minecraft[.]server[.]MinecraftServer/[]]: <([^>]+)> (.*)$'

DELIM=$'\x1F'  # unit separator

echo "mc-chat-to-discord: following $LOG_FILE and relaying matched chat lines to Discord..."

# Start from new lines only; follow across rotations.
tail -n0 -F -- "$LOG_FILE" \
| gawk -v RS='\n' -v SEP="$DELIM" -v RE="$REGEX" '
  {
    if (match($0, RE, m)) {
      # m[2] = username, m[3] = message because m[1] is the timestamp group
      printf "%s%s%s\n", m[2], SEP, m[3];
      fflush();
    }
  }
' \
| while IFS="$DELIM" read -r username content; do
    # Build JSON safely
    payload=$(jq -n --arg username "$username" --arg content "$content" \
      '{username:$username, content:$content}')

    # POST to Discord webhook
    if ! curl -fsS -H "Content-Type: application/json" -X POST \
         -d "$payload" "$DISCORD_WEBHOOK_URL" >/dev/null; then
      echo "warn: failed to POST chat message for user '${username}'" >&2
    fi
  done

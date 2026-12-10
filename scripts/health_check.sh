#!/usr/bin/env bash
URL="${1:-http://localhost:8081}"

code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 --retry 2 "$URL")

if [[ "$code" =~ ^[23] ]]; then
  echo "$(date '+%F %T') UP $URL (HTTP $code)"
else
  echo "$(date '+%F %T') DOWN $URL (HTTP $code)"
  exit 1
fi

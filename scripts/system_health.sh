#!/usr/bin/env bash
# Usage: app_health.sh URL [checks] [interval_seconds]
# UP = HTTP 2xx or 3xx. Anything else, or no response, is DOWN.
# For a self-signed certificate: CACERT=tls.crt app_health.sh https://...
url=${1:?usage: $0 URL [checks] [interval_seconds]}
count=${2:-1}
interval=${3:-5}
LOG_FILE=${LOG_FILE:-app_health.log}
opts=(-s -o /dev/null -w '%{http_code}' --max-time 5)
[[ -n ${CACERT:-} ]] && opts+=(--cacert "$CACERT")
up=0

for (( i = 1; i <= count; i++ )); do
  code=$(curl "${opts[@]}" "$url")
  if [[ $code =~ ^[23] ]]; then
    state=UP
    (( up++ ))
  else
    state=DOWN
  fi
  echo "$(date '+%F %T') $state $url (HTTP $code)" | tee -a "$LOG_FILE"
  (( i < count )) && sleep "$interval"
done

echo "Availability: $(( 100 * up / count ))% ($up/$count checks up)" | tee -a "$LOG_FILE"
(( up == count ))
#!/usr/bin/env bash
set -uo pipefail
failed=0
for service in rsyslog azuremonitoragent; do
  if ! systemctl list-unit-files "${service}.service" --no-legend 2>/dev/null | grep -q "${service}.service"; then
    echo "UNKNOWN $service: unit not installed"; continue
  fi
  state="$(systemctl is-active "$service" 2>/dev/null || true)"
  echo "$service: ${state:-unknown}"
  [[ "$state" == active ]] || failed=1
done
printf '
Disk usage for /var/log and /var/spool/rsyslog:
'
df -h /var/log /var/spool/rsyslog 2>/dev/null || true
printf '
Listening syslog sockets:
'
if command -v ss >/dev/null 2>&1; then ss -lntup 2>/dev/null | grep -E '(:514[[:space:]]|:514$)' || true; fi
printf '
Note: AMA may be intentionally stopped; investigate before restarting.
'
exit "$failed"

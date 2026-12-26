#!/usr/bin/env bash
# Read-only checks. Never restart services or modify production config.
set -uo pipefail
fail=0
check() { if "$@"; then printf 'PASS: %s\n' "$*"; else printf 'FAIL: %s\n' "$*" >&2; fail=1; fi; }
for bin in rsyslogd logrotate systemctl df; do
  if command -v "$bin" >/dev/null 2>&1; then echo "FOUND: $bin"; else echo "MISSING: $bin"; fail=1; fi
done
if command -v rsyslogd >/dev/null 2>&1 && [[ -f /etc/rsyslog.conf ]]; then
  check rsyslogd -N1 -f /etc/rsyslog.conf
fi
for dir in /data/syslog /data/rsyslog-queue; do
  if [[ -d "$dir" ]]; then df -h -- "$dir"; else echo "INFO: optional directory not present: $dir"; fi
done
if command -v systemctl >/dev/null 2>&1; then
  systemctl is-active rsyslog || true
  systemctl is-active azuremonitoragent || true
fi
exit "$fail"

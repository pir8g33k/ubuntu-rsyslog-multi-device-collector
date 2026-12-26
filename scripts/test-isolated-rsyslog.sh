#!/usr/bin/env bash
# Syntax-only isolated configuration check; no listener or service changes.
set -euo pipefail
conf="${1:-configs/integration/isolated-smoke.conf.example}"
if ! command -v rsyslogd >/dev/null 2>&1; then echo 'rsyslogd missing' >&2; exit 2; fi
[[ -f "$conf" ]] || { echo "Missing config: $conf" >&2; exit 2; }
rsyslogd -N1 -f "$conf"
echo 'PASS: isolated rsyslog syntax'

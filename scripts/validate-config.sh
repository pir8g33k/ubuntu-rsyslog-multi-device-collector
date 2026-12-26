#!/usr/bin/env bash
set -uo pipefail
CONFIG="${1:-/etc/rsyslog.conf}"
if ! command -v rsyslogd >/dev/null 2>&1; then echo "ERROR: rsyslogd not installed; syntax check unavailable" >&2; exit 2; fi
if [[ ! -r "$CONFIG" ]]; then echo "ERROR: unreadable config: $CONFIG" >&2; exit 2; fi
echo "Validating $CONFIG (no restart or configuration changes)"
rsyslogd -N1 -f "$CONFIG"

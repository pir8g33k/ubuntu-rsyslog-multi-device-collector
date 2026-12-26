#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
for f in "$ROOT"/scripts/*.sh; do bash -n "$f"; done
echo 'PASS: shell syntax'
if command -v git >/dev/null 2>&1 && git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  for path in customers/vitasoy/private.conf exports/live.conf backups/raw.conf; do
    if ! git -C "$ROOT" -c core.excludesfile="$ROOT/.gitignore" check-ignore --no-index -q "$path"; then
      echo "FAIL: .gitignore does not exclude $path" >&2; exit 1
    fi
  done
  echo 'PASS: sensitive paths excluded by .gitignore'
fi
echo 'NOTE: rsyslog syntax must be tested on a host with rsyslogd installed.'

#!/usr/bin/env bash
set -euo pipefail
DEST="${1:-}"
if [[ -z "$DEST" ]]; then echo "Usage: $0 /secure/path/export-directory" >&2; exit 2; fi
umask 077
mkdir -p "$DEST"
DEST="$(realpath "$DEST")"
if [[ "$DEST" == *'/ubuntu-rsyslog-sentinel-collector/'* || "$DEST" == */ubuntu-rsyslog-sentinel-collector ]]; then
  echo "ERROR: export outside repository to avoid accidental commit" >&2; exit 2
fi
[[ -r /etc/rsyslog.conf ]] || { echo 'ERROR: cannot read /etc/rsyslog.conf; run with appropriate permissions' >&2; exit 2; }
cp -a /etc/rsyslog.conf "$DEST/"
if [[ -d /etc/rsyslog.d ]]; then cp -a /etc/rsyslog.d "$DEST/"; fi
if [[ -d /etc/logrotate.d ]]; then
  mkdir -p "$DEST/logrotate.d"
  for f in /etc/logrotate.d/rsyslog /etc/logrotate.d/remote-syslog; do
    [[ ! -f "$f" ]] || cp -a "$f" "$DEST/logrotate.d/"
  done
fi
printf 'Exported live configuration to %s
Treat as sensitive; redact before sharing.
' "$DEST"

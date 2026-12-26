#!/usr/bin/env bash
set -euo pipefail
archive_root="${1:-/data/syslog}"
if [[ ! -d "$archive_root" ]]; then echo "ERROR: archive root missing: $archive_root" >&2; exit 2; fi
df -h -- "$archive_root"
du -sh -- "$archive_root"
if ! systemctl list-timers --all rsyslog-archive-rotate.timer --no-pager; then
  echo 'WARNING: rotation timer not found or cannot be queried' >&2
fi
if systemctl is-failed --quiet rsyslog-archive-rotate.service; then
  echo 'ERROR: rotation service failed' >&2; exit 1
fi

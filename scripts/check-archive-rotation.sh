#!/usr/bin/env bash
set -euo pipefail
printf 'Archive disk usage (read-only):\n'
df -h /data/syslog 2>/dev/null || true
printf '\nArchive size:\n'
du -sh /data/syslog 2>/dev/null || true
printf '\nTimer state:\n'
systemctl list-timers --all rsyslog-archive-rotate.timer --no-pager 2>/dev/null || true
printf '\nRecent rotation logs:\n'
journalctl -u rsyslog-archive-rotate.service -n 20 --no-pager 2>/dev/null || true

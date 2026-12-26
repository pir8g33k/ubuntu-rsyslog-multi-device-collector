#!/usr/bin/env bash
set -Eeuo pipefail
[[ $(id -u) -eq 0 ]] || { echo 'Run as root' >&2; exit 1; }
. /etc/os-release
printf 'OS: %s %s\n' "$ID" "$VERSION_ID"
mountpoint -q /data && echo 'PASS: /data mounted' || { echo 'FAIL: /data not mounted'; exit 1; }
for dir in /data/syslog /data/rsyslog-queue; do
  if [[ -d $dir && ! -L $dir ]]; then stat -c 'PASS: %n %U:%G %a' "$dir"; else echo "FAIL: $dir missing or symlink"; exit 1; fi
done
command -v rsyslogd >/dev/null || { echo 'FAIL: rsyslogd missing'; exit 1; }
rsyslogd -N1 -f /etc/rsyslog.conf
systemctl is-active rsyslog || true
ss -lntup | grep -E ':(514|28330)\b' || true
echo 'NOTE: listener visibility does not prove device receipt, AMA forwarding, or Sentinel ingestion.'

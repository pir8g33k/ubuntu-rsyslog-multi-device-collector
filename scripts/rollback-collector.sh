#!/usr/bin/env bash
# Restores configuration saved by deploy-collector.sh. No queue/archive deletion.
set -Eeuo pipefail
APPLY=0
while (($#)); do
 case "$1" in --apply) APPLY=1; shift;; *) echo 'Usage: sudo bash scripts/rollback-collector.sh [--apply]' >&2; exit 2;; esac
done
[[ $EUID -eq 0 ]] || { echo 'ERROR: root required' >&2; exit 1; }
POINTER=/var/lib/rsyslog-deploy-last-backup
[[ -f $POINTER && ! -L $POINTER ]] || { echo 'ERROR: no recorded deployment backup' >&2; exit 1; }
BACKUP=$(cat "$POINTER")
[[ $BACKUP == /var/backups/rsyslog-deploy.* && -d $BACKUP/rsyslog.d && -f $BACKUP/rsyslog.conf ]] || { echo 'ERROR: backup invalid' >&2; exit 1; }
echo "Rollback source: $BACKUP"
if (( ! APPLY )); then echo 'DRY RUN: no changes. Use --apply on disposable VM after review.'; exit 0; fi
# Save current configuration separately before replacement.
CURRENT=$(mktemp -d /var/backups/rsyslog-pre-rollback.XXXXXXXX)
chmod 0700 "$CURRENT"
cp -a /etc/rsyslog.conf "$CURRENT/rsyslog.conf"
cp -a /etc/rsyslog.d "$CURRENT/rsyslog.d"
# Check unknown drop-ins before modifying the live configuration.
# Only restore previous drop-ins; refuse if unknown additions are present.
for file in /etc/rsyslog.d/*; do
 [[ -e $file ]] || continue
 [[ $(basename "$file") == 50-generated-collector.conf || -e $BACKUP/rsyslog.d/$(basename "$file") ]] || { echo "ERROR: unexpected drop-in $file; no changes made" >&2; exit 1; }
done
cp -a "$BACKUP/rsyslog.conf" /etc/rsyslog.conf
rm -f /etc/rsyslog.d/50-generated-collector.conf
cp -a "$BACKUP/rsyslog.d/." /etc/rsyslog.d/
if ! rsyslogd -N1 -f /etc/rsyslog.conf; then
 echo "ERROR: restored syntax invalid; inspect $CURRENT and $BACKUP before restarting" >&2; exit 1
fi
systemctl restart rsyslog
systemctl is-active --quiet rsyslog || { echo 'ERROR: service not active; manual recovery required' >&2; exit 1; }
echo "Rollback completed. Pre-rollback snapshot: $CURRENT"

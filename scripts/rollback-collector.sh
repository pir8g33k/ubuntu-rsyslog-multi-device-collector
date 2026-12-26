#!/usr/bin/env bash
# Update 07: disposable Ubuntu VM rollback; no archive or queue deletion.
set -Eeuo pipefail
umask 077
APPLY=0; ACK=0
POINTER=/var/lib/rsyslog-deploy-last-backup
fail(){ echo "ERROR: $*" >&2; exit 1; }
while (($#)); do
 case "$1" in
 --apply) APPLY=1; shift;;
 --ack-disposable-vm) ACK=1; shift;;
 *) fail 'Usage: rollback-collector.sh [--apply --ack-disposable-vm]';;
 esac
done
[[ $EUID -eq 0 ]] || fail 'root required'
[[ -f $POINTER && ! -L $POINTER ]] || fail 'backup pointer missing'
BACKUP=$(cat "$POINTER")
[[ $BACKUP =~ ^/var/backups/rsyslog-deploy\.[A-Za-z0-9]+$ ]] || fail 'invalid backup path'
[[ -d $BACKUP/rsyslog.d && -f $BACKUP/rsyslog.conf && -f $BACKUP/SHA256SUMS ]] || fail 'incomplete backup'
if find "$BACKUP" -type l -print -quit | grep -q .; then fail 'backup contains symlinks'; fi
( cd "$BACKUP" && sha256sum -c SHA256SUMS ) || fail 'backup integrity failure'
[[ -f /etc/rsyslog.conf && -d /etc/rsyslog.d ]] || fail 'live config missing'
cmp -s "$BACKUP/rsyslog.conf" /etc/rsyslog.conf || fail 'main config changed'
for file in /etc/rsyslog.d/*; do
 [[ -e $file || -L $file ]] || continue
 name=${file##*/}
 [[ $name == 50-generated-collector.conf || -f $BACKUP/rsyslog.d/$name ]] || fail "unknown drop-in: $name"
done
for file in "$BACKUP"/rsyslog.d/*; do
 [[ -e $file ]] || continue
 name=${file##*/}
 cmp -s "$file" "/etc/rsyslog.d/$name" || fail "original drop-in changed: $name"
done
echo "PASS: backup verified: $BACKUP"
if (( ! APPLY )); then echo 'DRY RUN: no changes'; exit 0; fi
(( ACK )) || fail '--ack-disposable-vm required with --apply'
[[ -f /etc/rsyslog.d/50-generated-collector.conf && ! -L /etc/rsyslog.d/50-generated-collector.conf ]] || fail 'generated drop-in missing'
CURRENT=$(mktemp -d /var/backups/rsyslog-pre-rollback.XXXXXXXX)
chmod 0700 "$CURRENT"
cp -a /etc/rsyslog.conf "$CURRENT/rsyslog.conf"
cp -a /etc/rsyslog.d "$CURRENT/rsyslog.d"
rm -- /etc/rsyslog.d/50-generated-collector.conf
if ! rsyslogd -N1 -f /etc/rsyslog.conf; then
 cp -a "$CURRENT/rsyslog.d/50-generated-collector.conf" /etc/rsyslog.d/
 fail "syntax failed; candidate restored; snapshot: $CURRENT"
fi
if ! systemctl restart rsyslog || ! systemctl is-active --quiet rsyslog; then
 fail "restart failed; manual recovery required; snapshot: $CURRENT"
fi
rm -- "$POINTER"
echo "SUCCESS: VM rollback; snapshot: $CURRENT; /data untouched"

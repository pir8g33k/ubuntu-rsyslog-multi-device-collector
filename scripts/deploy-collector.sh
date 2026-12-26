#!/usr/bin/env bash
# Update 07: disposable Ubuntu 24.04 VM only. Not production approved.
set -Eeuo pipefail
umask 077
APPLY=0; ACK=0; CANDIDATE=build/50-generated-collector.conf
TARGET=/etc/rsyslog.d/50-generated-collector.conf
POINTER=/var/lib/rsyslog-deploy-last-backup
fail(){ echo "ERROR: $*" >&2; exit 1; }
while (($#)); do
 case "$1" in
 --apply) APPLY=1; shift;;
 --ack-disposable-vm) ACK=1; shift;;
 --candidate) [[ $# -gt 1 ]] || fail 'missing candidate'; CANDIDATE=$2; shift 2;;
 *) fail 'Usage: deploy-collector.sh [--candidate FILE] [--apply --ack-disposable-vm]';;
 esac
done
[[ $EUID -eq 0 ]] || fail 'root required'
. /etc/os-release
[[ ${ID:-} == ubuntu && ${VERSION_ID:-} == 24.04 ]] || fail 'Ubuntu 24.04 required'
[[ -f $CANDIDATE && ! -L $CANDIDATE ]] || fail 'candidate invalid'
[[ -f /etc/rsyslog.conf && -d /etc/rsyslog.d ]] || fail 'rsyslog config missing'
[[ ! -e $TARGET && ! -L $TARGET && ! -e $POINTER && ! -L $POINTER ]] || fail 'target or previous deployment exists'
mountpoint -q /data || fail '/data not mounted'
[[ -d /data/syslog && -d /data/rsyslog-queue ]] || fail 'storage directories missing'
# Fail closed on existing inputs, forwarding, or rulesets; human review still required.
if grep -REiq 'input[[:space:]]*\(|\$UDPServerRun|\$InputTCPServerRun|omfwd|ruleset[[:space:]]*\(' /etc/rsyslog.conf /etc/rsyslog.d --include='*.conf'; then
 fail 'possible listener/forwarding/ruleset conflict'
fi
if grep -Eiq 'include[[:space:]]*\(|\$IncludeConfig' "$CANDIDATE"; then fail 'candidate includes external config'; fi
rsyslogd -N1 -f "$CANDIDATE" || fail 'candidate syntax invalid'
echo 'PASS: candidate syntax and conservative conflict check'
if (( ! APPLY )); then echo 'DRY RUN: no changes'; exit 0; fi
(( ACK )) || fail '--ack-disposable-vm required with --apply'
BACKUP=$(mktemp -d /var/backups/rsyslog-deploy.XXXXXXXX)
chmod 0700 "$BACKUP"
cp -a /etc/rsyslog.conf "$BACKUP/rsyslog.conf"
cp -a /etc/rsyslog.d "$BACKUP/rsyslog.d"
if find "$BACKUP" -type l -print -quit | grep -q .; then fail "backup symlinks detected: $BACKUP"; fi
( cd "$BACKUP" && find rsyslog.conf rsyslog.d -type f -print0 | sort -z | xargs -0 -r sha256sum > SHA256SUMS )
( cd "$BACKUP" && sha256sum -c SHA256SUMS ) || fail "backup integrity failure: $BACKUP"
install -m 0644 "$CANDIDATE" "$TARGET"
if ! rsyslogd -N1 -f /etc/rsyslog.conf; then
 rm -f -- "$TARGET"; fail "integrated syntax failed; candidate removed; backup: $BACKUP"
fi
if ! systemctl restart rsyslog || ! systemctl is-active --quiet rsyslog; then
 rm -f -- "$TARGET"
 fail "service restart failed; candidate removed; manually recover using $BACKUP"
fi
printf '%s\n' "$BACKUP" > "${POINTER}.tmp"
chmod 0600 "${POINTER}.tmp"
mv -n -- "${POINTER}.tmp" "$POINTER"
echo "SUCCESS: VM deployment; backup: $BACKUP. Verify log flow separately."

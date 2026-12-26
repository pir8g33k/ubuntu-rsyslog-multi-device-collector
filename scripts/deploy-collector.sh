#!/usr/bin/env bash
# v0.8.0 experimental deployment: fresh disposable Ubuntu 24.04 only.
set -Eeuo pipefail
APPLY=0; CANDIDATE=build/50-generated-collector.conf
while (($#)); do
  case "$1" in
    --apply) APPLY=1; shift;;
    --candidate) [[ $# -gt 1 ]] || exit 2; CANDIDATE=$2; shift 2;;
    *) echo 'Usage: sudo bash scripts/deploy-collector.sh [--candidate FILE] [--apply]' >&2; exit 2;;
  esac
done
[[ $EUID -eq 0 ]] || { echo 'ERROR: root required' >&2; exit 1; }
. /etc/os-release
[[ $ID == ubuntu && $VERSION_ID == 24.04 ]] || { echo 'ERROR: Ubuntu 24.04 only' >&2; exit 1; }
[[ -f $CANDIDATE && ! -L $CANDIDATE ]] || { echo 'ERROR: candidate missing or symlink' >&2; exit 1; }
mountpoint -q /data || { echo 'ERROR: /data is not a mounted filesystem' >&2; exit 1; }
[[ -d /data/syslog && -d /data/rsyslog-queue ]] || { echo 'ERROR: /data directories missing' >&2; exit 1; }
[[ -f /etc/rsyslog.conf ]] || { echo 'ERROR: existing rsyslog.conf missing' >&2; exit 1; }
TARGET=/etc/rsyslog.d/50-generated-collector.conf
[[ ! -e $TARGET && ! -L $TARGET ]] || { echo 'ERROR: target already exists; refusing overwrite' >&2; exit 1; }
# Conservative conflict check: refuses any existing remote inputs or forwarding actions.
if grep -REiq 'input\(|\$UDPServerRun|\$InputTCPServerRun|type="omfwd"|ruleset\(name="remoteDevices"' /etc/rsyslog.conf /etc/rsyslog.d --include='*.conf' 2>/dev/null; then
  echo 'ERROR: existing input, remoteDevices ruleset or omfwd action found. Manual review required.' >&2; exit 1
fi
if grep -Eq '^[[:space:]]*include\(' "$CANDIDATE"; then echo 'ERROR: candidate includes external config' >&2; exit 1; fi
command -v rsyslogd >/dev/null || { echo 'ERROR: rsyslogd missing' >&2; exit 1; }
# Stage a complete isolated config to avoid loading the existing global config twice.
STAGE=$(mktemp -d /tmp/rsyslog-deploy.XXXXXXXX)
trap 'rm -rf -- "$STAGE"' EXIT
cp -- "$CANDIDATE" "$STAGE/candidate.conf"
rsyslogd -N1 -f "$STAGE/candidate.conf" >/dev/null
printf 'PASS: candidate syntax validated in isolation. Existing configuration not changed.\n'
if (( ! APPLY )); then echo 'DRY RUN: no installation or restart. Use --apply on a disposable VM after review.'; exit 0; fi
# Preserve a rollback copy outside /data; archive existing rsyslog config and drop-ins.
BACKUP_DIR=$(mktemp -d /var/backups/rsyslog-deploy.XXXXXXXX)
chmod 0700 "$BACKUP_DIR"
cp -a /etc/rsyslog.conf "$BACKUP_DIR/rsyslog.conf"
cp -a /etc/rsyslog.d "$BACKUP_DIR/rsyslog.d"
printf '%s\n' "$BACKUP_DIR" > /var/lib/rsyslog-deploy-last-backup.tmp
chmod 0600 /var/lib/rsyslog-deploy-last-backup.tmp
install -m 0644 "$CANDIDATE" "$TARGET"
if ! rsyslogd -N1 -f /etc/rsyslog.conf; then
  rm -f -- "$TARGET"
  echo 'ERROR: integrated validation failed. Candidate removed; service untouched.' >&2
  exit 1
fi
# Only activate after integrated syntax passes.
if ! systemctl restart rsyslog || ! systemctl is-active --quiet rsyslog; then
  rm -f -- "$TARGET"
  systemctl restart rsyslog || true
  echo 'ERROR: restart failed; candidate removed and previous service restart attempted. Inspect immediately.' >&2
  exit 1
fi
mv /var/lib/rsyslog-deploy-last-backup.tmp /var/lib/rsyslog-deploy-last-backup
printf 'SUCCESS: installed %s; backup at %s\n' "$TARGET" "$BACKUP_DIR"
printf 'NOTE: check actual listeners, archive writing and AMA/Sentinel ingestion separately.\n'

#!/usr/bin/env bash
set -Eeuo pipefail

# Safe v0.8.0 bootstrap: preflight by default, explicit --apply for filesystem/package changes.
usage(){ echo "Usage: sudo bash scripts/install-collector.sh [--apply] [--config PATH]"; }

APPLY=0
CONFIG=configs/collector.env.example

while (($#)); do
  case "$1" in
    --apply) APPLY=1; shift;;
    --config) [[ $# -ge 2 ]] || { usage; exit 2; }; CONFIG=$2; shift 2;;
    *) usage; exit 2;;
  esac
done

[[ $(id -u) -eq 0 ]] || { echo 'ERROR: run as root' >&2; exit 1; }
[[ -r /etc/os-release ]] || { echo 'ERROR: cannot detect OS' >&2; exit 1; }

. /etc/os-release

[[ ${ID:-} == ubuntu && ${VERSION_ID:-} == 24.04 ]] || {
  echo 'ERROR: Ubuntu 24.04 required' >&2
  exit 1
}

[[ -f $CONFIG ]] || { echo "ERROR: config not found: $CONFIG" >&2; exit 1; }

# Parse only approved key=value pairs. Never source operator input as shell code.
ARCHIVE_ROOT=''
QUEUE_ROOT=''
SYSLOG_UDP_PORT=''
SYSLOG_TCP_PORT=''
AMA_FORWARD_HOST=''
AMA_FORWARD_PORT=''

while IFS= read -r line || [[ -n $line ]]; do
  [[ $line =~ ^[[:space:]]*(#|$) ]] && continue
  [[ $line =~ ^([A-Z_]+)=(.*)$ ]] || {
    echo 'ERROR: invalid config line' >&2
    exit 1
  }

  key=${BASH_REMATCH[1]}
  val=${BASH_REMATCH[2]}

  case $key in
    ARCHIVE_ROOT|QUEUE_ROOT|SYSLOG_UDP_PORT|SYSLOG_TCP_PORT|AMA_FORWARD_HOST|AMA_FORWARD_PORT)
      printf -v "$key" '%s' "$val"
      ;;
    *)
      echo "ERROR: unknown setting: $key" >&2
      exit 1
      ;;
  esac
done < "$CONFIG"

# This first deployment milestone deliberately supports the standard /data paths only.
[[ $ARCHIVE_ROOT == /data/syslog && $QUEUE_ROOT == /data/rsyslog-queue ]] || {
  echo 'ERROR: only standard /data paths supported in bootstrap' >&2
  exit 1
}

[[ $SYSLOG_UDP_PORT == 514 &&
   $SYSLOG_TCP_PORT == 514 &&
   $AMA_FORWARD_HOST == 127.0.0.1 &&
   $AMA_FORWARD_PORT == 28330 ]] || {
  echo 'ERROR: unexpected reference parameters' >&2
  exit 1
}

mountpoint -q /data || {
  echo 'ERROR: /data must be a separate mounted filesystem' >&2
  exit 1
}

[[ $(findmnt -n -o OPTIONS --target /data) != *ro* ]] || {
  echo 'ERROR: /data appears read-only' >&2
  exit 1
}

[[ -d /data ]] || exit 1

for dir in "$ARCHIVE_ROOT" "$QUEUE_ROOT"; do
  [[ ! -L $dir ]] || {
    echo "ERROR: symlink not permitted: $dir" >&2
    exit 1
  }
done

printf 'PASS: Ubuntu 24.04 and mounted /data verified\n'
printf 'Plan: install rsyslog; create %s and %s; no live config deployment\n' "$ARCHIVE_ROOT" "$QUEUE_ROOT"

if (( ! APPLY )); then
  echo 'DRY RUN: no changes made. Use --apply to provision.'
  exit 0
fi

command -v apt-get >/dev/null || {
  echo 'ERROR: apt-get missing' >&2
  exit 1
}

DEBIAN_FRONTEND=noninteractive apt-get install -y rsyslog

# Avoid changing existing ownership or permissions; refuse existing unexpected paths.
for dir in "$ARCHIVE_ROOT" "$QUEUE_ROOT"; do
  if [[ ! -e $dir ]]; then
    install -d -m 0750 -o root -g root "$dir"
  fi
done

rsyslogd -N1 -f /etc/rsyslog.conf

printf 'PASS: bootstrap provisioned. Existing rsyslog configuration unchanged.\n'
printf 'NEXT: review device-routing, archive and AMA rules before activating them.\n'
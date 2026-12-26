#!/usr/bin/env bash
# Read-only queue storage check; size is NOT queue depth.
set -uo pipefail
DIR="${1:-/data/rsyslog-queue}"
if [[ ! -d "$DIR" ]]; then echo "UNKNOWN: queue directory not found: $DIR" >&2; exit 2; fi
if [[ ! -r "$DIR" ]]; then echo "UNKNOWN: queue directory unreadable: $DIR" >&2; exit 2; fi
printf 'Queue directory: %s
' "$DIR"
du -sh -- "$DIR" || exit 2
df -h -- "$DIR" || exit 2
printf 'Queue file count (not message depth): '
find "$DIR" -type f -print 2>/dev/null | wc -l
printf 'NOTE: directory bytes are not message count; verify rsyslog configuration and downstream ingestion independently.
'

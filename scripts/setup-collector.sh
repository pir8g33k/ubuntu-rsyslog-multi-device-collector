#!/usr/bin/env bash
# v0.8.0 Update 05: read-only orchestration and health summary.
# Does not install, activate, restart, or delete anything.
set -uo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
if [[ ${1:-} == --help ]]; then
  echo 'Usage: bash scripts/setup-collector.sh [--health]'; exit 0
fi
if [[ $# -gt 1 || ( $# -eq 1 && $1 != --health ) ]]; then
  echo 'ERROR: only --health is supported; no apply mode exists' >&2; exit 2
fi
fail=0
report() { printf '\n== %s ==\n' "$1"; }
report 'Deployment readiness (read-only)'
if [[ -r /etc/os-release ]]; then
  . /etc/os-release
  echo "OS: ${ID:-unknown} ${VERSION_ID:-unknown}"
  [[ ${ID:-} == ubuntu && ${VERSION_ID:-} == 24.04 ]] || { echo 'WARNING: target is Ubuntu 24.04'; fail=1; }
else echo 'WARNING: cannot inspect OS'; fail=1; fi
if mountpoint -q /data; then
  echo 'PASS: /data is mounted'
  df -h /data || fail=1
else echo 'WARNING: /data is not mounted'; fail=1; fi
for d in /data/syslog /data/rsyslog-queue; do
  if [[ -d $d && ! -L $d ]]; then echo "PASS: directory exists: $d";
  else echo "WARNING: missing or symlink: $d"; fail=1; fi
done
for f in scripts/install-collector.sh scripts/generate-collector-config.sh scripts/deploy-collector.sh scripts/rollback-collector.sh scripts/verify-deployment.sh retention/date-stamped/retention.py; do
  if [[ -f $ROOT/$f ]]; then echo "FOUND: $f"; else echo "MISSING: $f"; fail=1; fi
done
report 'Existing read-only preflight'
if [[ -f $ROOT/scripts/preflight-collector.sh ]]; then
  bash "$ROOT/scripts/preflight-collector.sh" || { echo 'WARNING: preflight returned nonzero'; fail=1; }
fi
if [[ ${1:-} == --health ]]; then
  report 'Services (AMA may be intentionally absent or stopped)'
  bash "$ROOT/scripts/check-services.sh" || { echo 'WARNING: service check returned nonzero'; fail=1; }
  report 'Queue storage (bytes are not queue depth)'
  bash "$ROOT/scripts/check-queues.sh" || { echo 'WARNING: queue check returned nonzero'; fail=1; }
  report 'Archive storage and fixed-name rotation timer'
  bash "$ROOT/scripts/check-archive-rotation-v2.sh" || { echo 'WARNING: archive check returned nonzero'; fail=1; }
  echo 'NOTE: fixed-name rotation timer is distinct from date-stamped retention timer.'
fi
report 'Next steps (manual review only)'
echo '1. Review generated config and existing listener/forwarding conflicts.'
echo '2. Validate staged rsyslog config on a disposable Ubuntu VM.'
echo '3. Review dry-run retention, rollback, AMA listener and DCR mapping.'
echo '4. Activate only under a separately reviewed change procedure.'
echo 'NOTE: no configuration generated or activated by this script.'
exit "$fail"

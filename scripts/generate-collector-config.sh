#!/usr/bin/env bash
# v0.8.0 development candidate: generate for review only; never activate.
set -Eeuo pipefail
usage() { echo 'Usage: bash scripts/generate-collector-config.sh [--output PATH]'; }
OUTPUT=build/50-generated-collector.conf
while (($#)); do
  case "$1" in
    --output) [[ $# -ge 2 ]] || { usage; exit 2; }; OUTPUT=$2; shift 2 ;;
    *) usage; exit 2 ;;
  esac
done
[[ -n "$OUTPUT" && "$OUTPUT" != -* && "$OUTPUT" != /etc/* && "$OUTPUT" != *'/../'* ]] || { echo 'Invalid output path' >&2; exit 2; }
[[ ! -e "$OUTPUT" && ! -L "$OUTPUT" ]] || { echo "Refusing to overwrite: $OUTPUT" >&2; exit 1; }
mkdir -p -- "$(dirname -- "$OUTPUT")"
(umask 077; cat > "$OUTPUT" <<'RSYSLOG'
# v0.8.0 candidate: isolated generated config, not for direct deployment.
# One archive per observed sender IP. IP is NOT proof of device type.
# Validate source IP mapping and spoofing controls before production use.
# Do not combine with existing remoteDevices listeners or forwarding actions.
global(workDirectory="/data/rsyslog-queue")
module(load="imudp")
module(load="imtcp")

# secpath-replace sanitizes property output for use in a filesystem path.
# Source IP separates device archives without trusting device-supplied HOSTNAME.
template(name="GeneratedDeviceArchive" type="string"
         string="/data/syslog/by-source/%fromhost-ip:::secpath-replace%/%$YEAR%-%$MONTH%-%$DAY%.log")

ruleset(name="remoteDevices") {
    action(type="omfile" dynaFile="GeneratedDeviceArchive"
           createDirs="on" dirCreateMode="0750" fileCreateMode="0640")
    action(
        name="forward_device_to_ama"
        type="omfwd"
        target="127.0.0.1"
        port="28330"
        protocol="tcp"
        template="RSYSLOG_SyslogProtocol23Format"
        action.resumeRetryCount="-1"
        queue.type="LinkedList"
        queue.filename="device-to-ama"
        queue.saveOnShutdown="on"
    )
}
input(type="imudp" port="514" ruleset="remoteDevices")
input(type="imtcp" port="514" ruleset="remoteDevices")
RSYSLOG
)
echo "Generated: $OUTPUT"
echo 'REVIEW ONLY: no service changes. Device types require an explicit approved sender inventory.'

# v0.8.0 configuration generator: per-source archives

This is a **development candidate**. It does not deploy or restart rsyslog.

Copy `generate-collector-config.sh` to `scripts/generate-collector-config.sh` and replace the earlier draft. Copy this document to `docs/generator-instructions.md`.

On a disposable Ubuntu 24.04 VM, from the repository root:

```bash
bash scripts/generate-collector-config.sh
cat build/50-generated-collector.conf
```

The output is intentionally created only once. To regenerate, inspect and remove the previous **build output**, not production configuration or queue files.

## Archive routing

- Archives are separated by observed sender IP: `/data/syslog/by-source/<sender-ip>/YYYY-MM-DD.log`.
- The rsyslog `secpath-replace` property option is used to make the sender property suitable for a path.
- This supports FortiGate, WatchGuard, ESXi, vCenter and Linux senders without hard-coded customer identities, but **does not identify or label their device types**. A reviewed mapping of approved source IPs to device categories is still required before type-based folders can be generated.
- NAT or relay forwarding can collapse multiple devices under one observed IP. UDP source identity is not authenticated; restrict inputs to approved networks and verify source mapping.
- Daily date-stamped archives should use date-stamped retention, not fixed-name hourly logrotate on the same files.

## Pre-deployment checks

1. Verify a separately mounted `/data`, writable archive/queue paths, rsyslog permissions and AppArmor policy.
2. Ensure no existing `remoteDevices` ruleset, duplicate port 514 listeners, or second forwarding action exists.
3. Verify the actual local AMA listener on `127.0.0.1:28330` and the DCR/AMA pipeline before enabling forwarding.
4. Stage and syntax-check the generated config on a disposable Ubuntu host with `rsyslogd -N1`. Bash syntax validation alone is insufficient.
5. Review backup, rollback, device classification, rotation/retention, and monitoring integration before any activation.

No production deployment or Sentinel ingestion is claimed. The v0.7.0 tag and tests remain unchanged.

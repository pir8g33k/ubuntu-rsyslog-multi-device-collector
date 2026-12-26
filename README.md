# ubuntu-rsyslog-sentinel-collector

**Repository:** [pir8g33k/ubuntu-rsyslog-sentinel-collector](https://github.com/pir8g33k/ubuntu-rsyslog-sentinel-collector)

> Production-oriented Ubuntu rsyslog configuration for collecting FortiGate, WatchGuard, VMware ESXi, and vCenter logs, featuring local archiving, persistent queues, hourly log rotation, and Microsoft Sentinel integration.

This repository provides **sanitized reference templates** for Ubuntu rsyslog and Microsoft Sentinel / Azure Monitor Agent (AMA). It is **not** an export of a verified production system. Persistent queue and hourly log rotation configurations described in the repository summary are **planned capabilities, not implemented in the current templates**; do not enable in production without adding and testing them.

## Scope

- Remote UDP/TCP syslog intake on port 514 (allowlist trusted device IPs).
- Local per-host, date-based archives and optional upstream forwarding patterns.
- Read-only validation of rsyslog, AMA service state, ports and disk.
- Safe export of live rsyslog configuration to a protected path outside Git.
- Deployment, troubleshooting and rollback guidance.

**Out of scope:** automatic AMA/DCR creation, CEF parser setup, production credentials, HA state determination, and automatic restart of services.

## Layout

- `configs/rsyslog.conf`: illustrative minimal top-level rsyslog configuration, **not a replacement** for Ubuntu defaults.
- `configs/rsyslog.d/`: remote listeners, routing/archive, and disabled forwarding examples.
- `scripts/validate-repo.sh`: shell syntax and gitignore checks.
- `scripts/validate-config.sh`: actual rsyslog syntax validation on a collector.
- `scripts/check-services.sh`: service, disk, and listener inspection.
- `scripts/export-config.sh`: secure backup of live configuration.
- `logrotate/`: optional fixed-file rotation example.
- `customers/vitasoy/`: sanitized customer overlay, no production values.
- `docs/`: installation, troubleshooting and recovery.

## Clone the repository

```bash
git clone https://github.com/pir8g33k/ubuntu-rsyslog-sentinel-collector.git
cd ubuntu-rsyslog-sentinel-collector
```

## Quick start (safe, read-only)

```bash
bash scripts/validate-repo.sh
sudo bash scripts/validate-config.sh /etc/rsyslog.conf
bash scripts/check-services.sh
sudo bash scripts/export-config.sh /root/rsyslog-export-$(date +%Y%m%d)
```

The export directory must be outside this Git repository. Protect exports as confidential and **never commit them**. The export script copies only rsyslog configuration and selected logrotate files, not AMA/DCR state, certificates, or entire runtime configuration.

## Deployment notes

1. Read [installation](docs/installation.md) and inventory the live collector first.
2. Retain distribution-provided `/etc/rsyslog.conf` and AMA-created configuration. Copy and adapt only required fragments.
3. Ensure `remoteDevices` ruleset and `imudp`/`imtcp` inputs are configured together and parse correctly; avoid duplicate listeners and duplicate forwarding actions.
4. Configure network allowlists, disk quotas, archive retention, and AppArmor as required.
5. Run `rsyslogd -N1` before any service change; validate packet arrival, local archive, AMA, and Sentinel independently.
6. For FortiGate CEF versus Syslog, verify DCR facility routing and avoid dual ingestion. Filtering should be narrow enough to preserve VMware and WatchGuard visibility.

## Monitoring and operational cautions

- `systemctl is-active` reports service state, **not** successful cloud ingestion.
- The archive template uses `%HOSTNAME%` from incoming messages. A malicious or malformed sender may influence archive paths; use trusted sources and harden path handling before production.
- The example archive uses date-stamped filenames. The included logrotate example applies only to fixed `current.log` paths; implement separate retention for date-stamped files.
- TCP 514 is plain syslog, not encrypted. Use network segmentation or configure authenticated TLS forwarding for untrusted networks.
- For AMA intentionally stopped during ingestion-cap remediation, do not automatically restart it.

## Validation evidence checklist

- [ ] `rsyslogd -N1` passes on the actual collector.
- [ ] Listener port and network allowlist confirmed.
- [ ] Messages arrive from each expected device, including both FortiGate HA members.
- [ ] Local archives are written with correct permissions and capacity.
- [ ] AMA state and DCR associations reviewed.
- [ ] `Syslog` and `CommonSecurityLog` ingestion checked without duplication.
- [ ] Retention, disk alerts, and rollback tested.

## Security and contribution policy

Never commit raw logs, customer addresses, hostnames, secrets, exported production configurations or unredacted screenshots. Use `.example` templates and reserved documentation addresses (`192.0.2.0/24`, `example.invalid`). Review all changes and test in a non-production collector before rollout.

## Implementation status

| Capability | Current state |
|---|---|
| UDP/TCP 514 listener templates | Example only; validate against live collector |
| Per-host date-based local archives | Example only; retention policy required |
| Persistent disk-assisted queues | Not yet implemented in supplied templates |
| Hourly log rotation | Not yet implemented; included example is daily rotation for fixed filenames |
| Microsoft Sentinel / AMA integration | Validation guidance only; no automated DCR deployment |
| Customer-specific Vitasoy overlay | Sanitized illustrative examples only |

## License

No license granted by default. Add a suitable LICENSE file before publishing for public reuse.

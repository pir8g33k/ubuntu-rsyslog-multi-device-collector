# ubuntu-rsyslog-sentinel-collector

**Repository:** [pir8g33k/ubuntu-rsyslog-sentinel-collector](https://github.com/pir8g33k/ubuntu-rsyslog-sentinel-collector)

> Production-oriented Ubuntu rsyslog reference configurations for collecting FortiGate, WatchGuard, VMware ESXi, and vCenter logs, featuring local archiving, persistent queues, hourly log rotation, and Microsoft Sentinel integration.

## Overview

This repository provides sanitized, reusable configuration templates, operational scripts, and technical documentation for building and maintaining an Ubuntu-based rsyslog collector integrated with Microsoft Sentinel.

The architecture is based on practical deployment and troubleshooting experience involving FortiGate, WatchGuard, VMware ESXi, VMware vCenter, Azure Monitor Agent (AMA), and Microsoft Sentinel.

The repository focuses on:

- Reliable Syslog and CEF collection
- Local log archiving
- Persistent disk-assisted forwarding queues
- Disk capacity management
- Hourly log rotation and retention
- Collector health monitoring
- Microsoft Sentinel integration
- Troubleshooting and recovery
- Configuration backup and validation

**Important:** This repository contains sanitized reference configurations. It is not a verified export of a production collector.

Features must be validated against the target Ubuntu environment before production deployment.

---

## 1. Scope

### Supported log sources

The architecture is designed to support:

| Source | Log format | Collection method |
|---|---|---|
| FortiGate | Syslog / CEF | UDP/TCP Syslog |
| WatchGuard Firebox | Syslog | UDP/TCP Syslog |
| VMware ESXi | Syslog | Remote Syslog |
| VMware vCenter | Syslog | Remote Syslog |
| Ubuntu/Linux | Syslog | Local or remote rsyslog |

Actual transport protocols and log formats depend on the source device configuration.

### Supported capabilities

- Remote UDP/TCP Syslog collection
- Local log archiving
- Device-specific routing
- Disk-assisted forwarding queues
- Queue persistence during graceful shutdown
- Queue storage monitoring
- Hourly archive rotation reference templates
- Dedicated systemd rotation scheduling
- Archive compression and retention configuration
- Read-only archive rotation inspection
- Disk capacity inspection
- Configuration validation
- Configuration backup
- Microsoft Sentinel ingestion troubleshooting
- Recovery and rollback documentation

### Out of scope

The repository does not automatically:

- Install or configure Azure Monitor Agent
- Create Microsoft Sentinel Data Collection Rules
- Configure Azure Arc
- Deploy CEF parsers
- Restart production services
- Modify firewall configurations
- Determine FortiGate HA active/standby roles
- Manage customer infrastructure
- Guarantee end-to-end log delivery

---

## 2. Repository Structure

```text
ubuntu-rsyslog-sentinel-collector/
|
|-- README.md
|-- CHANGELOG.md
|-- .gitignore
|-- .gitattributes
|
|-- configs/
|   |-- rsyslog.conf
|   |
|   `-- rsyslog.d/
|       |-- 20-remote-listeners.conf.example
|       |-- 30-device-routing.conf.example
|       |-- 35-persistent-forwarding-queue.conf.example
|       `-- 40-optional-forwarding.conf.example
|
|-- scripts/
|   |-- validate-repo.sh
|   |-- validate-config.sh
|   |-- check-services.sh
|   |-- check-queues.sh
|   |-- check-archive-rotation.sh
|   `-- export-config.sh
|
|-- logrotate/
|   |-- remote-syslog.example
|   `-- remote-syslog-hourly.example
|
|-- systemd/
|   |-- rsyslog-archive-rotate.service.example
|   `-- rsyslog-archive-rotate.timer.example
|
|-- docs/
|   |-- installation.md
|   |-- troubleshooting.md
|   |-- recovery.md
|   |-- persistent-queues.md
|   |-- queue-recovery.md
|   `-- hourly-log-rotation.md
|
`-- customers/
    `-- vitasoy/
        |-- README.md
        |-- rsyslog.d/
        |   `-- 50-device-classification.conf.example
        `-- monitoring/
            `-- README.example
```

The `customers/` directory contains sanitized examples only.

Production customer configurations, credentials, hostnames, IP addresses, and raw logs must not be committed to a public repository.

---

## 3. Architecture

The reference architecture uses Ubuntu rsyslog as a central collection point.

```text
FortiGate Firewalls
WatchGuard Firewalls
VMware ESXi
VMware vCenter
Linux Servers
        |
        | Syslog / CEF
        | UDP/TCP 514
        v
+----------------------------------+
| Ubuntu rsyslog Collector         |
|                                  |
| Remote Syslog Listeners          |
|             |                    |
|             v                    |
| Device Routing Rules             |
|             |                    |
|       +-----+------+             |
|       |            |             |
|       v            v             |
| +-----------+  +--------------+  |
| | Local Log |  | Persistent   |  |
| | Archives  |  | Forwarding   |  |
| |           |  | Queue        |  |
| | /data/    |  | /data/       |  |
| | syslog/   |  | rsyslog-     |  |
| |           |  | queue/       |  |
| +-----------+  +--------------+  |
|       |               |          |
|       v               |          |
| Hourly Archive        |          |
| Rotation              |          |
| (Optional)            |          |
+-----------------------+----------+
                        |
                        | TCP forwarding
                        v
                Azure Monitor Agent
                        |
                        v
                Data Collection Rules
                        |
                +-------+-------+
                |               |
                v               v
        CommonSecurityLog     Syslog
                |               |
                +-------+-------+
                        |
                        v
                Microsoft Sentinel
```

### Architecture principles

1. Collect device logs through trusted Syslog listeners.
2. Route messages according to device and log format.
3. Archive logs locally when required.
4. Forward appropriate events to Azure Monitor Agent.
5. Use persistent forwarding queues to buffer downstream interruptions.
6. Rotate supported local archive files independently of forwarding queues.
7. Monitor archive growth, queue growth, and available disk capacity.
8. Validate Microsoft Sentinel ingestion separately from collector health.

**Important:** The archive rotation process must never modify or delete files inside `/data/rsyslog-queue`.

The exact forwarding destination, listening ports, rulesets, and queue paths must be verified against the deployed collector.

---

## 4. Clone the Repository

```bash
git clone https://github.com/pir8g33k/ubuntu-rsyslog-sentinel-collector.git

cd ubuntu-rsyslog-sentinel-collector
```

Review the configuration templates and documentation before deploying anything.

---

## 5. Quick Start

### Validate repository scripts

```bash
bash scripts/validate-repo.sh
```

This performs repository-level validation.

It does not validate the active rsyslog configuration.

### Validate the installed rsyslog configuration

```bash
sudo bash scripts/validate-config.sh /etc/rsyslog.conf
```

Alternatively:

```bash
sudo rsyslogd -N1
```

A successful syntax check does not prove that logs are reaching Microsoft Sentinel.

### Check collector services

```bash
bash scripts/check-services.sh
```

The script checks:

- rsyslog service state
- Azure Monitor Agent service state
- Disk usage
- Listening Syslog ports

An active service does not necessarily indicate successful ingestion.

### Inspect persistent queues

```bash
sudo bash scripts/check-queues.sh
```

### Inspect archive rotation

```bash
sudo bash scripts/check-archive-rotation.sh
```

These inspection scripts are intended to be read-only.

They do not enable, disable, restart, or modify production services.

### Export the existing configuration

```bash
sudo bash scripts/export-config.sh \
    /root/rsyslog-export-$(date +%Y%m%d)
```

Keep exported configurations outside the Git repository.

Treat production configuration exports as sensitive information.

---

## 6. Persistent Queue Management

### 6.1 Overview

The repository includes a sanitized reference implementation of a persistent disk-assisted rsyslog forwarding queue.

The design is based on a previous Ubuntu collector deployment where rsyslog forwarded device logs to Azure Monitor Agent.

The forwarding queue helps buffer messages when the downstream destination is temporarily unavailable or unable to process incoming messages quickly enough.

### 6.2 Reference Configuration

The historical forwarding design used:

| Parameter | Reference value |
|---|---|
| Queue type | LinkedList |
| Queue filename | device-to-ama |
| Queue storage | /data/rsyslog-queue |
| Forwarding destination | 127.0.0.1 |
| Forwarding port | 28330 |
| Transport | TCP |
| Retry behavior | Unlimited retries |
| Graceful shutdown persistence | Enabled |

These values describe the historical reference architecture.

They are not guaranteed to match every target collector.

### 6.3 Example Forwarding Action

The repository includes:

```text
configs/rsyslog.d/35-persistent-forwarding-queue.conf.example
```

The reference action is:

```rsyslog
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
```

**Important:**

This example is not a standalone configuration.

It must be integrated into the appropriate existing rsyslog ruleset.

Do not add it alongside an existing forwarding action because that could cause duplicate forwarding.

The queue storage directory must also be configured correctly.

### 6.4 Why Queue Storage Uses /data

The historical deployment initially stored persistent queue files under:

```text
/var/spool/rsyslog/
```

This directory was located on the smaller operating-system filesystem.

During an Azure Monitor Agent interruption, rsyslog continued receiving device logs.

The forwarding queue accumulated messages while the downstream destination was unavailable.

The queue was subsequently migrated to:

```text
/data/rsyslog-queue/
```

The purpose of the migration was to isolate queue growth from the operating-system disk.

This helps reduce the risk of queue accumulation exhausting the root filesystem.

However, queue storage and local archives may still share the same data filesystem.

Therefore, disk capacity monitoring and archive retention remain essential.

### 6.5 Queue Persistence

The configuration uses:

```rsyslog
queue.type="LinkedList"
queue.filename="device-to-ama"
queue.saveOnShutdown="on"
```

A disk-assisted LinkedList queue normally processes messages in memory.

When configured thresholds are reached, messages may be written to disk.

The `queue.saveOnShutdown` setting supports preserving pending messages during a graceful rsyslog shutdown.

It does not guarantee recovery from:

- Sudden power loss
- Filesystem corruption
- Disk exhaustion
- Queue capacity exhaustion
- Upstream UDP packet loss
- Downstream cloud ingestion failures

### 6.6 Queue Monitoring

Use the included script:

```bash
sudo bash scripts/check-queues.sh
```

The default reference queue directory is:

```text
/data/rsyslog-queue
```

The script reports:

- Queue directory size
- Filesystem usage
- Number of files

**Note:** Queue directory size is not equivalent to the number of queued messages.

For authoritative queue-depth monitoring, additional rsyslog statistics instrumentation may be required.

### 6.7 Historical Monitoring Thresholds

The reference deployment used these monitoring thresholds:

| Metric | Warning | Critical |
|---|---|---|
| Queue directory usage | 5 GiB | 10 GiB |
| Queue growth per hour | 1 GiB | 3 GiB/hour |

These are monitoring thresholds.

They do not configure or limit the actual rsyslog queue capacity.

### 6.8 Queue Capacity Planning

Queue capacity should be determined from:

1. Average incoming log volume
2. Peak ingestion rate
3. Expected downstream outage duration
4. Available disk capacity
5. Local archive storage requirements
6. Recovery throughput
7. Required retention and recovery objectives

Do not configure arbitrary queue limits without assessing these factors.

### 6.9 Queue Documentation

See:

- [Persistent Queue Architecture](docs/persistent-queues.md)
- [Queue Recovery Runbook](docs/queue-recovery.md)

---

## 7. Local Log Archiving

The repository includes reference templates for local device log archiving.

The example configuration uses device-based archive paths:

```text
/var/log/remote/
```

The historical deployment used a separate data filesystem:

```text
/data/syslog/
```

Possible archive categories include:

```text
/data/syslog/fortigate/
/data/syslog/watchguard/
/data/syslog/vmware/
```

These are reference directory structures.

Do not assume they exist on every collector.

### Important considerations

- Verify filesystem ownership and permissions.
- Monitor disk and inode utilization.
- Define archive retention requirements.
- Avoid unrestricted archive growth.
- Keep queue files separate from archived logs.
- Protect archives against unauthorized access.
- Confirm whether rsyslog uses fixed-name or date-stamped archive files.

---

## 8. Hourly Log Rotation and Retention

### 8.1 Overview

The repository includes an opt-in hourly log rotation reference implementation for Ubuntu rsyslog collectors.

This feature is intended to help control local archive growth while maintaining separation between archived device logs and persistent forwarding queues.

The implementation uses:

- logrotate
- systemd service
- systemd timer
- Archive compression
- Rotation retention
- Read-only operational inspection

**Status:** Reference implementation added. Production validation pending.

### 8.2 Included Components

| File | Description |
|---|---|
| `logrotate/remote-syslog.example` | Existing daily rotation reference |
| `logrotate/remote-syslog-hourly.example` | Hourly logrotate configuration |
| `systemd/rsyslog-archive-rotate.service.example` | Dedicated rotation service |
| `systemd/rsyslog-archive-rotate.timer.example` | Hourly rotation schedule |
| `scripts/check-archive-rotation.sh` | Read-only rotation inspection |
| `docs/hourly-log-rotation.md` | Deployment, validation, and recovery guide |

### 8.3 Reference Settings

| Setting | Value |
|---|---|
| Rotation frequency | Hourly |
| Rotation count | 168 |
| Approximate retention | 7 days |
| Compression | Enabled |
| Delayed compression | Enabled |
| Archive location | `/data/syslog/` |
| Queue storage | `/data/rsyslog-queue/`, excluded |
| Scheduling | systemd timer |
| Production status | Validation pending |

The `rotate 168` setting retains up to 168 rotated copies per configured log file.

When rotation occurs every hour, this corresponds to approximately seven days of rotated archives.

Actual retention and disk usage depend on:

- Whether files are empty
- Whether files rotate successfully
- Compression effectiveness
- Incoming log volume
- Available disk capacity
- Other retention policies

This setting is not a disk quota.

### 8.4 Example Hourly Rotation Policy

The reference file is:

```text
logrotate/remote-syslog-hourly.example
```

Example:

```conf
# Opt-in example for fixed-name archive files only.

/data/syslog/fortigate/current.log /data/syslog/watchguard/current.log /data/syslog/vmware/current.log {
    hourly
    rotate 168
    missingok
    notifempty
    compress
    delaycompress
    dateext
    dateformat -%Y%m%d%H%M%S
    create 0640 syslog adm
    sharedscripts

    postrotate
        /usr/bin/systemctl kill -s HUP rsyslog.service >/dev/null 2>&1 || true
    endscript
}
```

**Important:** The example paths are placeholders.

The policy must be adapted to the actual archive filenames and directory structure.

The `postrotate` action sends a HUP signal to rsyslog.

This does not independently prove that rsyslog has reopened every output file.

Verify the behavior on the target rsyslog version and output modules.

### 8.5 Fixed-Name Versus Date-Stamped Archives

This distinction is critical.

#### Fixed-name archives

Example:

```text
/data/syslog/fortigate/current.log
```

A fixed-name file can be rotated by logrotate using the supplied reference policy, subject to validation.

#### Date-stamped archives

Example:

```text
/data/syslog/fortigate/2026-12-26.log
```

Date-stamped files may already be separated by the rsyslog output template.

The supplied fixed-name logrotate policy must not be applied directly to these files.

For date-stamped archives, design a separate retention process that accounts for:

- Active files
- File age
- Archive naming
- Compression
- Retention requirements
- Disk capacity
- Recovery requirements

Do not introduce overlapping rotation mechanisms.

### 8.6 systemd Rotation Service

The repository includes:

```text
systemd/rsyslog-archive-rotate.service.example
```

The service runs the configured logrotate policy.

The example is not installed or enabled automatically.

### 8.7 systemd Rotation Timer

The repository includes:

```text
systemd/rsyslog-archive-rotate.timer.example
```

The timer uses:

```ini
OnCalendar=hourly
Persistent=true
```

This schedules the rotation service hourly.

`Persistent=true` allows systemd to trigger a missed calendar event after the timer becomes active again.

It does not guarantee that every missed hourly rotation is replayed individually.

Before enabling the timer, check for overlapping rotation schedules.

### 8.8 Rotation Monitoring

Run:

```bash
sudo bash scripts/check-archive-rotation.sh
```

The script inspects:

- Archive filesystem usage
- Archive directory size
- Rotation timer state
- Recent rotation service logs

It does not rotate files or restart services.

### 8.9 Validation

Before production deployment:

```bash
sudo rsyslogd -N1
```

Inspect existing rotation schedules:

```bash
systemctl list-timers --all
```

Inspect existing logrotate policies:

```bash
ls -l /etc/logrotate.d/
```

Test a staged logrotate policy in debug mode:

```bash
sudo logrotate -d \
    -s /tmp/rsyslog-rotation-test.status \
    /path/to/staged-policy
```

Debug mode does not perform rotation.

A successful debug check does not prove that rsyslog will reopen active files correctly.

### 8.10 Persistent Queue Protection

The following directory must never be included in archive rotation or cleanup:

```text
/data/rsyslog-queue/
```

Persistent queue files are managed by rsyslog.

Do not:

- Rotate queue files using logrotate
- Compress queue files externally
- Rename active queue files
- Delete queue files licies to queue storage

### 8.11 Documentation

See:

- docs/hourly-log-rotation.md
- docs/persistent-queues.md
- docs/queue-recovery.md

---

## 9. Microsoft Sentinel Integration

Microsoft Sentinel integration uses Azure Monitor Agent and Data Collection Rules.

The collector receives Syslog and CEF messages from supported devices.

Rsyslog forwards the appropriate messages to AMA.

AMA processes and sends data according to its configured DCR associations.

### CommonSecurityLog

Typically used for CEF-formatted security appliance logs, including supported FortiGate integrations.

### Syslog

Typically used for standard Syslog messages from:

- WatchGuard
- VMware ESXi
- VMware vCenter
- Linux systems

### Important considerations

- Validate the actual facility mappings.
- Confirm CEF formatting.
- Avoid duplicate collection.
- Preserve security-relevant events.
- Verify DCR associations.
- Validate ingestion in the appropriate tables.

A successful rsyslog forwarding action does not guarantee that data has reached Microsoft Sentinel.

---

## 10. Monitoring and Operational Checks

### Service status

```bash
systemctl status rsyslog --no-pager

systemctl status azuremonitoragent --no-pager
```

### Disk capacity

```bash
df -h

df -i
```

### Queue storage

```bash
sudo du -sh /data/rsyslog-queue
```

### Archive storage

```bash
sudo du -sh /data/syslog/*
```

### Syslog listeners

```bash
sudo ss -lunpt | grep 514
```

### Rsyslog errors

```bash
sudo journalctl -u rsyslog -n 100 --no-pager
```

### Queue inspection

```bash
sudo bash scripts/check-queues.sh
```

### Archive rotation inspection

```bash
sudo bash scripts/check-archive-rotation.sh
```

### Rotation timer

```bash
systemctl list-timers --all rsyslog-archive-rotate.timer
```

### Rotation service logs

```bash
sudo journalctl \
    -u rsyslog-archive-rotate.service \
    -n 50 \
    --no-pager
```

These checks help assess collector health.

They do not independently prove successful Sentinel ingestion.

---

## 11. Troubleshooting

Common issues include:

- Device logs not reaching the collector
- Incorrect Syslog listener configuration
- Rsyslog routing errors
- AMA forwarding failures
- Persistent queue growth
- Local archive disk exhaustion
- Missing Sentinel events
- Duplicate Syslog and CEF ingestion
- DCR facility filtering
- Incorrect source timestamps
- Insufficient disk capacity
- Hourly rotation not running
- Rotation timer inactive
- Archive compression failures
- Active archive files not reopening after rotation
- Overlapping logrotate schedules
- Unexpected archive retention behavior

See:

- docs/troubleshooting.md
- docs/recovery.md
- docs/queue-recovery.md
- docs/hourly-log-rotation.md

---

## 12. Deployment and Validation

Before applying configuration changes:

1. Export the existing rsyslog configuration.
2. Review active listeners and rulesets.
3. Identify existing forwarding actions.
4. Confirm queue storage paths.
5. Verify disk capacity.
6. Confirm archive retention.
7. Identify fixed-name versus date-stamped archive files.
8. Review existing logrotate policies.
9. Review existing systemd rotation timers.
10. Review AMA and DCR configuration.
11. Validate rsyslog syntax.
12. Test in a non-production environment.
13. Deploy during an approved maintenance window.

### Validation Checklist

#### Rsyslog and device collection

- [ ] Rsyslog syntax validation passes.
- [ ] Expected listeners are active.
- [ ] Firewall and VMware logs reach the collector.
- [ ] Local archives are written correctly.
- [ ] Archive directory permissions are correct.

#### Persistent queues

- [ ] Queue storage is on the intended filesystem.
- [ ] Queue directory permissions are correct.
- [ ] Queue monitoring is operational.
- [ ] Queue recovery procedures are documented.
- [ ] Queue files are excluded from archive rotation.

#### Hourly rotation

- [ ] Archive filename format confirmed.
- [ ] Hourly rotation policy reviewed.
- [ ] Existing rotation schedules checked for duplication.
- [ ] systemd service configuration validated.
- [ ] systemd timer configuration validated.
- [ ] Rotation debug test passes.
- [ ] Active archive files reopen correctly after rotation.
- [ ] Compression behavior validated.
- [ ] Retention behavior validated.
- [ ] Disk capacity remains within acceptable limits.
- [ ] Rollback procedure tested.

#### Microsoft Sentinel

- [ ] AMA forwarding is validated.
- [ ] DCR associations are correct.
- [ ] CommonSecurityLog receives expected CEF events.
- [ ] Syslog receives expected standard Syslog events.
- [ ] No unexpected duplicate ingestion.

---

## 13. Security and Contribution Policy

Never commit:

- Production credentials
- Private keys or certificates
- Real customer IP addresses
- Customer-specific hostnames
- Raw Syslog or CEF messages
- Unredacted screenshots
- Production configuration exports
- Microsoft Sentinel workspace secrets
- Teams webhook URLs

Use sanitized examples and reserved documentation addresses.

Customer-specific implementation evidence should remain in an access-controlled location outside the public repository.

### Git Exclusions

The repository uses `.gitignore` to exclude sensitive or temporary content.

The local `Update/` directory is excluded from Git tracking.

Generated ZIP release packages in the repository root are also excluded.

These exclusions do not replace the requirement to review files before committing.

---

## 14. Implementation Status

| Capability | Current state |
|---|---|
| UDP/TCP 514 listener templates | Reference templates available |
| Device-based local archiving | Reference templates available |
| Persistent disk-assisted forwarding queue | Sanitized historical reference template added |
| Queue recovery documentation | Added |
| Queue storage inspection | Added |
| Queue capacity limits | Requires environment-specific sizing |
| Hourly log rotation | Reference template added; production validation pending |
| Hourly systemd service and timer | Reference templates added |
| Archive compression | Included in hourly reference policy |
| Archive retention | Example rotation count provided; environment-specific sizing required |
| Archive rotation inspection | Added |
| Daily rotation reference | Available for fixed filenames |
| Date-stamped archive retention | Separate implementation required |
| Microsoft Sentinel / AMA integration | Documentation and validation guidance |
| Automated DCR deployment | Not implemented |
| Customer-specific Vitasoy overlay | Sanitized examples only |
| Production validation | Required before deployment |

---

## 15. Versioning and Changelog

This project follows Semantic Versioning.

### Version History

| Version | Description | Status |
|---|---|---|
| v0.1.0 | Initial repository baseline | Released |
| v0.2.0 | Persistent queue management and recovery | Pre-release published |
| Unreleased | Hourly log rotation and retention reference implementation | Development |

The next proposed release is:

```text
v0.3.0
```

This version is not yet tagged or published.

See [CHANGELOG.md](CHANGELOG.md) for the complete change history.

### Development Workflow

Changes follow this process:

1. Design
2. Implement
3. Validate
4. Document
5. Commit
6. Push
7. Tag
8. Release

Production configuration changes require separate validation and approval.

---

## 16. References

### Rsyslog

- [Rsyslog Documentation](https://www.rsyslog.com/doc/)
- [Understanding Rsyslog Queues](https://docs.rsyslog.com/doc/concepts/queues.html)
- [Rsyslog Queue Parameters](https://docs.rsyslog.com/doc/rainerscript/queue_parameters.html)

### Microsoft Sentinel

- [Syslog and CEF via AMA](https://learn.microsoft.com/en-us/azure/sentinel/cef-syslog-ama-overview)
- [Configure Syslog and CEF Collection](https://learn.microsoft.com/en-us/azure/sentinel/connect-cef-syslog-ama)

---

## 17. License

No license is granted by default.

Add an appropriate LICENSE file before publishing the project for public reuse.

---

## Disclaimer

The configurations and scripts in this repository are provided as technical reference material.

They must be reviewed, tested, and adapted to the target environment.

The repository does not guarantee uninterrupted log collection, persistent message delivery, or successful Microsoft Sentinel ingestion.

Always preserve existing production configurations and maintain a tested rollback procedure.
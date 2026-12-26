# ubuntu-rsyslog-sentinel-collector

**Repository:** [pir8g33k/ubuntu-rsyslog-sentinel-collector](https://github.com/pir8g33k/ubuntu-rsyslog-sentinel-collector)

> Production-oriented Ubuntu rsyslog configuration for collecting FortiGate, WatchGuard, VMware ESXi, and vCenter logs, featuring local archiving, persistent queues, hourly log rotation, and Microsoft Sentinel integration.

## Overview

This repository provides sanitized, reusable configuration templates, operational scripts, and technical documentation for building and maintaining an Ubuntu-based rsyslog collector integrated with Microsoft Sentinel.

The architecture is based on practical deployment and troubleshooting experience involving FortiGate, WatchGuard, VMware ESXi, VMware vCenter, Azure Monitor Agent (AMA), and Microsoft Sentinel.

The repository focuses on:

- Reliable Syslog and CEF collection
- Local log archiving
- Persistent disk-assisted forwarding queues
- Disk capacity management
- Log rotation and retention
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
|   `-- export-config.sh
|
|-- logrotate/
|   `-- remote-syslog.example
|
|-- docs/
|   |-- installation.md
|   |-- troubleshooting.md
|   |-- recovery.md
|   |-- persistent-queues.md
|   `-- queue-recovery.md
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
+---------------------------+
| Ubuntu rsyslog Collector  |
|                           |
| Remote Syslog Listeners   |
|                           |
| Device Routing Rules      |
|                           |
| +-----------------------+ |
| | Local Log Archives    | |
| | /data/syslog/         | |
| +-----------------------+ |
|                           |
| +-----------------------+ |
| | Persistent Forwarding | |
| | Queue                 | |
| | /data/rsyslog-queue/  | |
| +-----------------------+ |
+---------------------------+
        |
        | TCP forwarding
        v
Azure Monitor Agent
        |
        v
Data Collection Rules
        |
        +--------------------+
        |                    |
        v                    v
CommonSecurityLog          Syslog
        |                    |
        +---------+----------+
                  |
                  v
          Microsoft Sentinel
```

This diagram represents the intended logical architecture.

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

The example configuration uses device-based archive paths.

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

---

## 8. Log Rotation and Retention

Local archives must have a defined retention policy.

Without rotation, high-volume firewall logs can exhaust available storage.

The repository currently includes:

```text
logrotate/remote-syslog.example
```

This is a daily rotation reference for fixed archive filenames.

**Hourly log rotation is not yet implemented in the supplied repository templates.**

A future update will include:

- Hourly logrotate configuration
- systemd service and timer
- Archive compression
- Retention limits
- Disk capacity safeguards
- Rotation validation
- Recovery procedures

The queue directory must never be included in archive logrotate rules.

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

See:

- [Troubleshooting Guide](docs/troubleshooting.md)
- [Recovery Guide](docs/recovery.md)
- [Queue Recovery Runbook](docs/queue-recovery.md)

---

## 12. Deployment and Validation

Before applying configuration changes:

1. Export the existing rsyslog configuration.
2. Review active listeners and rulesets.
3. Identify existing forwarding actions.
4. Confirm queue storage paths.
5. Verify disk capacity.
6. Confirm archive retention.
7. Review AMA and DCR configuration.
8. Validate rsyslog syntax.
9. Test in a non-production environment.
10. Deploy during an approved maintenance window.

### Validation Checklist

- [ ] Rsyslog syntax validation passes.
- [ ] Expected listeners are active.
- [ ] Firewall and VMware ueue directory permissions are correct.
- [ ] Queue monitoring is operational.
- [ ] AMA forwarding is validated.
- [ ] DCR associations are correct.
- [ ] CommonSecurityLog receives expected CEF events.
- [ ] Syslog receives expected standard Syslog events.
- [ ] No unexpected duplicate ingestion.
- [ ] Archive retention is validated.
- [ ] Recovery procedures are documented.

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

This directory may be used to store downloaded ZIP files and temporary update packages.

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
| Hourly log rotation | Planned |
| Daily rotation reference | Available for fixed filenames |
| Microsoft Sentinel / AMA integration | Documentation and validation guidance |
| Automated DCR deployment | Not implemented |
| Customer-specific Vitasoy overlay | Sanitized examples only |
| Production validation | Required before deployment |

---

## 15. Versioning and Changelog

This project follows Semantic Versioning.

### Version History

| Version | Description |
|---|---|
| v0.1.0 | Initial repository baseline |
| Unreleased | Repository maintenance and persistent queue reference implementation |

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
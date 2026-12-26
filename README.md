# ubuntu-rsyslog-sentinel-collector

**Repository:** [pir8g33k/ubuntu-rsyslog-sentinel-collector](https://github.com/pir8g33k/ubuntu-rsyslog-sentinel-collector)

> Production-oriented Ubuntu rsyslog reference configurations for collecting FortiGate, WatchGuard, VMware ESXi, vCenter, and Linux logs, featuring local archiving, persistent queues, standardized archive retention, hourly log rotation, automated validation, integration testing, and Microsoft Sentinel integration.

## Overview

This repository provides sanitized, reusable configuration templates, operational scripts, and technical documentation for building and maintaining an Ubuntu-based rsyslog collector integrated with Microsoft Sentinel.

The architecture is based on practical deployment and troubleshooting experience involving:

- FortiGate
- WatchGuard Firebox
- VMware ESXi
- VMware vCenter
- Ubuntu/Linux
- Azure Monitor Agent (AMA)
- Microsoft Sentinel

The repository focuses on:

- Reliable Syslog and CEF collection
- Local log archiving
- Persistent disk-assisted forwarding queues
- Disk capacity management
- Standardized archive management
- Fixed-name hourly log rotation
- Date-stamped archive retention
- Collector health monitoring
- Microsoft Sentinel integration
- Troubleshooting and recovery
- Configuration backup and validation
- Automated GitHub Actions validation
- Bash and Python code quality checks
- Automated retention unit testing
- Logrotate configuration validation
- Repository security checks
- Isolated rsyslog configuration validation
- Collector preflight and readiness checks
- Disposable Ubuntu integration testing
- Archive lifecycle validation
- Persistent queue interruption and recovery testing
- End-to-end Microsoft Sentinel acceptance testing guidance
- Production deployment readiness and rollback validation
- Evidence-based deployment acceptance

**Important:** This repository contains sanitized reference configurations. It is not a verified export of a production collector.

Features must be validated against the target Ubuntu environment before production deployment.

Vitasoy is included as a sanitized historical deployment reference. The generic collector architecture is not dependent on Vitasoy-specific configurations.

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
- Fixed-name hourly archive rotation
- Date-stamped archive retention
- Dedicated systemd rotation scheduling
- Archive compression for supported rotation policies
- Read-only archive inspection
- Disk capacity inspection
- Configuration validation
- Configuration backup
- Microsoft Sentinel ingestion troubleshooting
- Recovery and rollback documentation
- GitHub Actions automated validation
- Bash syntax and ShellCheck validation
- Python syntax validation
- Python retention unit testing
- Logrotate debug-mode validation
- Basic sensitive filename detection
- Read-only collector preflight validation
- Isolated rsyslog configuration syntax testing
- Dedicated non-production integration test configurations
- Disposable Ubuntu collector functional testing guidance
- Archive rotation and retention lifecycle validation
- Persistent queue recovery simulation guidance
- Microsoft Sentinel ingestion acceptance procedures
- Production deployment readiness assessments
- Validation evidence collection and reporting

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
- Perform complete production integration testing
- Guarantee safe retention during concurrent writes
- Perform comprehensive secret scanning
- Automatically deploy production collector configurations
- Automatically restart Azure Monitor Agent during testing
- Execute queue interruption tests against production systems
- Automatically modify production archive retention
- Automatically create Microsoft Sentinel acceptance test data
- Guarantee production readiness based solely on syntax validation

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
|-- .github/
|   `-- workflows/
|       |-- validate.yml
|       `-- queue-persistence-experimental.yml
|
|-- configs/
|   |-- rsyslog.conf
|   |
|   |-- integration/
|   |   |-- isolated-smoke.conf.example
|   |   `-- queue-recovery/
|   |       `-- queue-recovery.conf.example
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
|   |-- check-archive-rotation-v2.sh
|   |-- preflight-collector.sh
|   |-- test-isolated-rsyslog.sh
|   |-- export-config.sh
|   `-- test-functional-rsyslog.py
|
|-- logrotate/
|   |-- remote-syslog.example
|   |-- remote-syslog-hourly.example
|   `-- fixed-name-hourly.example
|
|-- retention/
|   `-- date-stamped/
|       `-- retention.py
|
|-- systemd/
|   |-- rsyslog-archive-rotate.service.example
|   `-- rsyslog-archive-rotate.timer.example
|
|-- tests/
|   |-- test_retention.py
|   `-- integration/
|       |-- test_queue_recovery.py
|       `-- test_queue_persistence.py
|
|-- docs/
|   |-- installation.md
|   |-- troubleshooting.md
|   |-- recovery.md
|   |-- persistent-queues.md
|   |-- queue-recovery.md
|   |-- hourly-log-rotation.md
|   |-- archive-strategies.md
|   |-- ci-validation.md
|   |-- integration-validation.md
|   `-- functional-ci.md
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
+-------------------------------------+
| Ubuntu rsyslog Collector            |
|                                     |
| Remote Syslog Listeners             |
|               |                     |
|               v                     |
| Device Routing Rules                |
|               |                     |
|       +-------+--------+            |
|       |                |            |
|       v                v            |
| +-------------+  +----------------+ |
| | Local Log   |  | Persistent     | |
| | Archives    |  | Forwarding     | |
| |             |  | Queue          | |
| | /data/      |  | /data/         | |
| | syslog/     |  | rsyslog-queue/ | |
| +-------------+  +----------------+ |
|       |                |            |
|       v                |            |
| Archive Management     |            |
|       |                |            |
|  +----+---------+      |            |
|  |              |      |            |
|  v              v      |            |
| Fixed-name  Date-stamped            |
| logrotate   retention               |
|                      |              |
+----------------------+--------------+
                       |
                       | TCP forwarding
                       v
               Azure Monitor Agent
                       |
                       v
               Data Collection Rules
                       |
                +------+------+
                |             |
                v             v
        CommonSecurityLog   Syslog
                |             |
                +------+------+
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
6. Select the appropriate archive management strategy.
7. Keep archive management separate from persistent queues.
8. Monitor archive growth, queue growth, and disk capacity.
9. Validate Microsoft Sentinel ingestion independently.
10. Validate repository changes through automated CI checks.
11. Perform isolated integration testing before production deployment.
12. Require evidence-based acceptance and rollback validation.

**Important:** Archive rotation and retention processes must never modify or delete files inside `/data/rsyslog-queue`.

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
sudo bash scripts/check-archive-rotation-v2.sh
```

The archive inspection script supports an optional archive directory argument:

```bash
sudo bash scripts/check-archive-rotation-v2.sh /data/syslog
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

- docs/persistent-queues.md
- docs/queue-recovery.md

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

## 8. Standard Archive Management

### 8.1 Overview

The repository supports two independent archive management strategies:

1. Fixed-name archive rotation
2. Date-stamped archive retention

The appropriate strategy depends on how rsyslog creates and writes local archive files.

Only one archive management strategy should manage a given set of files.

### 8.2 Strategy A: Fixed-Name Archives

Example:

```text
/data/syslog/example/current.log
```

This strategy uses:

- logrotate
- Hourly systemd scheduling
- Archive compression
- Configurable rotation count
- Rsyslog file-reopening validation

Reference:

```text
logrotate/fixed-name-hourly.example
```

The previous v0.3.0 example remains available:

```text
logrotate/remote-syslog-hourly.example
```

#### Reference rotation settings

| Setting | Value |
|---|---|
| Rotation frequency | Hourly |
| Rotation count | 168 |
| Approximate retention | 7 days |
| Compression | Enabled |
| Delayed compression | Enabled |
| Scheduling | systemd timer |

The `rotate 168` setting retains up to 168 rotated copies per configured log file.

When rotation occurs every hour, this corresponds to approximately seven days of rotated archives.

Actual retention depends on rotation frequency, file activity, and the configured policy.

This is not a disk quota.

### 8.3 Fixed-Name Rotation Example

```conf
/data/syslog/example/current.log {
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
        /usr/bin/systemctl kill -s HUP rsyslog.service
    endscript
}
```

**Important:**

The example path is illustrative.

The policy must be adapted to actual archive filenames, ownership, and permissions.

The `postrotate` command sends HUP to rsyslog.

Validate that the installed rsyslog version and output modules safely reopen the active files.

Do not assume that a successful signal guarantees successful file reopening.

### 8.4 Strategy B: Date-Stamped Archives

Example:

```text
/data/syslog/example/2026-12-26.log
```

This strategy uses rsyslog-generated filenames and a separate age-based retention process.

Reference:

```text
retention/date-stamped/retention.py
```

The script supports:

- Age-based retention
- Dry-run mode by default
- Explicit deletion using `--apply`
- Filename validation
- Modification-time checks
- Protection against selecting queue directories

It does not automatically compress archived files.

### 8.5 Date-Stamped Retention Example

Perform a dry run:

```bash
python3 retention/date-stamped/retention.py \
    --root /data/syslog \
    --days 14
```

The script prints matching files without deleting them.

Only files matching this naming convention are eligible:

```text
YYYY-MM-DD.log
```

For example:

```text
2026-12-01.log
2026-12-02.log
2026-12-03.log
```

Files with different naming conventions are not selected.

The script also checks modification time to avoid selecting recently modified files solely because their filenames contain old dates.

### 8.6 Applying Date-Stamped Retention

**Warning:** The following command deletes selected files.

Run it only after validating the dry-run results and confirming that the files are not actively written.

```bash
python3 retention/date-stamped/retention.py \
    --root /data/syslog \
    --days 14 \
    --apply
```

Before using `--apply`:

1. Verify the archive directory.
2. Confirm filename conventions.
3. Review dry-run output.
4. Confirm active archive files are excluded.
5. Confirm retention requirements.
6. Confirm backups or recovery procedures.
7. Test on a non-production archive directory.

The script is a reference implementation and has not been production-validated.

### 8.7 Choosing an Archive Strategy

| Requirement | Fixed-name rotation | Date-stamped retention |
|---|---|---|
| Active file named `current.log` | Recommended | Not applicable |
| Files named `YYYY-MM-DD.log` | Not applicable | Recommended |
| Hourly logrotate | Supported | Not included |
| Archive compression | Supported | Not implemented |
| Age-based deletion | Not the primary mechanism | Supported |
| Dry-run validation | logrotate debug mode | Default behavior |
| systemd scheduling | Reference timer available | Not included |
| Persistent queue protection | Required | Required |

Do not run both strategies against the same archive files.

### 8.8 systemd Rotation Service

The repository includes:

```text
systemd/rsyslog-archive-rotate.service.example
```

The service runs the configured logrotate policy.

It is not installed or enabled automatically.

### 8.9 systemd Rotation Timer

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

### 8.10 Rotation Monitoring

The repository includes:

```text
scripts/check-archive-rotation.sh
scripts/check-archive-rotation-v2.sh
```

The v2 script improves error visibility.

Run:

```bash
sudo bash scripts/check-archive-rotation-v2.sh
```

Or specify the archive directory:

```bash
sudo bash scripts/check-archive-rotation-v2.sh /data/syslog
```

The script checks:

- Archive directory availability
- Filesystem usage
- Archive directory size
- Rotation timer information
- Rotation service failure state

The script does not modify archives or restart services.

### 8.11 Validation

Validate rsyslog configuration:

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

### 8.12 Persistent Queue Protection

The following directory must never be included in archive rotation or cleanup:

```text
/data/rsyslog-queue/
```

Persistent queue files are managed by rsyslog.

Do not:

- Rotate queue files using logrotate
- Compress queue files externally
- Rename active queue files
- Delete queue files during routine archive cleanup
- Apply archive retention policies to queue storage

### 8.13 Documentation

See:

- docs/archive-strategies.md
- docs/hourly-log-rotation.md
- docs/persistent-queues.md
- docs/queue-recovery.md

**Status:** v0.3.1 reference implementation. Production validation pending.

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

### Archive inspection

```bash
sudo bash scripts/check-archive-rotation-v2.sh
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
- Date-stamped retention not selecting expected files

See:

- docs/troubleshooting.md
- docs/recovery.md
- docs/queue-recovery.md
- docs/hourly-log-rotation.md
- docs/archive-strategies.md

---

## 12. Deployment and Validation

Before applying configuration changes:

1. Export the existing rsyslog configuration.
2. Review active listeners and rulesets.
3. Identify existing forwarding actions.
4. Confirm queue storage paths.
5. Verify disk capacity.
6. Confirm archive retention requirements.
7. Identify fixed-name versus date-stamped archive files.
8. Select the appropriate archive strategy.
9. Review existing logrotate policies.
10. Review existing systemd rotation timers.
11. Review AMA and DCR configuration.
12. Validate rsyslog syntax.
13. Test in a non-production environment.
14. Deploy during an approved maintenance window.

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
- [ ] Queue files are excluded from archive rotation and retention.

#### Archive management

- [ ] Archive filename format confirmed.
- [ ] Appropriate archive strategy selected.
- [ ] Existing rotation schedules checked for duplication.
- [ ] Rotation or retention configuration reviewed.
- [ ] Dry-run validation completed.
- [ ] Active archive files protected.
- [ ] Compression behavior validated where applicable.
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

## 13. Automated Validation and Testing

### 13.1 Overview

Starting with the v0.4.0 development milestone, the repository includes a GitHub Actions workflow for automated validation.

The required workflow detects configuration, scripting, and repository-quality issues before changes are released. The v0.7.0 receiver-outage functional test is part of main validation; graceful-restart persistence runs separately via manual dispatch.

Workflow file:

```text
.github/workflows/validate.yml
```

The workflow is configured to run on:

- GitHub pushes
- Pull requests

The reference runner is Ubuntu 24.04.

### 13.2 CI Validation Architecture

```text
Git Push / Pull Request
          |
          v
   GitHub Actions
          |
          v
   Ubuntu 24.04 Runner
          |
          +------------------------+
          |                        |
          v                        v
   Bash Validation           Python Validation
          |                        |
          v                        v
   bash -n                  Syntax Validation
   ShellCheck               Retention Unit Tests
          |                        |
          +-----------+------------+
                      |
                      v
             Logrotate Validation
                      |
                      v
              Repository Checks
                      |
                      v
               CI Job Result
```

A successful CI run indicates that the configured automated checks passed.

It does not establish that the collector is production-ready.

### 13.3 Automated Validation Checks

| Check | Tool | Purpose |
|---|---|---|
| Bash syntax | bash | Detect shell syntax errors |
| Shell scripting quality | ShellCheck | Identify shell scripting issues |
| Python syntax | Python | Detect syntax errors |
| Python unit tests | unittest | Validate retention safeguards |
| Logrotate validation | logrotate debug mode | Check reference policy parsing |
| Sensitive filename detection | Git and grep | Detect selected potentially sensitive tracked filenames |

### 13.4 Bash Syntax Validation

The workflow checks shell scripts using:

```bash
bash -n
```

Local validation:

```bash
find scripts -type f -name '*.sh' -exec bash -n {} \;
```

This identifies syntax errors without executing the scripts.

### 13.5 ShellCheck Validation

ShellCheck performs static analysis of Bash scripts.

It can identify issues such as:

- Incorrect variable quoting
- Potential word splitting
- Unintended glob expansion
- Suspicious shell constructs
- Unused variables
- Common scripting mistakes

Example:

```bash
shellcheck -S warning scripts/*.sh
```

ShellCheck findings must be reviewed before merging changes.

### 13.6 Python Syntax Validation

The workflow validates the date-stamped retention script, v0.6.0 functional smoke-test script, and v0.7.0 queue test Python syntax:

```bash
python3 -m py_compile retention/date-stamped/retention.py
python3 -m py_compile scripts/test-functional-rsyslog.py
python3 -m py_compile tests/integration/test_queue_recovery.py
python3 -m py_compile tests/integration/test_queue_persistence.py
```

This checks Python syntax without running archive deletion.

### 13.7 Python Retention Unit Tests

The repository includes:

```text
tests/test_retention.py
```

The unit tests cover:

1. Dry-run preservation of eligible old files.
2. Controlled deletion of matching files in temporary test directories.
3. Protection of recently modified files.
4. Refusal to operate on queue directories.

Run locally:

```bash
python3 -m unittest discover -s tests -v
```

The tests use temporary synthetic files.

They do not operate on production archive directories.

### 13.8 Logrotate Configuration Validation

The workflow stages logrotate reference configurations with root ownership, then checks them using debug mode and treats reported errors as failures.

Example:

```bash
sudo logrotate --debug \
    -s /tmp/ci-logrotate.status \
    logrotate/fixed-name-hourly.example
```

Debug mode evaluates the policy without performing rotation.

**Important:** A successful debug check does not prove that rsyslog will reopen active archive files correctly after rotation.

Actual rotation behavior must be tested separately.

### 13.9 Repository Security Checks

The workflow includes a basic check for potentially sensitive tracked filenames.

Examples include:

- `.env`
- `.key`
- `.pem`
- `.p12`
- `.pfx`
- `.pcap`
- `.log`

This helps identify accidentally committed sensitive file types.

However, filename checks do not detect all secrets.

Additional secret scanning and manual review remain necessary.

### 13.10 CI Limitations

The current CI implementation does not:

- Deploy rsyslog to production
- Install Azure Monitor Agent
- Create Data Collection Rules
- Restart production services
- Perform complete end-to-end rsyslog/AMA/Sentinel integration testing
- Verify real device log ingestion
- Validate active archive file reopening
- Test retention against concurrent production writes
- Guarantee persistent queue recovery beyond the tested synthetic receiver-outage and graceful-restart scenarios
- Verify Microsoft Sentinel ingestion
- Perform comprehensive secret scanning

These limitations must remain documented until additional tests are implemented.

### 13.11 CI Validation Checklist

Before releasing future versions:

- [ ] GitHub Actions workflow is recognized by GitHub.
- [ ] Workflow starts successfully.
- [ ] Ubuntu runner dependencies install successfully.
- [ ] Bash syntax checks pass.
- [ ] ShellCheck checks pass.
- [ ] Python syntax validation passes.
- [ ] Python retention unit tests pass.
- [ ] Logrotate debug checks pass.
- [ ] Sensitive filename checks pass.
- [ ] No unexpected repository files are included.
- [ ] CI logs reviewed for errors and warnings.
- [ ] README and CHANGELOG updated.
- [ ] Release package contents verified.

### 13.12 CI Documentation

See:

- docs/ci-validation.md
- tests/test_retention.py
- .github/workflows/validate.yml

**Status:** v0.4.0 CI reference implementation published. Production integration validation remains separate.

---

## 14. Integration Validation and Production Readiness

### 14.1 Overview

Starting with the v0.5.0 development milestone, the repository introduces an integration validation framework for Ubuntu rsyslog collectors.

The objective is to extend the automated repository checks introduced in v0.4.0 toward functional validation and production readiness.

The framework provides:

- Read-only collector preflight checks
- Isolated rsyslog configuration syntax testing
- Dedicated non-production test configurations
- Disposable Ubuntu collector testing guidance
- Archive rotation and retention validation
- Persistent queue recovery testing guidance
- Microsoft Sentinel ingestion acceptance procedures
- Deployment readiness and rollback documentation

**Important:** v0.5.0 is an integration validation reference implementation.

It does not automatically deploy or modify production collectors.

Full end-to-end functional testing remains a separate activity.

### 14.2 Integration Validation Architecture

```text
Repository Source Code
         |
         v
GitHub Actions CI
         |
         | Bash syntax
         | ShellCheck
         | Python tests
         | Logrotate debug validation
         v
Repository Validation
         |
         v
Isolated Rsyslog Configuration
         |
         | Syntax validation
         | Dedicated test ruleset
         | TCP port 15514
         v
Disposable Ubuntu Test Collector
         |
         | Synthetic Syslog messages
         | Local archive validation
         | Rotation and retention testing
         | Queue interruption simulation
         v
Integration Test Evidence
         |
         v
Production Readiness Review
         |
         | Configuration review
         | Security validation
         | Capacity assessment
         | Backup and rollback
         v
Approved Deployment
         |
         v
AMA and Microsoft Sentinel Validation
```

Each validation stage should produce evidence before progressing to the next stage.

A successful repository CI run does not automatically establish production readiness.

### 14.3 Included Components

The repository includes the following v0.5.0 components:

| File | Description |
|---|---|
| `configs/integration/isolated-smoke.conf.example` | Isolated rsyslog test configuration |
| `scripts/preflight-collector.sh` | Read-only collector readiness inspection |
| `scripts/test-isolated-rsyslog.sh` | Isolated rsyslog syntax validation |
| `docs/integration-validation.md` | Integration validation and acceptance guide |

These components supplement the existing v0.4.0 automated validation framework.

They do not replace the existing configuration templates or operational scripts.

### 14.4 Collector Preflight Validation

The repository includes:

```text
scripts/preflight-collector.sh
```

This script performs preliminary collector readiness checks.

The checks include:

1. Required command availability
2. Installed rsyslog configuration syntax
3. Archive filesystem information
4. Persistent queue filesystem information
5. Rsyslog service state
6. Azure Monitor Agent service state

#### Execute Preflight Validation

On a suitable Ubuntu collector:

```bash
sudo bash scripts/preflight-collector.sh
```

The script is intended to be read-only.

It does not:

- Restart rsyslog
- Restart Azure Monitor Agent
- Modify configuration files
- Create Data Collection Rules
- Delete archived logs
- Modify persistent queues
- Change Microsoft Sentinel ingestion settings

#### Important Considerations

The script reports command availability, configuration syntax, filesystem information, and service states.

An active service does not guarantee successful log collection.

An inactive Azure Monitor Agent does not necessarily indicate an unexpected failure.

For example, AMA may have been intentionally stopped during ingestion-cap remediation.

The preflight script must not automatically restart AMA.

### 14.5 Isolated Rsyslog Configuration Testing

The repository includes:

```text
configs/integration/isolated-smoke.conf.example
```

This configuration provides a minimal, isolated rsyslog test fixture.

It is intended for a disposable Ubuntu testing environment.

#### Reference Settings

| Parameter | Reference value |
|---|---|
| Test protocol | TCP |
| Test port | 15514 |
| Test ruleset | smoke_rules |
| Output module | omfile |
| Output location | /tmp/rsyslog-smoke.log |
| Work directory | /tmp/rsyslog-smoke-work |
| AMA forwarding | Not configured |
| Microsoft Sentinel ingestion | Not configured |

These values are intentionally separate from the standard production Syslog listener on port 514.

#### Reference Configuration

```rsyslog
global(workDirectory="/tmp/rsyslog-smoke-work")

module(load="imtcp")

template(
    name="SmokeLine"
    type="string"
    string="%msg%\n"
)

ruleset(name="smoke_rules") {
    action(
        type="omfile"
        file="/tmp/rsyslog-smoke.log"
        template="SmokeLine"
    )
}

input(
    type="imtcp"
    port="15514"
    ruleset="smoke_rules"
)
```

**Important:** This configuration is a test fixture, not a production-ready collector configuration.

It must not be copied directly into the active production rsyslog configuration.

### 14.6 Isolated Rsyslog Syntax Validation

The repository includes:

```text
scripts/test-isolated-rsyslog.sh
```

Run:

```bash
bash scripts/test-isolated-rsyslog.sh
```

The script validates the isolated configuration using rsyslog's syntax-checking functionality.

The underlying command is:

```bash
rsyslogd -N1 \
    -f configs/integration/isolated-smoke.conf.example
```

This validates configuration syntax without starting the test listener.

#### What a Successful Result Confirms

A successful syntax validation indicates that the installed rsyslog version accepts the test configuration.

#### What It Does Not Confirm

It does not prove:

- TCP port 15514 can receive messages
- Device logs are being collected
- Archive files are being written
- File permissions are correct
- Persistent queues recover successfully
- AMA receives forwarded messages
- Microsoft Sentinel ingestion succeeds

These require additional functional testing.

### 14.7 Disposable Ubuntu Functional Testing

Functional testing should be performed in a disposable Ubuntu environment.

The recommended environment includes:

- Ubuntu Server
- Rsyslog installed
- Isolated test configuration
- Dedicated test listener
- Temporary archive directory
- No production credentials
- No production device forwarding
- No production AMA configuration

#### Recommended Test Sequence

1. Provision a disposable Ubuntu test environment.
2. Install the required rsyslog packages.
3. Review the isolated test configuration.
4. Create the required temporary work directory.
5. Validate the configuration using `rsyslogd -N1`.
6. Start a separate rsyslog test instance.
7. Send a known synthetic Syslog message to TCP port 15514.
8. Verify the message is written to the expected test archive.
9. Confirm that the message is not duplicated.
10. Stop the isolated test instance.
11. Record the test results.
12. Remove only the temporary test resources.

For the v0.6.0 automated smoke test, use `-i NONE` to avoid PID-file creation under AppArmor. A manually launched instance requires separate PID and lifecycle planning.

Do not run the isolated test configuration against the production collector.

### 14.8 Archive Rotation and Retention Testing

Archive lifecycle testing should cover both supported archive management strategies.

#### Fixed-Name Archives

Test:

- Logrotate configuration parsing
- Hourly rotation scheduling
- Archive compression
- Delayed compression
- Rotation count behavior
- File ownership and permissions
- Rsyslog file reopening
- Continued log writing after rotation
- Disk capacity impact

#### Date-Stamped Archives

Test:

- Filename matching
- Dry-run behavior
- File age evaluation
- Modification-time checks
- Protection of active files
- Explicit deletion using `--apply`
- Exclusion of persistent queue directories
- Retention and recovery requirements

All destructive tests must use disposable synthetic archives.

Production archive deletion must not be used as a routine validation method.

### 14.9 Persistent Queue Interruption and Recovery Testing

Persistent queue testing should be performed using a disposable collector and isolated forwarding destination.

The objective is to validate buffering and recovery when a downstream destination becomes temporarily unavailable.

#### Recommended Test Sequence

1. Configure an isolated forwarding destination.
2. Configure a persistent rsyslog forwarding queue.
3. Confirm normal message forwarding.
4. Temporarily make the test destination unavailable.
5. Continue sending synthetic Syslog messages.
6. Observe queue growth.
7. Restore the test destination.
8. Observe queue processing and recovery.
9. Compare sent and received message counts.
10. Document message loss, duplication, or delivery delays.

#### Important Safeguards

- Do not interrupt production AMA.
- Do not delete production queue files.
- Do not simulate disk exhaustion on production storage.
- Do not modify production DCR associations.
- Do not assume successful queue recovery without evidence.

The existing persistent queue configuration remains a reference implementation.

### 14.10 Microsoft Sentinel Acceptance Validation

Microsoft Sentinel validation should be performed separately from local collector testing.

The acceptance process should verify:

1. Azure Monitor Agent installation and state
2. Data Collection Rule associations
3. Syslog facility configuration
4. CEF formatting
5. Expected source devices
6. CommonSecurityLog ingestion
7. Syslog ingestion
8. Duplicate event collection
9. Event timestamps
10. Ingestion latency

#### Example: Syslog Ingestion

```kql
Syslog
| where TimeGenerated >= ago(1h)
| summarize
    Events = count(),
    LastEvent = max(TimeGenerated)
    by Computer, Facility
| order by Events desc
```

#### Example: CEF Ingestion

```kql
CommonSecurityLog
| where TimeGenerated >= ago(1h)
| summarize
    Events = count(),
    LastEvent = max(TimeGenerated)
    by DeviceVendor, DeviceProduct
| order by Events desc
```

These queries provide ingestion visibility.

They do not independently prove that every source event was delivered.

For stronger validation, compare known synthetic test events against the corresponding source-side records.

### 14.11 Production Readiness Assessment

Before production deployment, review the following areas.

#### Infrastructure

- [ ] Ubuntu version confirmed.
- [ ] CPU and memory capacity reviewed.
- [ ] Disk capacity reviewed.
- [ ] Archive storage location confirmed.
- [ ] Queue storage location confirmed.
- [ ] Filesystem permissions reviewed.
- [ ] Network access controls confirmed.

#### Rsyslog

- [ ] Configuration syntax validation passes.
- [ ] Listener configuration reviewed.
- [ ] Routing rules validated.
- [ ] Local archive configuration validated.
- [ ] Persistent forwarding queue configured.
- [ ] Duplicate forwarding actions excluded.
- [ ] Rsyslog service recovery behavior reviewed.

#### Archive Management

- [ ] Archive strategy selected.
- [ ] Retention requirements approved.
- [ ] Logrotate policies reviewed.
- [ ] Existing rotation schedules checked.
- [ ] Compression behavior validated.
- [ ] Active archive files protected.
- [ ] Persistent queue directories excluded.
- [ ] Disk monitoring configured.

#### Microsoft Sentinel

- [ ] AMA installation validated.
- [ ] DCR associations reviewed.
- [ ] Syslog ingestion validated.
- [ ] CEF ingestion validated.
- [ ] Duplicate ingestion checked.
- [ ] Expected source devices confirmed.
- [ ] Ingestion latency reviewed.

#### Security

- [ ] Production credentials protected.
- [ ] Customer-specific information excluded from public repositories.
- [ ] Network access restricted.
- [ ] Configuration permissions reviewed.
- [ ] Logs protected against unauthorized access.
- [ ] Security review completed.

#### Recovery

- [ ] Configuration backup completed.
- [ ] Rollback procedure documented.
- [ ] Queue recovery procedure reviewed.
- [ ] Archive recovery procedure reviewed.
- [ ] Service recovery procedures validated.
- [ ] Deployment approval obtained.

### 14.12 Validation Evidence Requirements

Every integration test should produce traceable evidence.

Recommended evidence fields:

| Field | Description |
|---|---|
| Test ID | Unique test identifier |
| Test name | Validation scenario |
| Environment | Test or production |
| Ubuntu version | Operating system version |
| Rsyslog version | Installed rsyslog version |
| Git commit | Tested repository commit |
| Configuration | Configuration under test |
| Test command | Command executed |
| Expected result | Acceptance criteria |
| Actual result | Observed outcome |
| Status | Passed, Failed, or Not Executed |
| Evidence | Logs, screenshots, or output |
| Tested by | Responsible engineer |
| Test date | Execution date |
| Remarks | Findings and corrective actions |

Do not mark a test as passed unless supporting evidence exists.

### 14.13 Rollback and Recovery

Production deployment must include a documented rollback procedure.

The procedure should identify:

1. Existing configuration backup
2. Files introduced or modified
3. Services affected
4. Expected rollback behavior
5. Archive and queue preservation requirements
6. Validation after rollback
7. Responsible implementation team
8. Required customer approvals

Do not delete persistent queue files as part of routine rollback.

Do not automatically restart AMA if it was intentionally stopped.

### 14.14 Integration Validation Documentation

See:

- docs/integration-validation.md
- docs/installation.md
- docs/troubleshooting.md
- docs/recovery.md
- docs/persistent-queues.md
- docs/queue-recovery.md
- docs/archive-strategies.md
- docs/ci-validation.md

**Status:** v0.5.0 pre-release published. Production validation pending.

---

## 15. Security and Contribution Policy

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

## 16. Implementation Status

| Capability | Current state |
|---|---|
| UDP/TCP 514 listener templates | Reference templates available |
| Device-based local archiving | Reference templates available |
| Persistent disk-assisted forwarding queue | Sanitized historical reference template added |
| Queue recovery documentation | Added |
| Queue storage inspection | Added |
| Queue capacity limits | Requires environment-specific sizing |
| Fixed-name hourly log rotation | Reference template available |
| Hourly systemd service and timer | Reference templates available |
| Archive compression | Included in fixed-name rotation policy |
| Date-stamped archive retention | Dry-run-first reference script added |
| Standard archive strategies | Fixed-name and date-stamped references added |
| Archive monitoring v2 | Added; production validation pending |
| Archive retention | Environment-specific sizing required |
| Daily rotation reference | Available for fixed filenames |
| GitHub Actions CI | Implemented in v0.4.0 |
| Bash syntax validation | Configured in CI |
| ShellCheck validation | Configured in CI |
| Python syntax validation | Configured in CI |
| Python retention unit tests | Added |
| Logrotate debug validation | Configured in CI |
| Basic sensitive filename checks | Configured in CI |
| Full rsyslog integration tests | Limited v0.6.0 smoke test implemented; full end-to-end tests pending |
| Collector preflight validation | Read-only reference script added |
| Isolated rsyslog test configuration | Reference fixture added |
| Isolated rsyslog syntax testing | Passed in GitHub Actions Ubuntu runner |
| Disposable collector functional testing | v0.6.0 localhost TCP smoke test passed in CI; broader tests pending |
| Archive lifecycle integration testing | Documented; execution pending |
| Persistent queue recovery simulation | CI validated for receiver outage (10/10), run `51972828911` |
| Graceful-restart queue persistence | Experimental CI validated (10/10, no duplicates), run `51982110656` |
| Crash recovery and forced disk spill | Not tested |
| Microsoft Sentinel acceptance testing | Documented; execution pending |
| Production readiness assessment | Checklist added |
| Integration test evidence requirements | Documented |
| Microsoft Sentinel / AMA integration | Documentation and validation guidance |
| Automated DCR deployment | Not implemented |
| Customer-specific Vitasoy overlay | Sanitized examples only |
| Production validation | Required before deployment |

---

## 17. Versioning and Changelog

This project follows Semantic Versioning.

### Version History

| Version | Description | Status |
|---|---|---|
| v0.1.0 | Initial repository baseline | Released |
| v0.2.0 | Persistent queue management and recovery | Pre-release published |
| v0.3.0 | Hourly log rotation and retention | Pre-release published |
| v0.3.1 | Standard archive management and retention hardening | Pre-release published |
| v0.4.0 | Automated validation and testing | Pre-release published |
| v0.5.0 | Integration validation and production readiness | Pre-release published |
| v0.6.0 | Functional localhost TCP Syslog smoke test | Pre-release published |
| v0.7.0 | Receiver outage and graceful-restart queue recovery | Pre-release published |

The v0.8.0 deployment milestone is under development. v0.7.0 has a confirmed GitHub tag and pre-release; v0.8.0 remains in development.

See [CHANGELOG.md](CHANGELOG.md) for the complete change history.

### Development Workflow

Changes follow this process:

1. Design
2. Implement
3. Validate
4. Document
5. Commit
6. Push
7. Review CI results
8. Tag
9. Release
10. Package
11. Verify published assets

Production configuration changes require separate validation and approval.

---

## 18. References

### Rsyslog

- [Rsyslog Documentation](https://www.rsyslog.com/doc/)
- [Understanding Rsyslog Queues](https://docs.rsyslog.com/doc/concepts/queues.html)
- [Rsyslog Queue Parameters](https://docs.rsyslog.com/doc/rainerscript/queue_parameters.html)

### Microsoft Sentinel

- [Syslog and CEF via AMA](https://learn.microsoft.com/en-us/azure/sentinel/cef-syslog-ama-overview)
- [Configure Syslog and CEF Collection](https://learn.microsoft.com/en-us/azure/sentinel/connect-cef-syslog-ama)

---

## 19. License

No license is granted by default.

Add an appropriate LICENSE file before publishing the project for public reuse.

---

## Disclaimer

The configurations and scripts in this repository are provided as technical reference material.

They must be reviewed, tested, and adapted to the target environment.

The repository does not guarantee uninterrupted log collection, persistent message delivery, or successful Microsoft Sentinel ingestion.

Always preserve existing production configurations and maintain a tested rollback procedure.

## 20. Automated Functional Rsyslog Smoke Test (v0.6.0)

### 20.1 Purpose and verified result

The v0.6.0 GitHub Actions workflow runs `sudo python3 scripts/test-functional-rsyslog.py` on an Ubuntu 24.04 disposable runner. The test starts a separate rsyslog instance, sends one synthetic RFC 5424-style Syslog message over loopback TCP, and checks that the unique marker appears exactly once in the local archive.

**Evidence:** GitHub Actions run `51968822564` succeeded on 2026-12-26 and reported:

```text
PASS: exactly one synthetic event archived
```

This establishes a limited local transport-and-archive smoke test, **not** full delivery assurance, production readiness, AMA forwarding, or Sentinel ingestion.

### 20.2 Files and isolation

| Component | Location / value |
| --- | --- |
| CI workflow | `.github/workflows/validate.yml` |
| Test script | `scripts/test-functional-rsyslog.py` |
| Test documentation | `docs/functional-ci.md` |
| Configuration | `/etc/rsyslog.d/functional-smoke-ci.conf` |
| Local output | `/var/log/rsyslog-functional-ci/events.log` |
| Work directory | `/var/spool/rsyslog/functional-ci/` |
| Listener | `127.0.0.1:15514` (TCP only) |
| PID handling | `rsyslogd -i NONE` |

The script refuses to overwrite existing test paths, checks that the TCP port is initially available, validates configuration syntax with `rsyslogd -N1`, starts a separate foreground daemon, sends a UUID-marked event, verifies its archive occurrence, terminates the process, and removes its test paths. The CI runner is disposable; **never run this script on a production collector**.

### 20.3 Run and inspect the CI test

```bash
# Disposable Ubuntu CI runner only, with rsyslog installed
sudo python3 scripts/test-functional-rsyslog.py
```

From a workstation with GitHub CLI:

```powershell
gh run view 51968822564 `
  --repo pir8g33k/ubuntu-rsyslog-sentinel-collector `
  --log | Select-String -Pattern 'PASS: exactly one synthetic event archived'
```

The test checks one unique marker and includes a brief duplicate-settling interval. It does not prove sustained load handling, exactly-once delivery across restarts, or downstream ingestion completeness.

### 20.4 AppArmor and PID troubleshooting

Ubuntu 24.04's runner enforced an rsyslog AppArmor profile. The first test failed while creating `/run/rsyslog-functional-ci.pid` (`Permission denied`, rsyslog error `-3000`). The corrected test uses `-i NONE`, relying on Python's `subprocess.Popen` for lifecycle management. Configuration and archive paths use locations allowed by the runner profile. Do not disable AppArmor to make CI pass.

Earlier v0.5.0 syntax validation also exposed an unnecessary `module(load="omfile")` directive and a configuration read restriction. The test fixture no longer explicitly loads `omfile`, and CI stages the syntax fixture under `/etc/rsyslog.d/`.

### 20.5 Logrotate CI correction

Logrotate examples are copied to a temporary directory as root-owned files before `logrotate --debug` runs. CI also examines diagnostics for errors. This avoids the earlier false-positive workflow where logrotate ignored repository-owned examples. Debug mode still does not perform a real rotation or validate file reopening.

### 20.6 Remaining acceptance tests

- Receiver-outage recovery and graceful-restart replay have passed synthetic CI tests in v0.7.0; crash recovery, forced disk spill, sustained-load durability, and production recovery remain untested.
- Actual archive rotation, compression, and file reopening while logs are being written.
- Multiple events, throughput, sustained load, failure injection, and restart behavior.
- AMA forwarding, DCR associations, CEF/Syslog table ingestion, and duplicate detection in Microsoft Sentinel.
- Production filesystem permissions, capacity, retention, rollback, and customer acceptance.

Record environment, commit SHA, workflow run, test output, expected result, and limitations for each acceptance activity. Production validation is separate from GitHub CI.
---

## 21. Automated Queue Recovery and Graceful-Restart Persistence (v0.7.0)

### 21.1 Scope

v0.7.0 extends the disposable Ubuntu 24.04 CI tests with two distinct scenarios:

1. **Receiver-outage recovery:** rsyslog remains running while the TCP destination becomes unavailable, then resumes forwarding when it returns.
2. **Graceful-restart persistence:** rsyslog is stopped using SIGTERM while the destination is unavailable; saved queue files are retained and replayed after restart with the receiver online.

These tests use synthetic messages and localhost TCP receivers. They do not exercise AMA, Microsoft Sentinel, or a production collector.

### 21.2 Test files and workflows

| Component | Path | Purpose |
|---|---|---|
| Queue fixture | `configs/integration/queue-recovery/queue-recovery.conf.example` | Isolated TCP forwarding and disk-assisted queue |
| Outage recovery | `tests/integration/test_queue_recovery.py` | Receiver interruption without rsyslog restart |
| Persistence | `tests/integration/test_queue_persistence.py` | Graceful shutdown, queue-file inspection, and restart replay |
| Main CI | `.github/workflows/validate.yml` | Required validation including outage-recovery functional test |
| Experimental CI | `.github/workflows/queue-persistence-experimental.yml` | Manual `workflow_dispatch` persistence test |

The recovery test uses localhost TCP ports `15515` (input) and `15516` (output). The persistence test rewrites the fixture to use `15517` (input) and `15518` (output). All tests must run only on disposable Ubuntu runners as root, not on production collectors.

### 21.3 Verified receiver-outage recovery

GitHub Actions run **`51972828911`** passed:

- Three baseline events forwarded before the receiver outage.
- Seven additional events submitted while the receiver was unavailable.
- After the receiver returned, all ten unique events were received exactly once.

This verifies a bounded synthetic destination-outage scenario, not arbitrary outage durations or sustained-load durability.

### 21.4 Verified graceful-restart persistence

GitHub Actions run **`51982110656`** passed after correcting the receiver port mismatch:

```text
PASS: non-empty queue files exist after graceful shutdown
DIAGNOSTIC: device-to-ama-test.00000001: 10/10 expected IDs found in raw bytes
DIAGNOSTIC: Queue file device-to-ama-test.00000001, size=6080 bytes
DIAGNOSTIC: device-to-ama-test.qi: 0/10 expected IDs found in raw bytes
DIAGNOSTIC: Queue file device-to-ama-test.qi, size=578 bytes
DIAGNOSTIC: Receiver ready on 127.0.0.1:15518
DIAGNOSTIC: Rsyslog restarted, PID=2799
DIAGNOSTIC: Queue files after restart: [('device-to-ama-test.00000001', 6080), ('device-to-ama-test.qi', 578)]
PASS: all 10 queued events replayed exactly once after restart
NOTE: graceful shutdown persistence only; crash recovery and forced disk spill untested
```

The `.qi` file is queue metadata; not finding message IDs in its raw bytes is not evidence of message loss. The passing assertion is based on actual messages received after restart.

### 21.5 Failure investigation and correction

The earlier experimental run **`51978475269`** failed with zero of ten messages received and repeated `Connection refused` errors on `127.0.0.1:15518`. The persistence test had imported `start_receiver()` from the outage test, whose fixed listener port was `15516`. The corrected persistence test constructs `Receiver(('127.0.0.1', 15518), ...)` directly, verifies listener readiness, and stops rsyslog before the receiver during cleanup. No production queue configuration was changed.

### 21.6 Main CI evidence

- Main validation passed after experimental isolation: `51977250794`.
- Persistence-port fix push passed main CI: `51981078559`.
- Changelog update passed main CI: `51983006378`.
- Python bytecode ignore update passed main CI: `51983155607`.

The manually triggered persistence workflow remains separate from the required main CI checks. A green main workflow does not itself mean the experimental persistence test ran.

### 21.7 Running and reviewing the experimental test

From PowerShell with GitHub CLI access:

```powershell
gh workflow run queue-persistence-experimental.yml `
  --repo pir8g33k/ubuntu-rsyslog-sentinel-collector `
  --ref pir8g33k/JamesEduard

gh run list `
  --repo pir8g33k/ubuntu-rsyslog-sentinel-collector `
  --workflow queue-persistence-experimental.yml `
  --limit 3
```

Inspect the selected run ID using `gh run view <RUN_ID> --repo pir8g33k/ubuntu-rsyslog-sentinel-collector --log`. Do not assume the latest run passed until its status and assertions are reviewed.

### 21.8 Validation boundary and remaining work

**CI validated:** synthetic TCP receiver-outage recovery and graceful-shutdown/restart replay of ten events, with no duplicates in the tested runs.

**Not validated:** unexpected process crash or power loss, forced disk spill, prolonged backpressure, queue capacity exhaustion, archive rotation/reopening under live writes, AMA forwarding, Sentinel ingestion, or production deployment acceptance. Test results must not be presented as exactly-once delivery guarantees for production.

**Release status:** v0.7.0 is tagged and published as a GitHub pre-release (confirmed by `git tag --list` and `gh release list`). Review this README and `CHANGELOG.md`, validate the release commit, and publish only as a pre-release until the remaining acceptance work is completed.


## 22. v0.8.0 Development: Deployment Automation and Readiness (Unreleased)

This milestone introduces staged, opt-in deployment tooling. **Updates 01-06 are development checkpoints, not evidence of a successful fresh-VM installation or production deployment.** Do not treat a repository clone or a passing CI workflow as an installed collector.

### Components added in Updates 01-06

| Update | Component | Files |
|---|---|---|
| 01 | Installation bootstrap | `scripts/install-collector.sh` (verify exact filename against tracked tree before use) |
| 02 | Configuration generation | `scripts/generate-collector-config.sh`, `docs/generator-instructions.md` |
| 03 | Date-stamped archive retention scheduling references | `systemd/rsyslog-archive-retention.service.example`, `systemd/rsyslog-archive-retention.timer.example`, `docs/retention-scheduling.md` |
| 04 | Controlled deployment and rollback references | `scripts/deploy-collector.sh`, `scripts/rollback-collector.sh`, `docs/deployment-rollback.md` |
| 05 | Read-only orchestration and health inspection | `scripts/setup-collector.sh`, `docs/automated-deployment.md` |
| 06 | Deployment readiness and acceptance runbook | `docs/deployment-readiness.md` |

The Update 01 bootstrap filename is `scripts/install-collector.sh`. Update 07 safety hardening is implemented as a development candidate, but VM activation and rollback testing remain pending.

### Safe review sequence

1. Review `docs/deployment-readiness.md` and inventory active listeners, forwarding actions, archive paths, timers, AMA/DCR configuration and existing backups.
2. Review the generated configuration without installing it. Ensure no duplicate `imudp`/`imtcp` port 514 listeners or duplicate `omfwd` actions.
3. Run read-only checks on a disposable Ubuntu 24.04 VM: `sudo bash scripts/preflight-collector.sh` and `sudo bash scripts/setup-collector.sh --health`.
4. Validate staged rsyslog syntax using `rsyslogd -N1 -f <staged-config>`. Verify queue storage and `/data/syslog` are not targeted by cleanup.
5. Do not activate configuration until backup integrity, restore behavior, service lifecycle and conflict detection have been tested on the VM.
6. After controlled activation in a disposable environment, verify local archives, queue recovery, rotation behavior, and separately AMA/DCR/Sentinel ingestion if configured. Record actual outputs.

**Deployment boundary:** No automatic AMA installation, DCR creation, production service restart, production activation, or guaranteed rollback is established by Updates 01-06. Archive and queue data must be preserved. The retention timer is an example, not evidence of an enabled schedule.

**Release status:** v0.8.0 remains unreleased. Update README and CHANGELOG as development changes land, review CI and disposable-VM acceptance, then decide whether a pre-release is appropriate.


#### Update 07: Deployment safety hardening (unreleased)

- `scripts/deploy-collector.sh`: refuses overwrites, existing deployment pointer, suspected existing inputs/rulesets/forwarding, and external includes; checks candidate syntax; creates a private configuration snapshot with SHA256 manifest and verifies it before installing a new drop-in.
- `scripts/rollback-collector.sh`: validates backup hashes and checks for unexpected changes to existing live drop-ins before removing only the generated drop-in. Saves a pre-rollback snapshot.
- Both scripts default to dry-run. Mutation requires **both** `--apply --ack-disposable-vm`. This flag is an operator acknowledgment, **not** proof the host is disposable. Never run `--apply` on a production collector.
- Neither script intentionally modifies `/data/syslog` or `/data/rsyslog-queue`. No AMA restart or DCR change is performed.
- The conflict scan is conservative and may reject legitimate configurations. It is not a full rsyslog semantic parser. A restart failure requires manual investigation; neither script guarantees transactional recovery.
- See `docs/deployment-rollback.md` for safety gates and VM acceptance steps. **Only Bash syntax checking was performed on the candidate scripts; ShellCheck, GitHub Actions, and disposable-VM runtime validation remain pending.**

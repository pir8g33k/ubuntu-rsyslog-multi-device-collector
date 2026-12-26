# Deployment and rollback: v0.8.0 Update 07

> **Experimental, disposable Ubuntu 24.04 VM only.** These scripts are not production-approved or transaction-safe. Back up the VM first.

## Scope

- Install a single new `/etc/rsyslog.d/50-generated-collector.conf` drop-in, never overwrite it.
- Refuse potential conflicting listeners, rulesets or forwarding actions. This conservative grep scan is not a complete parser and may produce false positives or miss complex conflicts. Manually inspect all included configuration.
- Keep `/data/syslog` and `/data/rsyslog-queue` untouched. Never delete or rotate rsyslog queue files to recover a deployment.
- No AMA restart, Sentinel DCR change or production activation.

## Prerequisites

- Disposable Ubuntu 24.04 VM with a separate mounted `/data` filesystem and the expected archive/queue directories.
- `rsyslogd`, `systemctl`, `sha256sum`, and standard GNU utilities installed.
- Candidate `build/50-generated-collector.conf` manually reviewed, with no conflicting rules.
- Existing `/etc/rsyslog.conf` and `/etc/rsyslog.d` reviewed, plus a full VM snapshot for independent recovery.

## Dry run first

```bash
sudo bash scripts/deploy-collector.sh --candidate build/50-generated-collector.conf
```

The dry run checks preconditions, conflict patterns and isolated candidate syntax; it does not install or restart anything. A passing dry run does **not** prove integrated behavior.

## Disposable VM activation (only after approval)

```bash
sudo bash scripts/deploy-collector.sh --candidate build/50-generated-collector.conf --apply --ack-disposable-vm
```

The script creates a private snapshot under `/var/backups/rsyslog-deploy.*`, writes `SHA256SUMS`, verifies its files, installs the new drop-in, validates integrated syntax, and restarts rsyslog. After a successful restart it records `/var/lib/rsyslog-deploy-last-backup`. If activation fails, the script removes the candidate and requires manual service recovery. It does not promise automatic rollback.

## Rollback

```bash
sudo bash scripts/rollback-collector.sh
# Only on a disposable VM, after reviewing the dry-run result:
sudo bash scripts/rollback-collector.sh --apply --ack-disposable-vm
```

Rollback verifies the snapshot hashes, refuses unexpected or modified existing drop-ins, takes a pre-rollback snapshot, removes only the generated drop-in, checks syntax, and restarts rsyslog. If the service fails to recover, **stop and investigate manually** using the retained snapshots. The backup pointer is removed only after success.

## Acceptance evidence before any release

1. Bash syntax and ShellCheck warnings resolved; GitHub Actions passes on the exact commit.
2. Disposable-VM dry run refuses an existing listener, unexpected drop-in, symlink and second deployment.
3. Backup manifest verifies before activation; tampering causes rollback to refuse.
4. Successful installation and rollback preserve original configuration and service health.
5. Failed activation and interrupted rollback are tested with a recoverable VM snapshot.
6. Confirm no archive or queue files were modified, then separately test log collection, forwarding and AMA/Sentinel ingestion.

**Not yet tested:** integrated runtime activation, backup restoration after service failure, crash interruption, and production behavior.

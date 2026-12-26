# v0.8.0 safe deployment and rollback candidate

**Status: untested on Ubuntu. Do not use on production.** These scripts are conservative development candidates for a disposable Ubuntu 24.04 VM. They do not manage AMA installation, DCRs, retention timers, or health monitoring.

## Preconditions
- `/data` is mounted and `/data/syslog`, `/data/rsyslog-queue` already exist.
- The generator has produced `build/50-generated-collector.conf` and you have reviewed its device routing and AMA port.
- Existing rsyslog inputs and forwarding are absent. The deploy script refuses detected conflicts rather than merging rules.
- Have console access and a VM snapshot before any `--apply` action.

## Deployment sequence

```bash
sudo bash scripts/deploy-collector.sh
# Review output, current rsyslog configuration, candidate and service state.
sudo bash scripts/deploy-collector.sh --apply
```

Dry-run performs prerequisites and isolated syntax validation. Apply backs up `/etc/rsyslog.conf` and `/etc/rsyslog.d`, stages one generated drop-in, checks integrated syntax, then restarts rsyslog. A failure attempts to remove the candidate and restart the old configuration, but **automatic recovery is not guaranteed**.

## Rollback

```bash
sudo bash scripts/rollback-collector.sh
sudo bash scripts/rollback-collector.sh --apply
```

Rollback reads the recorded backup and preserves a pre-rollback snapshot. It does not delete queue files or archives. If unknown drop-ins are detected, it stops for manual recovery.

## Limitations
- Static checks cannot prove absence of all duplicate rules, includes or plugin side effects.
- No integration or runtime validation has been performed. Backups and rollback must be exercised on a disposable VM before trust.
- The generator currently groups by observed source IP, not verified device type.
- Successful syntax and service status do not prove AMA or Sentinel ingestion.
- Production change control, AppArmor, ownership, retention, storage sizing and monitoring remain separate acceptance items.

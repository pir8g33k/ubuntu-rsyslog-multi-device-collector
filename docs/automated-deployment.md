# v0.8.0 Update 05: Deployment orchestration and health checks

**Development status:** Read-only orchestrator prepared; Ubuntu runtime validation pending. No production installation or automatic activation is claimed.

## Purpose

`scripts/setup-collector.sh` brings together the existing preflight and health-check scripts without creating a second monitoring system. It is **read-only** and deliberately has no `--apply` option.

## Usage on a disposable Ubuntu 24.04 VM

From the repository root:

```bash
bash scripts/setup-collector.sh
bash scripts/setup-collector.sh --health
```

The first command checks the OS, mounted `/data`, required directories and deployment files, and runs the existing read-only preflight. `--health` additionally runs the existing service, queue, and archive checks.

## Interpretation

- `check-services.sh` checks rsyslog and `azuremonitoragent`; AMA may not yet be installed on a fresh collector. It currently displays legacy `/var/log` and `/var/spool/rsyslog` disk usage, so also inspect `/data`.
- `check-queues.sh` reports queue-directory size and file count, **not rsyslog message depth or Sentinel ingestion**.
- `check-archive-rotation-v2.sh` checks the **fixed-name rotation** timer, which may intentionally be absent when using the v0.8.0 **daily date-stamped** archive strategy. The separate `rsyslog-archive-retention.timer` runs dry-run retention; do not enable two archive-management strategies on the same files.
- `preflight-collector.sh` performs installed configuration syntax checks but cannot prove end-to-end forwarding.
- Microsoft Teams notification automation stays in the separate `ubuntu-syslog-teams-monitor` project.

## Future activation path (not orchestrated yet)

1. Prepare a separate mounted `/data` filesystem and review permissions.
2. Review `configs/collector.env.example` and the generated configuration.
3. Review the installer, backup, conflict checks and rollback scripts before using them.
4. Validate isolated and integrated rsyslog syntax on a disposable VM.
5. Confirm AMA TCP listener, DCR, facility mapping and Sentinel ingestion independently.
6. Review and enable the dry-run retention timer only after observing output.

**Do not run `deploy-collector.sh --apply` or `rollback-collector.sh --apply` on production.** Both remain untested development candidates. Their current backup and recovery behavior needs a dedicated disposable-VM exercise.

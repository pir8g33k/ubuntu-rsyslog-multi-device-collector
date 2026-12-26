# v0.8.0 deployment bootstrap (initial milestone)

**Scope:** Fresh disposable Ubuntu 24.04 LTS VM with an already mounted, separate `/data` filesystem. No disk partitioning, formatting, production deployment, AMA installation, DCR creation, or automatic forwarding activation.

1. Inspect the scripts and `configs/collector.env.example` before execution.
2. On a disposable VM, run `sudo bash scripts/install-collector.sh` (read-only preflight).
3. If preflight succeeds, run `sudo bash scripts/install-collector.sh --apply` to install rsyslog and provision missing archive/queue directories.
4. Run `sudo bash scripts/verify-deployment.sh`.
5. Review the existing generic rsyslog templates, route design, archive retention, AMA integration and rollback plan before activating any live configuration. Do **not** add a second forwarding action to an existing ruleset.

## Safety and limitations

- The bootstrap refuses to run without a separate `/data` mount and never formats disks.
- The script does not overwrite active rsyslog configuration, restart services, or alter existing directories.
- It installs rsyslog with apt, which may start a service under Ubuntu package defaults. Use only on a disposable VM until reviewed.
- It does not deploy routing, logrotate, retention, AMA or health monitoring yet. These are follow-on implementation stages, not completed automation.
- The script has no automatic rollback; package changes must be reverted through a separately reviewed plan.
- A successful `rsyslogd -N1` proves syntax only, not ingestion into Sentinel.
- Customer-specific configurations and credentials must stay outside the public repository.

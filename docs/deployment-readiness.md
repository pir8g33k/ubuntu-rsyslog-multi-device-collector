# v0.8.0 Update 06: Fresh Ubuntu Collector Deployment Readiness

**Status:** Planning and static review only. The v0.8.0 installer, generator, activation and rollback scripts have **not** been validated together on a fresh Ubuntu VM. Do not run `--apply` in production.

## 1. Intended deployment

- Fresh **Ubuntu Server 24.04 LTS** virtual machine.
- Dedicated data filesystem mounted at `/data` **before** running the bootstrap. No automated partitioning or formatting.
- UDP/TCP 514 ingestion from approved FortiGate, WatchGuard, VMware ESXi/vCenter and Linux senders, restricted by network firewall rules.
- Local per-observed-source-IP archives under `/data/syslog/by-source/<sender-ip>/YYYY-MM-DD.log`.
- Separate forwarding queue under `/data/rsyslog-queue`, preserving the reference `LinkedList`/`queue.saveOnShutdown="on"` design.
- Proposed local AMA listener `127.0.0.1:28330`, subject to actual AMA/DCR configuration confirmation.
- Daily date-stamped archive retention **dry-run only**, initially 14 days.
- Existing read-only service, queue, archive and preflight scripts; Teams notifications remain in the separate `ubuntu-syslog-teams-monitor` project.

## 2. Readiness checklist before any installation

| Gate | Required evidence | Status |
|---|---|---|
| VM and access | Ubuntu 24.04 version, console access, VM snapshot/rollback access | Pending |
| Storage | `findmnt /data`, `df -h /data`, adequate free space and permissions | Pending |
| Network | Approved sender list, firewall rules for UDP/TCP 514, NAT/relay mapping | Pending |
| AMA | Installed agent version, listener address/port, DCR association and destination table | Pending |
| Config conflict | Inventory of existing `/etc/rsyslog.conf` and `/etc/rsyslog.d` listeners/actions | Pending |
| Retention | Approved retention period and storage forecast, no conflicting logrotate policy | Pending |
| Security | No customer secrets in repository, least-privilege ownership and AppArmor review | Pending |
| Recovery | Snapshot, backup location, tested restoration and console access | Pending |
| CI | Latest `validate.yml` run for the proposed deployment commit | Pending |

## 3. Deployment file map

| File | Role | Runtime status |
|---|---|---|
| `scripts/install-collector.sh` | Prerequisites, package and directory bootstrap | Not Ubuntu-tested |
| `configs/collector.env.example` | Initial reference settings | Not a deployed environment file |
| `scripts/generate-collector-config.sh` | Generates candidate config into `build/` | Bash syntax checked; rsyslog syntax not yet tested |
| `scripts/deploy-collector.sh` | Candidate validation, backup, optional activation | **Experimental; do not apply yet** |
| `scripts/rollback-collector.sh` | Optional restore from deployment backup | **Experimental; do not apply yet** |
| `scripts/verify-deployment.sh` | Read-only local verification | Not Ubuntu-tested |
| `scripts/setup-collector.sh` | Read-only readiness and health orchestration | Bash syntax checked; not Ubuntu-tested |
| `retention/date-stamped/retention.py` | Dry-run-first date-stamped retention | Existing script; no live cleanup acceptance |
| `systemd/rsyslog-archive-retention.*.example` | Daily dry-run scheduling | Not enabled or runtime-tested |

## 4. Safe first-VM execution sequence

The commands below are for a **disposable Ubuntu VM**, not an existing collector. Work from the repository root after reviewing the files and confirming the correct commit.

### Phase A: Read-only inspection

```bash
cat /etc/os-release
findmnt /data
df -h /data
sudo rsyslogd -N1 -f /etc/rsyslog.conf
bash scripts/setup-collector.sh
```

A failed check is a stop condition, not permission to bypass it. The setup script may report missing packages and paths before bootstrap.

### Phase B: Bootstrap only after approval

```bash
sudo bash scripts/install-collector.sh
# Only on a disposable VM after reviewing the plan:
sudo bash scripts/install-collector.sh --apply
sudo bash scripts/verify-deployment.sh
```

**Note:** Package installation can start rsyslog through Ubuntu package defaults. This bootstrap does not configure a working end-to-end collector.

### Phase C: Generate and inspect the candidate

```bash
bash scripts/generate-collector-config.sh
cat build/50-generated-collector.conf
```

Review archive paths, source-IP routing, listener conflicts, queue storage, and AMA port. The generator refuses to overwrite an existing output; review an existing candidate before removing or regenerating it.

### Phase D: Activation gate (BLOCKED until fixes and VM validation)

`deploy-collector.sh --apply` is **not approved** for use yet. Review and correct these issues first:

1. Existing listener/forwarding conflict detection is conservative and may miss alternate rsyslog syntax, includes or plugin actions.
2. Validate the generated configuration with the actual rsyslog package, AppArmor profile and `/data` permissions.
3. Verify backup pointer creation and error handling (including missing `/var/lib` state) before installation.
4. Test rollback against a disposable VM snapshot; do not assume automatic restoration succeeds after a failed restart.
5. Decide whether the default Ubuntu configuration and the generated standalone configuration can coexist without duplicate inputs or forwarding.
6. Confirm actual AMA listener and DCR mapping before enabling forwarding; otherwise persistent queues can grow indefinitely.

No `--apply` deployment or rollback command is provided here because these gates remain open.

### Phase E: Retention (dry-run only)

```bash
sudo python3 retention/date-stamped/retention.py --root /data/syslog/by-source --days 14
```

The `systemd` retention service and timer are examples. Confirm the installed repository path, permissions and timer schedule before enabling. **Do not add `--apply`** to the retention service.

### Phase F: Read-only health checks

```bash
bash scripts/setup-collector.sh --health
sudo bash scripts/verify-deployment.sh
```

Interpret results carefully: queue-directory bytes are not rsyslog queue depth; active services and listening sockets do not prove Sentinel ingestion. The legacy archive rotation check reports a fixed-name timer, whereas the proposed archives are daily date-stamped.

## 5. Acceptance evidence to capture later

Record the VM OS/build, disk mounts, repository commit, rsyslog/AMA versions, command and exit code, sanitized output, expected versus observed result, owner and date.

- UDP and TCP Syslog received from approved synthetic senders.
- Archive file created under the correct per-source-IP directory and daily filename.
- No duplicate listener or unintended second forwarding action.
- AMA listener availability and actual forwarding, then Sentinel `Syslog`/`CommonSecurityLog` ingestion as applicable.
- Persistent queue location, bounded outage recovery and capacity behavior (not inferred from bytes alone).
- Retention dry-run output, service/timer behavior and no queue deletion.
- Snapshot-backed rollback restores configuration and rsyslog service, without losing archive or queue files.
- Monitoring checks report the correct `/data` volumes; separate Teams monitor is independently validated if deployed.

## 6. Decision and release boundary

**Update 06 is documentation only.** It does not make v0.8.0 production-ready. Do not tag or publish v0.8.0 as a validated deployment release until activation/rollback defects are addressed and a disposable Ubuntu 24.04 deployment has passed the acceptance gates. Preserve the published v0.7.0 release unchanged.

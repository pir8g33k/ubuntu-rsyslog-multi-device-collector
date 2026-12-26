# Queue recovery runbook (non-destructive)

1. Record UTC/HKT time, rsyslog and AMA service state, disk/inode usage, listener state, and queue directory size.
2. Confirm whether AMA was intentionally stopped; do **not** restart it automatically.
3. Check for disk exhaustion and rsyslog errors. Confirm archive rotation is working and queue files are outside rotation patterns.
4. Identify the current spool path from rsyslog config, not merely from a directory's existence. Back up configuration before modifying it.
5. Do not move, delete, rename or truncate live `.qi`/queue segment files. If migration is required, plan an approved stop, consistent backup/copy, ownership check and controlled restart. Do not treat an rsync of active files as a guaranteed consistent queue snapshot.
6. After downstream service recovery is approved, monitor queue size, rsyslog suspend/resume logs, and actual Sentinel arrival. A falling queue directory size alone does not prove every event was ingested.
7. Document event gaps, source transport (UDP vs TCP), disk pressure and any dropped messages.

## Read-only checks

```bash
systemctl is-active rsyslog azuremonitoragent || true
df -h / /data
df -i / /data
sudo du -sh /data/rsyslog-queue /data/syslog 2>/dev/null
sudo grep -RniE 'queue\.|workDirectory|spoolDirectory' /etc/rsyslog.conf /etc/rsyslog.d/
sudo journalctl -u rsyslog -n 100 --no-pager
```

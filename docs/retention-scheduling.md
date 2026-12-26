# v0.8.0 retention scheduling candidate

These two systemd units run the existing `retention/date-stamped/retention.py` once per day in **dry-run mode**. No deletion is enabled.

## Assumptions
- Ubuntu 24.04, with `/data` already mounted.
- The repository is deployed at `/opt/ubuntu-rsyslog-sentinel-collector` (adjust `ExecStart` if installed elsewhere).
- Archive root is `/data/syslog/by-source`, containing per-source `YYYY-MM-DD.log` files.
- Retention starts at 14 days, subject to measured capacity and business requirements.

## Review and installation (disposable VM only)
1. Inspect the unit files and confirm the repository path and archive root.
2. Copy the `.example` files to `/etc/systemd/system/` **without** the `.example` suffix.
3. Run `sudo systemctl daemon-reload`.
4. Inspect `sudo systemctl cat rsyslog-archive-retention.service` and `sudo systemctl cat rsyslog-archive-retention.timer`.
5. Run `sudo systemctl start rsyslog-archive-retention.service` and review `sudo journalctl -u rsyslog-archive-retention.service -n 100 --no-pager`.
6. Only after reviewing the dry-run output, enable the timer using `sudo systemctl enable --now rsyslog-archive-retention.timer`.

**Do not add `--apply` to the service.** Enabling deletion requires a separate change review, backup and capacity policy. The existing retention script avoids symlink traversal but is not hardened against concurrent filesystem races. Do not target `/data/rsyslog-queue`.

No actual Ubuntu/systemd runtime validation has been performed yet.

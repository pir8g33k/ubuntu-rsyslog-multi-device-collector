# Standard archive strategies

Use **one** policy per archive file set.

## Fixed-name active files
- Use `logrotate/fixed-name-hourly.example` and a reviewed systemd timer/service from v0.3.0.
- Customize paths, ownership, permissions, retention and HUP/reopen behavior.
- Never use the sample unmodified in production. Validate with `logrotate -d`, then controlled test rotation and verify continued writes.
- Avoid overlapping distro logrotate policies; use a dedicated state file.

## Date-stamped files
- Use `retention/date-stamped/retention.py` for **age-based deletion only**. No automatic compression is included.
- Naming contract: `YYYY-MM-DD.log` only; does not handle other naming formats. Adjust via reviewed changes, not broad wildcards.
- Defaults to dry run, requires `--apply` for deletion; refuses root, `/data`, and any path containing `rsyslog-queue`.
- Uses filename date and modification date; does not follow symlinks. Still requires verifying active rsyslog writes and archive ownership.
- Example: `python3 retention/date-stamped/retention.py --root /data/syslog --days 14`.
- Only after review: append `--apply`. Test against synthetic files in a staging tree first.

## Shared data filesystem
- `/data/syslog` and `/data/rsyslog-queue` may share disk. Monitor both plus free space/inodes.
- `rotate 168` is a count, not a storage quota. No automatic deletion of queue files.
- Neither strategy guarantees Sentinel ingestion; validate AMA/DCR separately.

## Release status
v0.3.1 candidate reference only. This patch does not change the live collector or existing v0.3.0 templates.

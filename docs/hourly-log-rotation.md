# Hourly archive rotation (v0.3.0 candidate)

## Scope and safety
This is an **opt-in reference**, not a production export. It rotates only explicitly listed **fixed-name** archive files. Do not apply it to date-stamped rsyslog templates, wildcard all of `/data/syslog`, or rotate/delete `/data/rsyslog-queue` (the AMA forwarding queue).

Historical Vitasoy work used `/data` to protect the OS filesystem, but archives and queues share disk capacity. This package does not establish the exact live archive filenames or ownership. Validate those before deploying.

## Prerequisites
- Ubuntu with rsyslog, logrotate, and systemd.
- Existing fixed-name archives with known ownership and permissions. Example paths are placeholders.
- Audit the active rsyslog `omfile` templates and check for any existing logrotate/systemd timer to prevent duplicate rotation.
- Ensure enough free space for compression, delayed compression and downstream queue growth.

## Non-destructive validation
1. Inspect `sudo grep -RniE 'omfile|/data/syslog|dynaFile|template' /etc/rsyslog.conf /etc/rsyslog.d/`.
2. Confirm whether files are fixed-name or date-stamped; if date-stamped, **do not install this policy**. Use a separate audited retention design.
3. Review `systemctl list-timers --all '*logrotate*' '*rsyslog*'` and `/etc/logrotate.d/` for overlap.
4. Copy and customize the `.example` files to a staging location; run `sudo logrotate -d -s /tmp/rsyslog-rotation-test.status /path/to/staged-policy` (debug mode, no rotation).
5. Validate rsyslog HUP behavior and actual file reopen on a non-production collector. A `postrotate` signal is not proof of successful reopen.
6. Check `sudo rsyslogd -N1` before any rsyslog change.

## Deployment (only after approval)
- Install the audited policy as `/etc/logrotate.d/rsyslog-device-hourly`.
- Install the unit files without `.example` into `/etc/systemd/system/`.
- `sudo systemctl daemon-reload`
- `sudo systemctl enable --now rsyslog-archive-rotate.timer`
- Observe the next rotation and verify active writes continue into new files, compressed files are readable, and disk usage is controlled.

## Retention and capacity
`rotate 168` represents up to 168 hourly rotations (approximately 7 days if files rotate every hour); actual disk use depends on volume, compression, `notifempty`, and `delaycompress`. It is not a hard disk quota. Establish retention with the customer and capacity model first. `delaycompress` leaves the newest rotated file uncompressed. Monitor filesystem free space and inode consumption separately from queue growth.

## Rollback
`sudo systemctl disable --now rsyslog-archive-rotate.timer`; restore previous policy and unit backups; `sudo systemctl daemon-reload`. Do not delete rotated files or queue contents as a rollback step. Verify active writes and AMA ingestion separately.

## Important implementation caveat
The example uses HUP after rotation. Validate that the installed rsyslog version and output modules safely close/reopen the relevant files; do not assume it. If the collector writes date-stamped files, use an independent retention policy, not this logrotate example.

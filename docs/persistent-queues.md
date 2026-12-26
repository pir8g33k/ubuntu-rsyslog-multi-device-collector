# Persistent forwarding queues: reference design

## Status and scope

Sanitized documentation of a historical Ubuntu collector deployment. Not a drop-in configuration or proof of the live collector's current state. This is a **forwarding action queue** for rsyslog -> local Azure Monitor Agent (AMA), not a queue for local archives or AMA cloud uploads.

## Historical design

- A remote-device ruleset named `rs_device_logs` received appliance traffic.
- The forwarding action used `omfwd`, localhost TCP 28330, `RSYSLOG_SyslogProtocol23Format`, infinite retry, `LinkedList`, filename `device-to-ama`, and `saveOnShutdown=on`.
- Local archives were stored on a separate path under `/data/syslog/`.
- The disk-assisted forwarding queue was migrated from the small OS filesystem's `/var/spool/rsyslog/` to `/data/rsyslog-queue/` after backlog growth during an intentional AMA pause. The data filesystem was approximately 503 GB, but also hosted archives that previously exhausted it.
- This migration was intended to isolate the OS disk from queue growth, not to increase throughput or guarantee delivery.

## Queue placement and behavior

`queue.filename` is a **filename prefix**, not a path. Configure `queue.spoolDirectory="/data/rsyslog-queue"` on the action if supported by the installed rsyslog, or use the appropriate existing `global(workDirectory="/data/rsyslog-queue")` setting. Verify the effective live config and actual queue files before changing either. Do not silently replace a collector's workDirectory: other queues may share it.

Disk-assisted LinkedList normally uses RAM until pressure causes disk spill; `saveOnShutdown=on` preserves pending messages on graceful shutdown, but does not guarantee durability on abrupt power loss. TCP retries protect the local handoff while AMA is unavailable, not end-to-end ingestion into Sentinel. UDP source packets can still be lost before acceptance.

## Capacity policy

Do not copy arbitrary `queue.size`, watermarks, or `queue.maxDiskSpace` from examples. Derive limits from observed peak bytes/sec, outage tolerance, free space, archive retention, and post-outage drain rate. Reserve disk headroom; avoid queue and archive competing for the last free blocks. A queue disk limit can trigger backpressure and loss if producers continue sending.

The historical Teams monitor had warning/critical thresholds of 5/10 GiB queue-directory usage and 1/3 GiB/hour growth. Those are **alerts**, not rsyslog capacity settings. Directory size is not authoritative message depth.

## Integration rules

1. Keep exactly one forwarding action for each intended stream. Replace an action in-place, do not append a second one.
2. Preserve source routing for FortiGate CEF and WatchGuard/VMware Syslog. Do not add an unconditional `stop` before AMA forwarding.
3. Confirm local TCP listener, DCR associations and table routing separately. DCR filtering does not reclaim queue disk or archive disk.
4. Keep queue files outside logrotate targets. Never truncate/delete queue files to clear a backlog without a documented loss decision.
5. Do not automatically start AMA if it was intentionally paused to control Sentinel ingestion.

## Safe validation

```bash
rsyslogd -v
sudo rsyslogd -N1
sudo grep -RniE 'workDirectory|spoolDirectory|queue\.|omfwd|28330' /etc/rsyslog.conf /etc/rsyslog.d/
df -h / /data
sudo du -sh /data/rsyslog-queue /data/syslog 2>/dev/null
sudo ss -lntp | grep 28330 || true
sudo journalctl -u rsyslog -n 80 --no-pager
```

Review output for internal names and destinations before sharing. These checks do not prove cloud delivery. For a controlled outage test, use a nonproduction clone and verify queued messages drain after destination recovery, with independent `CommonSecurityLog` and `Syslog` checks.

## References

- https://docs.rsyslog.com/doc/concepts/queues.html
- https://docs.rsyslog.com/doc/rainerscript/queue_parameters.html
- https://learn.microsoft.com/en-us/azure/sentinel/cef-syslog-ama-overview

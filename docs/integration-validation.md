# v0.5.0 candidate: integration validation

## Purpose
Move beyond standalone syntax checks without touching a live customer collector. The reference configuration under `configs/integration/` uses a nonstandard TCP port (15514) and temporary paths. It is a **test fixture**, not a deployable collector or AMA integration.

## Test tiers
1. **Repository CI:** shell/python/logrotate debug checks (v0.4.0).
2. **Isolated rsyslog syntax:** `bash scripts/test-isolated-rsyslog.sh`; requires Ubuntu with rsyslog installed. This does not open a listener.
3. **Disposable VM functional test (manual):** copy the fixture, create a private work directory, launch a separate rsyslogd with an isolated pid file, send a known synthetic message to localhost:15514, confirm it appears once in the test archive, stop the test instance, and remove only test files. Review local rsyslog version flags before launching; do not run the fixture on the production collector.
4. **Archive lifecycle:** stage synthetic fixed-name and date-stamped archives; test logrotate debug and controlled rotation, check continued writes and compression; test retention dry-run before any `--apply`.
5. **Queue interruption/recovery:** on a disposable collector with an isolated destination, pause the receiver, inspect disk queue growth and recovery after resume; do not use production AMA as the simulated receiver.
6. **Sentinel acceptance (manual):** verify AMA/DCR associations, then query `Syslog` and `CommonSecurityLog` for known synthetic events and duplicates; record timestamps and ingestion latency. Never claim end-to-end delivery from a local syntax test.

## Safety and rollback
- Never include `/data/rsyslog-queue` in logrotate or retention targets.
- The preflight script is read-only, but syntax validation can still reveal sensitive paths in console output; treat logs as internal.
- Back up live config outside Git, obtain change approval, and verify rollback before deployment.
- Never automatically restart AMA; it may be intentionally stopped for ingestion-cap remediation.
- This package intentionally does not include automatic production deployment, queue fault injection, or Sentinel credentials.

## Acceptance evidence
Capture command, exit status, tested commit, Ubuntu/rsyslog versions, archive samples, queue statistics, AMA status, KQL result, and rollback outcome. Mark each test **passed, failed, or not executed**.

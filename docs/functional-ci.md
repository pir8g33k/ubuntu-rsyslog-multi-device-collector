# v0.6.0 candidate: isolated functional testing

This is an **experimental CI-only** TCP syslog smoke test. It starts a separate rsyslog process, sends a uniquely marked synthetic message to localhost:15514, and checks that the local output contains the marker exactly once. No AMA, Sentinel, or customer data is involved.

## Limitations and safety
- **Do not run on production**: the script launches rsyslog and opens a TCP listener.
- Test runs as root on a disposable Ubuntu runner; output and work paths are temporary.
- AppArmor may deny reading a temporary configuration or writing temporary output. A failure is evidence to diagnose, not permission to disable AppArmor. If necessary, stage only CI files in paths explicitly allowed by the runner's policy.
- This tests only the local TCP-to-archive path. Queue interruption/recovery, logrotate lifecycle, Sentinel ingestion and machine-readable JUnit reporting are **not implemented** in this patch.
- Existing v0.5.0 syntax validation stays unchanged. Add functional testing to CI only after reviewing the runner's filesystem permissions and AppArmor policy.

## Test command (disposable VM only)
`sudo python3 scripts/test-functional-rsyslog.py --port 15514`

## Acceptance
- Test rsyslog syntax succeeds.
- Listener becomes ready before timeout.
- One unique synthetic marker is received once in the test archive.
- Test process is terminated and temporary files are removed.
- Failure exits nonzero with a clear error.

## Next steps
Validate this harness in a disposable Ubuntu VM, then integrate it into a separate GitHub Actions job. Add queue recovery, archive lifecycle, and JUnit reporting as distinct tested changes rather than assuming they are covered.

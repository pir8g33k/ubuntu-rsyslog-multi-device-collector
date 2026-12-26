# CI validation (v0.4.0 candidate)

The GitHub Actions workflow runs on pushes and pull requests using Ubuntu 24.04. It validates Bash syntax, runs ShellCheck, Python unit tests, Python syntax, logrotate debug parsing, and a limited check for tracked sensitive filename extensions.

## Limitations
- `logrotate --debug` does not rotate files or prove rsyslog reopens active outputs.
- The rsyslog config examples are fragments, not a complete collector configuration; CI does **not** assert `rsyslogd -N1` on all examples. Validate a composed configuration in a dedicated integration test before claiming rsyslog compatibility.
- Secret filename checks do not detect secrets in text, log content, or screenshots. Human review and secret scanning remain required.
- GitHub Actions runner success does not establish production health, AMA/DCR ingestion, or retention safety.
- The tests use temporary synthetic files; `--apply` is never run on a live archive in CI.

## Local checks
```bash
python3 -m unittest discover -s tests -v
python3 -m py_compile retention/date-stamped/retention.py
find scripts -name '*.sh' -exec bash -n {} \\;
```

## Release process
Review the workflow and dependency versions; push to a feature branch, inspect the Actions result, and only then tag a pre-release. v0.3.1 remains unchanged.

# Recovery

Keep an access-controlled, timestamped backup outside the Git repository. Before rollback, preserve diagnostics and compare changed files. Restore only the affected rsyslog fragments and confirm `rsyslogd -N1` passes. Reload/restart rsyslog only in an approved window. Confirm local archives and downstream Sentinel ingestion independently. AMA may have been intentionally paused; obtain approval before changing its state.

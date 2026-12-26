# Troubleshooting

- `sudo rsyslogd -N1`: configuration syntax.
- `sudo systemctl status rsyslog --no-pager`: service state.
- `sudo ss -lunpt | grep ':514'`: listener status.
- `sudo tcpdump -ni any port 514 -c 20`: incoming traffic (may contain sensitive data).
- `sudo journalctl -u rsyslog -n 100 --no-pager`: errors and queue warnings.
- `df -h /var/log /var/spool/rsyslog`: free disk capacity.
- `sudo systemctl status azuremonitoragent --no-pager`: AMA state, not proof of ingestion.

Example Sentinel checks (adjust table, time window and filters):

```kusto
Syslog
| where TimeGenerated > ago(1h)
| summarize Events=count(), LastSeen=max(TimeGenerated) by Computer, Facility
| order by Events desc
```

```kusto
CommonSecurityLog
| where TimeGenerated > ago(1h)
| summarize Events=count(), LastSeen=max(TimeGenerated) by DeviceName
| order by Events desc
```

Use `ingestion_time()` separately to distinguish late arrival from event time. Check DCR association and transformation filters when traffic is received but absent in Sentinel.

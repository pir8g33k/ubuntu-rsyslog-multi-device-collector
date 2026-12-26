# Installation and controlled rollout

1. Back up current files: `sudo bash scripts/export-config.sh /root/rsyslog-backup-$(date +%Y%m%d)`.
2. Review existing `/etc/rsyslog.conf`, `/etc/rsyslog.d/`, AMA integration files, and DCR configuration. Never blindly replace them.
3. Copy only approved `.example` fragments, remove `.example`, and resolve the include ordering. The listener example references `remoteDevices`; both listener and ruleset must be present and parsed in a valid order. Prefer combining them into one file if order is uncertain.
4. Ensure archive directory ownership, permissions, AppArmor rules, firewall allowlists, and disk capacity are appropriate.
5. Run `sudo rsyslogd -N1` before any reload. Check `sudo journalctl -u rsyslog -n 100 --no-pager`.
6. Apply changes in a maintenance window, then verify TCP/UDP 514 packets, local archives, AMA health, and both Sentinel tables using KQL.
7. Roll back from the secure backup if messages stop flowing. Do not restart intentionally paused AMA without approval.

**Warning:** Templates are reference material, not drop-in production configuration. The rsyslog and AMA integration is deployment-specific.

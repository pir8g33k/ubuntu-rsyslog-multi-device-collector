# Vitasoy overlay (sanitized examples only)

This directory contains **no production configuration**. Files with `.example` are safe illustrative placeholders, not evidence of live settings. `.gitignore` excludes other files under `customers/` by default. Do not commit customer names, real hostnames, IPs, secrets, or raw syslog messages in public repositories. If public sharing is intended, rename this directory to a generic customer identifier.

The known scope includes FortiGate HA, WatchGuard, VMware ESXi, and vCenter. Confirm actual source identifiers and facility mappings from the live collector before implementing routing. Do not infer which FortiGate HA member is active.

FortiGate CEF and ordinary Syslog DCR routing must be validated in Azure to prevent duplicate ingestion. rsyslog local archive templates do not create DCRs or alter AMA. Preserve the currently deployed AMA/CEF integration configuration.

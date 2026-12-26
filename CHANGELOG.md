# Changelog

All notable changes to the Ubuntu rsyslog Sentinel Collector
repository will be documented in this file.

This project follows Semantic Versioning.

## [Unreleased]

### Added
- CHANGELOG.md for tracking repository changes and releases.
- .gitattributes to enforce consistent Linux line endings.
- Sanitized persistent rsyslog-to-AMA forwarding queue template.
- Persistent queue architecture and capacity planning documentation.
- Non-destructive queue recovery runbook.
- Read-only queue storage inspection script.

### Changed
- Updated README with persistent queue architecture and configuration guidance.
- Documented the historical queue migration from `/var/spool/rsyslog` to `/data/rsyslog-queue`.
- Expanded queue monitoring, troubleshooting, and recovery documentation.
- Updated implementation status to distinguish available templates from pending production validation.

### Notes
- Existing production rsyslog forwarding architecture remains unchanged.
- Persistent queue configuration is based on a historical Ubuntu collector deployment.
- Queue capacity limits require environment-specific sizing.
- Hourly log rotation remains planned for a future repository update.
- Production validation is required before deploying the reference templates.

## [0.1.0] - 2026-12-26

### Added
- Initial Ubuntu rsyslog collector repository.
- Sanitized rsyslog configuration templates.
- UDP and TCP syslog listener examples.
- Device-based local log archiving examples.
- Configuration validation scripts.
- Collector service health-check scripts.
- Configuration export utility.
- Log rotation reference template.
- Microsoft Sentinel troubleshooting documentation.
- FortiGate, WatchGuard, VMware ESXi, and vCenter examples.
- Customer-specific sanitized configuration directory.
- Installation and recovery documentation.
- Git ignore rules for sensitive configuration files.

### Notes
- Initial reference release.
- Production validation is still required.
- Persistent queues and hourly log rotation were planned for subsequent development.

### Source Commit
6420085

## Versioning

- MAJOR: Breaking configuration changes.
- MINOR: New features and functionality.
- PATCH: Bug fixes and documentation improvements.

## Release History

| Version | Description |
|---------|-------------|
| Unreleased | Repository maintenance and persistent queue reference implementation |
| v0.1.0 | Initial repository baseline |
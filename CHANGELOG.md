# Changelog

All notable changes to the Ubuntu rsyslog Sentinel Collector
repository will be documented in this file.

This project follows Semantic Versioning.

## [Unreleased]

### Added
- CHANGELOG.md for tracking repository changes and releases.
- .gitattributes to enforce consistent Linux line endings.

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
- Persistent queues and hourly log rotation are planned.

### Source Commit
6420085

## Versioning

- MAJOR: Breaking configuration changes.
- MINOR: New features and functionality.
- PATCH: Bug fixes and documentation improvements.

## Release History

| Version | Description |
|---------|-------------|
| v0.1.0 | Initial repository baseline |

# Changelog

All notable changes to the Ubuntu rsyslog Sentinel Collector
repository will be documented in this file.

This project follows Semantic Versioning.

---

## [Unreleased]

### Added
- Opt-in hourly logrotate reference configuration for fixed-name device archives.
- Dedicated systemd service for hourly archive rotation.
- Dedicated systemd timer for hourly rotation scheduling.
- Read-only archive rotation inspection script.
- Hourly log rotation deployment, validation, troubleshooting, and recovery documentation.

### Changed
- Updated README with hourly log rotation architecture and operational guidance.
- Expanded repository structure documentation to include systemd rotation components.
- Updated implementation status for hourly log rotation.
- Expanded deployment and validation checklists.

### Notes
- Hourly rotation templates require production validation.
- The supplied hourly logrotate policy applies to fixed-name archive files.
- Date-stamped rsyslog archives require a separate retention implementation.
- Persistent queue storage under `/data/rsyslog-queue` must remain excluded from archive rotation.
- Archive retention settings require environment-specific capacity planning.
- The next proposed release is `v0.3.0`.

---

## [0.2.0] - 2026-12-26

### Added
- Sanitized persistent rsyslog-to-AMA forwarding queue template.
- Persistent queue architecture and capacity planning documentation.
- Non-destructive queue recovery runbook.
- Read-only queue storage inspection script.
- CHANGELOG.md for tracking repository changes and releases.
- .gitattributes to enforce consistent Linux line endings.

### Changed
- Updated README with persistent queue architecture and configuration guidance.
- Documented the historical queue migration from `/var/spool/rsyslog` to `/data/rsyslog-queue`.
- Expanded queue monitoring, troubleshooting, and recovery documentation.
- Updated implementation status to distinguish available templates from pending production validation.
- Updated `.gitignore` to exclude local update packages.

### Notes
- Released as a GitHub pre-release.
- Persistent queue configuration is based on a historical Ubuntu collector deployment.
- Existing production rsyslog forwarding architecture remains unchanged.
- Queue capacity limits require environment-specific sizing.
- Production validation remains pending.
- Hourly log rotation was planned for subsequent development.

### Source Commit
c82a2ee

---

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
- Production validation was required.
- Persistent queues and hourly log rotation were planned for subsequent development.

### Source Commit
6420085

---

## Versioning

This project follows Semantic Versioning.

- MAJOR: Breaking configuration changes.
- MINOR: New features and functionality.
- PATCH: Bug fixes and documentation improvements.

Development changes remain under `[Unreleased]` until a new version is tagged.

---

## Release History

| Version | Description | Status |
|---------|-------------|--------|
| Unreleased | Hourly log rotation and retention reference implementation | Development |
| v0.2.0 | Persistent queue management and recovery | Pre-release |
| v0.1.0 | Initial repository baseline | Released |

---

## Release Process

Each release follows these steps:

1. Implement configuration and documentation changes.
2. Validate repository files and scripts.
3. Review security and customer-specific information.
4. Update README.md and CHANGELOG.md.
5. Commit changes to the development branch.
6. Push changes to GitHub.
7. Create an annotated Git tag.
8. Publish a GitHub release.
9. Generate a versioned ZIP package.
10. Attach the package to the GitHub release.
11. Verify the published package and release metadata.

Production deployment validation is performed separately from repository packaging.
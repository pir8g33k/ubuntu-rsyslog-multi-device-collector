# Changelog

All notable changes to the Ubuntu rsyslog Sentinel Collector
repository will be documented in this file.

This project follows Semantic Versioning.

---

## [Unreleased]

### Added

#### Automated Validation and Testing (v0.4.0 Development)

- GitHub Actions workflow for automated repository validation.
- Automated validation on GitHub pushes and pull requests.
- Ubuntu 24.04 GitHub Actions runner configuration.
- Bash syntax validation for repository shell scripts.
- ShellCheck static analysis for Bash scripts.
- Python syntax validation for date-stamped retention scripts.
- Python unit tests for archive retention safeguards.
- Logrotate configuration validation using debug mode.
- Basic detection of potentially sensitive tracked filenames.
- CI validation architecture and operational documentation.
- Automated validation checklist for release preparation.

#### Python Retention Unit Tests

- Dry-run preservation test for eligible archive files.
- Controlled deletion test using temporary synthetic files.
- Recently modified archive protection test.
- Persistent queue directory refusal test.

#### Documentation

- Added `docs/ci-validation.md`.
- Documented GitHub Actions workflow behavior.
- Documented local Bash and Python validation commands.
- Documented automated testing limitations.
- Added CI verification requirements to the release process.

### Changed

- Updated README with automated validation and testing architecture.
- Expanded repository structure documentation to include `.github/` and `tests/`.
- Expanded implementation status to identify CI capabilities.
- Expanded deployment validation checklist with CI requirements.
- Updated development workflow to require CI review before tagging.
- Clarified the distinction between automated repository validation and production collector validation.

### Security

- Added basic checks for accidentally tracked sensitive filename extensions.
- Reinforced the requirement to review repository contents before publication.
- Clarified that filename-based checks do not replace comprehensive secret scanning.
- Maintained the separation between generic reference configurations and customer-specific deployment data.

### Notes

- v0.4.0 is currently a development candidate.
- GitHub Actions execution and results have not yet been verified.
- The workflow does not deploy or restart rsyslog, AMA, or production services.
- Full rsyslog integration testing is not yet implemented.
- Logrotate debug validation does not perform actual file rotation.
- Active archive file reopening requires separate runtime validation.
- Date-stamped retention tests use temporary synthetic files.
- Retention safety during concurrent production writes is not guaranteed.
- Microsoft Sentinel ingestion validation remains outside the current CI scope.
- Production validation is still required before deployment.
- Do not tag or publish v0.4.0 until the workflow has been reviewed and passes.

---

## [0.3.1] - 2026-12-26

### Added

#### Standard Archive Management

- Standardized archive management guidance supporting fixed-name and date-stamped archives.
- Fixed-name hourly logrotate reference template.
- Date-stamped archive retention script with dry-run mode enabled by default.
- Explicit `--apply` option for controlled date-stamped archive deletion.
- Filename validation for date-stamped archive retention.
- Modification-time validation to protect recently modified files.
- Protection against selecting persistent queue directories.
- Improved read-only archive monitoring script.
- Archive strategy selection and operational safeguards documentation.

#### Repository Files

- Added `logrotate/fixed-name-hourly.example`.
- Added `retention/date-stamped/retention.py`.
- Added `scripts/check-archive-rotation-v2.sh`.
- Added `docs/archive-strategies.md`.

### Changed

- Updated README with standardized archive management architecture.
- Expanded archive retention guidance to distinguish rotation from age-based deletion.
- Improved archive monitoring error visibility.
- Clarified persistent queue protection requirements.
- Updated implementation status for standardized archive management.
- Preserved existing v0.3.0 rotation reference templates.

### Security

- Introduced dry-run-first archive retention.
- Required explicit `--apply` for archive deletion.
- Added filename and modification-time checks.
- Reinforced exclusion of `/data/rsyslog-queue` from archive cleanup.

### Notes

- Published as a GitHub pre-release.
- Fixed-name and date-stamped archives use separate management strategies.
- Only one archive management strategy should manage a given file set.
- Date-stamped retention supports `YYYY-MM-DD.log` filenames.
- Date-stamped retention does not automatically compress files.
- Vitasoy remains a sanitized historical deployment reference.
- Production validation remains pending.

### Source Commit

`05efe8d`

---

## [0.3.0] - 2026-12-26

### Added

#### Hourly Log Rotation

- Opt-in hourly logrotate reference configuration for fixed-name device archives.
- Dedicated systemd service for hourly archive rotation.
- Dedicated systemd timer for hourly rotation scheduling.
- Archive compression configuration.
- Delayed archive compression configuration.
- Reference retention using 168 rotations.
- Read-only archive rotation inspection script.
- Hourly log rotation deployment, validation, troubleshooting, and recovery documentation.

#### Repository Files

- Added `logrotate/remote-syslog-hourly.example`.
- Added `systemd/rsyslog-archive-rotate.service.example`.
- Added `systemd/rsyslog-archive-rotate.timer.example`.
- Added `scripts/check-archive-rotation.sh`.
- Added `docs/hourly-log-rotation.md`.

### Changed

- Updated README with hourly log rotation architecture.
- Expanded repository structure documentation to include systemd components.
- Updated implementation status for hourly log rotation.
- Expanded deployment and validation checklists.
- Documented fixed-name versus date-stamped archive considerations.

### Notes

- Published as a GitHub pre-release.
- Hourly rotation templates require production validation.
- The supplied logrotate policy applies to fixed-name archive files.
- Date-stamped rsyslog archives require a separate retention implementation.
- Persistent queue storage under `/data/rsyslog-queue` must remain excluded.
- Archive retention settings require environment-specific capacity planning.
- `rotate 168` is a rotation count, not a guaranteed disk quota or exact retention period.

### Source Commit

`d28a65d`

---

## [0.2.0] - 2026-12-26

### Added

#### Persistent Queue Management

- Sanitized persistent rsyslog-to-AMA forwarding queue template.
- Persistent queue architecture documentation.
- Persistent queue capacity planning guidance.
- Non-destructive queue recovery runbook.
- Read-only queue storage inspection script.
- Persistent queue monitoring recommendations.
- Historical queue storage migration documentation.

#### Repository Files

- Added `configs/rsyslog.d/35-persistent-forwarding-queue.conf.example`.
- Added `docs/persistent-queues.md`.
- Added `docs/queue-recovery.md`.
- Added `scripts/check-queues.sh`.

#### Repository Maintenance

- Added `CHANGELOG.md` for tracking repository changes and releases.
- Added `.gitattributes` to enforce consistent Linux line endings.
- Added `.gitignore` exclusion for local update packages.

### Changed

- Updated README with persistent queue architecture and configuration guidance.
- Documented the historical queue migration from `/var/spool/rsyslog` to `/data/rsyslog-queue`.
- Expanded queue monitoring, troubleshooting, and recovery documentation.
- Updated implementation status to distinguish available templates from pending production validation.

### Notes

- Published as a GitHub pre-release.
- Persistent queue configuration is based on a historical Ubuntu collector deployment.
- Existing production rsyslog forwarding architecture remains unchanged.
- Queue capacity limits require environment-specific sizing.
- Production validation remains pending.
- Hourly log rotation was planned for subsequent development.

### Source Commit

`c82a2ee`

---

## [0.1.0] - 2026-12-26

### Added

#### Initial Repository Baseline

- Initial Ubuntu rsyslog collector repository.
- Sanitized rsyslog configuration templates.
- UDP and TCP Syslog listener examples.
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

`6420085`

---

## Repository Maintenance History

The following commits document additional repository maintenance.

| Commit | Description |
|---|---|
| `17861bd` | Add changelog and enforce Linux line endings |
| `5ec0bd5` | Exclude local update packages from Git |
| `85e1a5e` | Ignore generated release ZIP packages |

These housekeeping changes do not require separate feature releases.

---

## Versioning

This project follows Semantic Versioning.

- **MAJOR:** Breaking configuration changes.
- **MINOR:** New features and functionality.
- **PATCH:** Bug fixes, security hardening, and documentation improvements.

Development changes remain under `[Unreleased]` until a new version is tagged.

---

## Release History

| Version | Description | Status |
|---|---|---|
| Unreleased | Automated validation and testing (proposed v0.4.0) | Development |
| v0.3.1 | Standard archive management and retention hardening | Pre-release |
| v0.3.0 | Hourly log rotation and retention | Pre-release |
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
7. Review GitHub Actions results.
8. Resolve validation failures.
9. Create an annotated Git tag.
10. Publish a GitHub release.
11. Generate a versioned ZIP package.
12. Generate and verify the SHA256 checksum.
13. Attach the package to the GitHub release.
14. Verify the published release assets.

Production deployment validation is performed separately from repository packaging.
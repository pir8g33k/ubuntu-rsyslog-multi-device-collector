# Changelog

All notable changes to the Ubuntu rsyslog Sentinel Collector
repository will be documented in this file.

This project follows Semantic Versioning.

---

## [Unreleased]

- Crash recovery, forced disk spill, archive rotation lifecycle, AMA/Sentinel acceptance, and production validation remain pending.


### [0.8.0] - Unreleased (development checkpoints 01-06)

#### Added
- Update 01: installation bootstrap reference (verify tracked script filename before documenting invocation).
- Update 02: configuration generator (`scripts/generate-collector-config.sh`) and `docs/generator-instructions.md`.
- Update 03: date-stamped retention systemd service/timer examples and `docs/retention-scheduling.md`.
- Update 04: staged deployment/rollback scripts and `docs/deployment-rollback.md`.
- Update 05: read-only deployment readiness/health orchestration (`scripts/setup-collector.sh`) and `docs/automated-deployment.md`.
- Update 06: `docs/deployment-readiness.md` installation sequence, activation gate, and acceptance evidence checklist.

#### Update 07: Deployment safety hardening (development candidate)
- Strengthened `scripts/deploy-collector.sh` with conservative conflict detection, explicit disposable-VM acknowledgment for `--apply`, SHA256-verified backup snapshot, and fail-closed handling of failed activation.
- Strengthened `scripts/rollback-collector.sh` with backup integrity verification, unexpected drop-in checks, pre-rollback snapshot, and narrow removal of the generated drop-in only.
- Updated `docs/deployment-rollback.md` and README with the VM-only procedure and recovery limitations.
- **Validation:** Bash syntax check completed on both scripts; ShellCheck, GitHub Actions and disposable Ubuntu VM activation/rollback testing are pending. No production readiness claim.

#### Validation and limitations
- Update 05 commit `66880a7` was shown on local and remote branch `pir8g33k/JamesEduard`; working tree was clean.
- Update 06 runbook SHA256 source/destination matched (`C5A0C59859188BBEBD3B1E43345C883FB42BE804FADFD969064840DAC5B1B530`); Git tracked the file and working tree was clean. This does not establish its commit date or a new release.
- Combined installation, configuration activation, retention scheduling, backup integrity, and rollback have **not** been validated on a fresh disposable Ubuntu VM.
- Update 07 deployment safety hardening is pending; no claim of production readiness or v0.8.0 release.
- Local archives and persistent queues must remain protected; AMA/DCR/Sentinel acceptance is separate.

## [0.7.0] - 2026-12-27 (GitHub pre-release)

### Added
- Automated receiver-outage recovery test (`tests/integration/test_queue_recovery.py`) using 3 baseline and 7 outage messages.
- Experimental graceful-restart persistence test (`tests/integration/test_queue_persistence.py`).
- Queue-recovery fixture (`configs/integration/queue-recovery/queue-recovery.conf.example`).
- Manually triggered workflow (`.github/workflows/queue-persistence-experimental.yml`) isolated from required `validate.yml` checks.
- Queue-file inspection, receiver-readiness checks, and duplicate-event assertions.

### Fixed
- Corrected the persistence test receiver port mismatch: imported recovery helper listened on `15516` while the persistence fixture forwarded to `15518`.
- The persistence test now binds its receiver explicitly to `127.0.0.1:15518` and keeps it running until rsyslog stops.
- Removed experimental persistence runtime execution from required main CI while retaining syntax validation.

### Validation
- Receiver outage recovery: run `51972828911` passed, with 3 baseline and 7 outage events, all 10 received once.
- Main validation workflow: run `51977250794` passed with experimental persistence execution isolated.
- Experimental persistence: run `51982110656` passed after the receiver-port fix.
- After graceful shutdown, saved queue files were `device-to-ama-test.00000001` (6,080 bytes; all 10 synthetic IDs visible) and `device-to-ama-test.qi` (578 bytes; no synthetic IDs visible in raw bytes).
- Receiver readiness confirmed on `127.0.0.1:15518`; rsyslog restarted; all 10 queued events replayed exactly once.

### Limitations
- This demonstrates synthetic graceful-shutdown/restart recovery on an ephemeral Ubuntu CI runner, not crash durability.
- Forced disk spill, sustained load, production queue sizing, archive rotation lifecycle, AMA forwarding, Sentinel ingestion, and production acceptance remain untested.
- v0.7.0 tag and GitHub pre-release were confirmed using `git tag --list` and `gh release list`.

---

## [0.6.0] - 2026-12-26 (GitHub pre-release)

### Added
- Automated functional localhost TCP Syslog smoke test in `scripts/test-functional-rsyslog.py`.
- CI execution of a separate rsyslog instance on Ubuntu 24.04 with a synthetic UUID-marked event.
- Verification that the unique event appears exactly once in the isolated local archive.
- `docs/functional-ci.md` and Python syntax validation for the functional test.
- AppArmor diagnostic step for the Ubuntu GitHub Actions runner.

### Fixed
- Disabled isolated rsyslog PID-file creation with `-i NONE` after error `-3000` (`Permission denied`).
- Moved functional test configuration and archive paths to AppArmor-permitted locations.
- Staged logrotate examples with root ownership and detected errors in debug output.

### Validation
- GitHub Actions run `51968822564`: success.
- Observed output: `PASS: exactly one synthetic event archived`.
- This confirms one synthetic local TCP-to-archive smoke test, not sustained delivery guarantees.

### Limitations
- Persistent queue recovery, real rotation/reopening, AMA forwarding, Sentinel ingestion, and production acceptance remain untested.
- v0.6.0 was subsequently tagged and published as a GitHub pre-release.

## [0.5.0] - 2026-12-26

### Added

#### Integration Validation and Production Readiness (v0.5.0)

- Read-only Ubuntu rsyslog collector preflight validation script.
- Isolated rsyslog configuration test fixture.
- Dedicated rsyslog syntax validation script.
- Integration validation and production readiness documentation.
- Disposable Ubuntu collector testing guidance.
- Archive rotation and retention lifecycle testing procedures.
- Persistent queue interruption and recovery testing guidance.
- Microsoft Sentinel ingestion acceptance procedures.
- Production readiness assessment checklist.
- Integration test evidence requirements.
- Deployment rollback and recovery validation guidance.

#### Repository Files

- Added `configs/integration/isolated-smoke.conf.example`.
- Added `scripts/preflight-collector.sh`.
- Added `scripts/test-isolated-rsyslog.sh`.
- Added `docs/integration-validation.md`.

#### Isolated Rsyslog Testing

- Introduced a dedicated test ruleset.
- Added a non-production TCP listener reference using port 15514.
- Added temporary test archive output.
- Added isolated configuration syntax validation.
- Documented synthetic Syslog message testing.
- Documented duplicate message detection.
- Documented test cleanup and recovery requirements.

#### Collector Preflight Validation

- Added required command availability checks.
- Added installed rsyslog configuration syntax validation.
- Added archive filesystem inspection.
- Added persistent queue filesystem inspection.
- Added rsyslog service state inspection.
- Added Azure Monitor Agent service state inspection.

#### Production Acceptance

- Added infrastructure readiness checks.
- Added rsyslog configuration acceptance requirements.
- Added archive retention validation requirements.
- Added persistent queue recovery acceptance guidance.
- Added Microsoft Sentinel ingestion acceptance procedures.
- Added security and configuration review requirements.
- Added deployment rollback validation requirements.
- Added evidence-based test acceptance criteria.

### Changed

- Expanded README with v0.5.0 integration validation architecture.
- Expanded repository structure documentation.
- Added collector preflight and isolated rsyslog testing guidance.
- Expanded deployment and validation checklists.
- Updated implementation status for integration validation.
- Clarified the distinction between syntax validation, functional testing, and production acceptance.
- Preserved existing v0.4.0 automated CI validation documentation.

### Security

- Isolated test configuration uses non-production port 15514.
- Test configuration does not include AMA or Microsoft Sentinel credentials.
- Collector preflight script does not restart services.
- Persistent queue interruption testing must use disposable environments.
- Production queue files must never be deleted during testing.
- Archive deletion tests must use synthetic data.
- Customer-specific deployment information must remain outside public repository examples.

### Notes

- v0.5.0 was published as a GitHub pre-release.
- The isolated rsyslog script currently performs syntax validation only.
- Automated local TCP-to-archive smoke testing was added later in v0.6.0; complete end-to-end testing remains pending.
- Full persistent queue recovery simulation is not yet automated.
- Microsoft Sentinel acceptance testing requires a configured environment.
- Production collector validation remains pending.
- Existing v0.4.0 checks were retained and extended by v0.5.0 and v0.6.0.
- Isolated syntax validation passed before v0.5.0 publication.

---

## [0.4.0] - 2026-12-26

### Added

#### Automated Validation and Testing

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

#### Repository Files

- Added `.github/workflows/validate.yml`.
- Added `tests/test_retention.py`.
- Added `docs/ci-validation.md`.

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

- Published as a GitHub pre-release.
- GitHub Actions validation completed successfully before release.
- The workflow does not deploy or restart rsyslog, AMA, or production services.
- Full rsyslog integration testing was not included.
- Logrotate debug validation does not perform actual file rotation.
- Active archive file reopening requires separate runtime validation.
- Date-stamped retention tests use temporary synthetic files.
- Retention safety during concurrent production writes is not guaranteed.
- Microsoft Sentinel ingestion validation remains outside the current CI scope.
- Production validation remains pending.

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
| Unreleased | Further integration and production acceptance | Development |
| v0.7.0 | Receiver-outage recovery and experimental graceful-restart persistence | Pre-release |
| v0.6.0 | Functional localhost TCP-to-archive smoke test | Pre-release |
| v0.5.0 | Integration validation and production readiness reference | Pre-release |
| v0.4.0 | Automated validation and testing | Pre-release |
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
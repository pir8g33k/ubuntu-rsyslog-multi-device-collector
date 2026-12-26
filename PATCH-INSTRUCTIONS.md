# v0.6.0 functional smoke test candidate

Merge `scripts/` and `docs/` into the repository root. Do not modify `.github/workflows/validate.yml` yet: first test on a disposable Ubuntu VM and review AppArmor/file-access behavior. Existing v0.5.0 CI remains unchanged.

README: add a new v0.6.0 functional test section without removing prior sections. CHANGELOG: add under `[Unreleased]`, not a released version.

Suggested commit after validation: `test: add isolated TCP syslog functional smoke harness`.

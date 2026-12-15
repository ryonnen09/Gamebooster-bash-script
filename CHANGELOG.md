# Changelog

Format based on [Keep a Changelog](https://keepachangelog.com/). Versions follow `module.prop`.

## [Unreleased]
### Added
- Git repository structure: module payload under `module/`
- Documentation: README, `docs/FILES.md`, `docs/HOW_IT_WORKS.md`, `docs/LIMITATIONS.md`
- `scripts/build.sh` and `scripts/validate.sh`
- GitHub Actions workflow for validation and tagged releases
- `update.json` for Magisk in-app updates
- MIT license, CONTRIBUTING guide

### Changed
- None to module behavior; shipped scripts are byte-identical to v1.2.

## [v1.2] (versionCode 3)
- Initial imported release: performance governors and max refresh rate while a listed game is in the foreground; restore afterwards; thermal protection untouched.

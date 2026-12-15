# Contributing

1. Fork and branch from `main`.
2. Keep scripts POSIX `sh` (Android's `/system/bin/sh` is mksh/toybox), no bashisms.
3. Run `./scripts/validate.sh` before opening a PR.
4. If you change anything under `module/`, bump `version` **and** `versionCode` in `module/module.prop`, update `update.json`, and add a CHANGELOG entry.
5. Never add thermal-disabling features; that is out of scope for this project.

Adding a game to the default list: append its package name to `module/games.txt` (one per line, LF endings).

# Known limitations

- **Polling delay:** up to ~10 s between opening or leaving a game and the change taking effect.
- **Disable without reboot:** turning the module off in Magisk stops it on next boot; a running loop is not killed, and governors set during a game stay until you leave the game or reboot.
- **Uninstall while in a game:** refresh rate is restored, governors are not until reboot.
- **OEM overrides:** some vendors (Samsung, Xiaomi, OnePlus) have their own game mode or refresh-rate manager that may override `peak/min_refresh_rate`.
- **Kernel/SELinux:** some kernels lock governor nodes or block writes; those nodes are silently skipped.
- **GPU:** only Adreno (`kgsl`) is handled.
- **List format:** exact package names, no comments or blank-space padding; CRLF line endings break matching.
- **Placeholder author:** `module.prop` still says `author=You`.

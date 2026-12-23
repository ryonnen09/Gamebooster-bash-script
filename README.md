# GameBoost Lite

A tiny [Magisk](https://github.com/topjohnwu/Magisk) module that boosts performance **only while a game from your list is on screen**, then puts everything back.

| While a listed game is in the foreground | Otherwise |
|---|---|
| CPU and GPU governors set to `performance` | Original governors restored |
| Display locked to its highest refresh rate | Original refresh-rate settings restored |

Thermal protection is **never touched**: the module does not disable throttling, change thermal zones, or edit kernel thermal config.

## Requirements

- Android device rooted with **Magisk v20.4+**
- A kernel that exposes `performance` in `scaling_available_governors` (most do)
- For refresh rate: a display that reports a mode above 60 Hz

## Install

1. Download `GameBoost-Lite-<version>.zip` from the Releases page (or build it, see below).
2. Magisk app → **Modules** → **Install from storage** → pick the zip.
3. Reboot.

The first install copies the default game list to `/data/adb/gameboost_games.txt`.

## Add your games

Edit `/data/adb/gameboost_games.txt` (as root). One Android **package name** per line, no spaces, no comments:

```
com.mobile.legends
com.tencent.ig
```

Changes are picked up within ~10 seconds, no reboot needed. Find a package name with:

```sh
su -c "pm list packages | grep -i <part-of-name>"
```

Your list survives module updates; it is only deleted on uninstall.

## Check it is working

```sh
su -c "cat /data/adb/gameboost.log"
```

You should see `started`, then `game <package>` when you open a listed game, and `normal` when you leave it.

## Uninstall

Remove the module in Magisk and reboot. `uninstall.sh` restores refresh-rate settings and deletes the module's files from `/data/adb`.

## Repository layout

```
module/            Everything that goes inside the flashable zip
docs/              Explanation of every file and how the module works
scripts/           build.sh (make the zip) and validate.sh (lint/check)
.github/workflows/ CI: validate on push, attach zip to tagged releases
.vibe/plugins/     Vibe Code plugins
update.json        Magisk in-app update metadata
CHANGELOG.md       Version history
```

Start with [`docs/FILES.md`](docs/FILES.md) for a file-by-file explanation, or [`docs/HOW_IT_WORKS.md`](docs/HOW_IT_WORKS.md) for the runtime flow.

## Delegate Squad plugin

This repository also includes the Delegate Squad plugin at `.vibe/plugins/delegate-squad/`. It answers simple questions directly and delegates non-trivial work to specialist subagents:

- `delegate-squad:code-reviewer` — read-only code review.
- `delegate-squad:verifier` — runs relevant tests or checks and returns a verdict.

The delegation skill is `delegate-when-useful`.

- **Vibe Code**: trust this folder and run `/reload-plugins`.
- **Claude Code**: paste `https://github.com/ryonnen09/Gamebooster-bash-script` into **Add Marketplace**, then install `delegate-squad`. You can also run `/plugin marketplace add ryonnen09/Gamebooster-bash-script` followed by `/plugin install delegate-squad@gameboost-lite`.

## Build from source

```sh
./scripts/validate.sh   # syntax-check scripts and module.prop
./scripts/build.sh      # produces dist/GameBoost-Lite-<version>.zip
```

## Safety notes

- Forcing `performance` governors raises power draw and heat. Sustained sessions on a poorly cooled phone will throttle regardless; the module will not stop that.
- Use at your own risk. See [LICENSE](LICENSE).
- Details and known limitations: [`docs/LIMITATIONS.md`](docs/LIMITATIONS.md).

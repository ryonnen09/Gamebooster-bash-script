# File-by-file explanation

Everything under `module/` is packed into the flashable zip. Paths below are relative to `module/`.

## `module.prop`
Magisk module metadata (`key=value`, one per line).

| Key | Value | Meaning |
|---|---|---|
| `id` | `gameboost_lite` | Unique ID; also the folder name under `/data/adb/modules/`. Never change after release. |
| `name` | `GameBoost Lite` | Display name in Magisk. |
| `version` | `v1.2` | Human-readable version. |
| `versionCode` | `3` | Integer that must increase every release, Magisk uses it to detect updates. |
| `author` | `You` | Placeholder, set your own name. |
| `description` | ... | One-line summary shown in Magisk. |

## `customize.sh`
Sourced by Magisk's installer after the zip is unpacked to `$MODPATH`.

1. Sets `LIST=/data/adb/gameboost_games.txt`.
2. Copies the bundled `games.txt` there **only if it does not already exist**, so user edits survive updates.
3. Prints where to edit the list.

## `games.txt`
Default game list: one package name per line.

| Package | Game |
|---|---|
| `com.mobile.legends` | Mobile Legends: Bang Bang |
| `com.tencent.ig` | PUBG Mobile |
| `com.dts.freefireth` | Free Fire |
| `com.dts.freefiremax` | Free Fire MAX |
| `com.activision.callofduty.shooter` | Call of Duty: Mobile |
| `com.riotgames.league.wildrift` | League of Legends: Wild Rift |
| `com.miHoYo.GenshinImpact` | Genshin Impact |
| `com.roblox.client` | Roblox |

Matching is whole-line and exact (`grep -qxF`), so trailing spaces or Windows line endings (CRLF) will stop a line from matching.

## `service.sh`
The runtime. Magisk runs it at boot in late_start service mode. See [HOW_IT_WORKS.md](HOW_IT_WORKS.md) for the full flow. Functions:

| Function | Purpose |
|---|---|
| `rr_on` | Finds the max refresh rate from `dumpsys display`, saves current `peak_refresh_rate` / `min_refresh_rate` to `/data/adb/gameboost_refresh.saved`, then sets both to the max. Skipped if the max is 60 Hz or less. |
| `rr_off` | Restores the saved refresh-rate values (deleting keys that were previously unset) and removes the saved file. |
| `nodes` | Prints the sysfs governor nodes to manage: each `cpufreq/policy*` plus the Adreno GPU (`kgsl-3d0/devfreq`), paired with their `available_governors` file. |
| `boost` | For each node that exists and supports `performance`: remember its current governor, then write `performance`. |
| `restore` | Writes each remembered governor back. |
| main loop | Every 10 s: if the screen is awake and the top app is in the list, boost; otherwise restore. Only acts when the state changes. |

## `uninstall.sh`
Run by Magisk when the module is removed. Restores refresh-rate settings from the saved file if one exists, then deletes the saved file, the game list, and the log. Governors are not restored here; they reset on the next reboot.

## `META-INF/com/google/android/update-binary`
Standard Magisk installer stub. Checks that Magisk v20.4 or newer is installed, sources `util_functions.sh`, and calls `install_module`, which unpacks the zip and runs `customize.sh`.

## `META-INF/com/google/android/updater-script`
Contains only `#MAGISK`. Required marker so recovery and Magisk recognise the zip as a Magisk module.

## Files created on the device at runtime

| Path | Created by | Purpose |
|---|---|---|
| `/data/adb/gameboost_games.txt` | `customize.sh` | Your editable game list |
| `/data/adb/gameboost.log` | `service.sh` | State-change log (overwritten each boot) |
| `/data/adb/gameboost_refresh.saved` | `service.sh` | Original refresh settings while boosted |

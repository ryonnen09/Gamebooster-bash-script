# How it works

```
boot
 └─ service.sh
     ├─ wait for sys.boot_completed=1, then sleep 30 s
     ├─ rr_off            (undo anything left from a crash/reboot mid-game)
     └─ loop every 10 s
         ├─ screen awake?   dumpsys power → mWakefulness=Awake
         ├─ foreground pkg  dumpsys activity activities → topResumedActivity
         ├─ pkg in list?    grep -qxF against /data/adb/gameboost_games.txt
         └─ state changed?
              ├─ normal → game : boost() + rr_on()
              └─ game → normal : restore() + rr_off()
```

## Detecting the foreground game
`dumpsys activity activities` reports the resumed activity as `pkg/Activity`. `sed` extracts the package part. If the screen is off, the state is forced to `normal`, so the phone drops back to defaults when you lock it.

## Governors
`boost` touches:
- `/sys/devices/system/cpu/cpufreq/policy*/scaling_governor`
- `/sys/class/kgsl/kgsl-3d0/devfreq/governor` (Qualcomm Adreno GPUs)

A node is only changed if `performance` appears in its `available_governors`. The prior value is stored in memory (`SAVED`) and written back by `restore`. Devices without these nodes (e.g. Mali GPUs) simply skip them.

## Refresh rate
Uses the `peak_refresh_rate` and `min_refresh_rate` system settings. Original values (or `null` for unset) are saved to disk so they survive a reboot or a crash while in game; `service.sh` calls `rr_off` at startup to heal that case.

## What it deliberately does not do
- No thermal zone, throttling, or `thermal-engine` changes
- No CPU hotplug, boost-input, or I/O scheduler tweaks
- No background services other than the one polling loop

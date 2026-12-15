#!/system/bin/sh
LIST=/data/adb/gameboost_games.txt
LOG=/data/adb/gameboost.log
STATE=normal
SAVED=""

until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 5; done
sleep 30
echo "$(date) started" > "$LOG"

RR=/data/adb/gameboost_refresh.saved

rr_on() {
  max=$(dumpsys display | grep -oE 'fps=[0-9]+' | cut -d= -f2 | sort -n | tail -1)
  [ -n "$max" ] && [ "$max" -gt 60 ] || return 0
  if [ ! -f "$RR" ]; then
    for k in peak_refresh_rate min_refresh_rate; do
      echo "$k $(settings get system $k)"
    done > "$RR"
  fi
  settings put system peak_refresh_rate "$max"
  settings put system min_refresh_rate "$max"
  echo "$(date) requested $max Hz" >> "$LOG"
}

rr_off() {
  [ -f "$RR" ] || return 0
  while read -r k v; do
    if [ "$v" = null ]; then
      settings delete system "$k" >/dev/null
    else
      settings put system "$k" "$v"
    fi
  done < "$RR"
  rm -f "$RR"
}

nodes() {
  for p in /sys/devices/system/cpu/cpufreq/policy*; do
    echo "$p/scaling_governor $p/scaling_available_governors"
  done
  g=/sys/class/kgsl/kgsl-3d0/devfreq
  echo "$g/governor $g/available_governors"
}

boost() {
  SAVED=""
  while read -r node avail; do
    [ -f "$node" ] || continue
    grep -qw performance "$avail" 2>/dev/null || continue
    SAVED="$SAVED $node=$(cat "$node")"
    echo performance > "$node" 2>/dev/null
  done <<LIST_END
$(nodes)
LIST_END
}

restore() {
  for item in $SAVED; do
    echo "${item#*=}" > "${item%%=*}" 2>/dev/null
  done
  SAVED=""
}

rr_off

while true; do
  want=normal
  pkg=""
  if dumpsys power | grep -q 'mWakefulness=Awake'; then
    pkg=$(dumpsys activity activities | grep -m1 -E 'topResumedActivity|mResumedActivity' | sed -n 's/.* \([A-Za-z0-9_.]*\)\/.*/\1/p')
    [ -n "$pkg" ] && grep -qxF "$pkg" "$LIST" && want=game
  fi
  if [ "$want" != "$STATE" ]; then
    if [ "$want" = game ]; then boost; rr_on; else restore; rr_off; fi
    STATE=$want
    echo "$(date) $STATE $pkg" >> "$LOG"
  fi
  sleep 10
done

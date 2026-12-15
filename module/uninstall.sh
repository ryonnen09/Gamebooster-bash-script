RR=/data/adb/gameboost_refresh.saved
if [ -f "$RR" ]; then
  while read -r k v; do
    if [ "$v" = null ]; then settings delete system "$k"; else settings put system "$k" "$v"; fi
  done < "$RR"
fi
rm -f "$RR" /data/adb/gameboost_games.txt /data/adb/gameboost.log

LIST=/data/adb/gameboost_games.txt
[ -f "$LIST" ] || cp "$MODPATH/games.txt" "$LIST"
ui_print "- Edit your game list at $LIST"

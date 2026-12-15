#!/bin/sh
# Sanity checks for the module. Run from anywhere.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
M="$ROOT/module"
fail=0
err() { echo "FAIL: $1"; fail=1; }

for f in customize.sh service.sh uninstall.sh META-INF/com/google/android/update-binary; do
  [ -f "$M/$f" ] || { err "missing $f"; continue; }
  sh -n "$M/$f" 2>/dev/null || err "syntax error in $f"
done
grep -q '^#MAGISK' "$M/META-INF/com/google/android/updater-script" || err "updater-script must contain #MAGISK"

for k in id name version versionCode author description; do
  grep -q "^$k=" "$M/module.prop" || err "module.prop missing $k"
done

if grep -q "$(printf '\r')" "$M/games.txt" "$M/service.sh" "$M/customize.sh" "$M/uninstall.sh" 2>/dev/null; then
  err "CRLF line endings found"
fi
grep -nE '^[[:space:]]|[[:space:]]$|^$' "$M/games.txt" && err "games.txt has blank lines or stray whitespace"

pv=$(sed -n 's/^version=//p' "$M/module.prop"); pc=$(sed -n 's/^versionCode=//p' "$M/module.prop")
uv=$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$ROOT/update.json")
uc=$(sed -n 's/.*"versionCode": *\([0-9]*\).*/\1/p' "$ROOT/update.json")
[ "$pv" = "$uv" ] && [ "$pc" = "$uc" ] || err "update.json ($uv/$uc) does not match module.prop ($pv/$pc)"

if command -v shellcheck >/dev/null 2>&1; then
  shellcheck -s sh "$M/customize.sh" "$M/service.sh" "$M/uninstall.sh" || fail=1
fi

[ "$fail" -eq 0 ] && echo "OK: all checks passed"
exit "$fail"

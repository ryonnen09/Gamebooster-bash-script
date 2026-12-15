#!/bin/sh
# Builds dist/GameBoost-Lite-<version>.zip with module files at the zip root.
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
VER=$(sed -n 's/^version=//p' "$ROOT/module/module.prop")
OUT="$ROOT/dist/GameBoost-Lite-$VER.zip"
mkdir -p "$ROOT/dist"
rm -f "$OUT"
(cd "$ROOT/module" && zip -qr9 "$OUT" . -x '*.DS_Store')
echo "Built $OUT"

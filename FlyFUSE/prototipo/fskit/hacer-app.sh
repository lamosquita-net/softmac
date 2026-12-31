#!/bin/bash
# FlyFUSE.app con los dos módulos, SIN firmar, en una carpeta aparte: no toca build/FlyFUSE.app.   hacer-app.sh versión carpeta
set -eo pipefail; F=$(cd "$(dirname "$0")" && pwd); B=$F/../../build; V=$1; D=$2; A=$D/FlyFUSE.app; [ -n "$D" ] && [ ! -e "$A" ] || { echo "falta la carpeta, o ya hay una FlyFUSE.app en ella"; exit 1; }; mkdir -p "$D"; unset FLYFUSE_FIRMA
FLYFUSE_APP=$A "$F/empaquetar.sh" & a=$!; "$F/empaquetar-ext.sh" & b=$!; wait $a; wait $b; e=$A/Contents/Extensions/FlyFUSEEXT.appex/Contents; mkdir -p "$e/MacOS"; for f in Info.plist MacOS/FlyFUSEEXT; do cp "$B/fskit-obj/ext/FlyFUSEEXT.appex/Contents/$f" "$e/$f"; done      # solo esto: ahí queda la firma de pruebas de otras veces
find "$A" -name embedded.provisionprofile -o -name _CodeSignature | grep . && { echo "PARADO: hay restos de otra firma"; exit 1; } || true
for p in "$A" "$A"/Contents/Extensions/*.appex; do plutil -replace CFBundleShortVersionString -string "$V" "$p/Contents/Info.plist"; plutil -replace CFBundleVersion -string "$V" "$p/Contents/Info.plist"; done

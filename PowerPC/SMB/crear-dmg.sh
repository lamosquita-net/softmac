#!/bin/bash
# Crea build/FlyShare-PPC-<versión>.dmg: la app, el LÉEME y las licencias. Uso: ./crear-dmg.sh <carpeta de libsmb2-7.0.0>
set -e
cd "$(dirname "$0")"
SRC="${1:?uso: $0 <carpeta de libsmb2-7.0.0>}"
./compilar.sh "$SRC"
[ -x "build/FlyShare PPC.app/Contents/MacOS/flyshare-montar" ] || { echo "Falta flyshare-montar: instala MacFUSE 2.0.3 y repite"; exit 1; }
V=$(defaults read "$PWD/app/Info" CFBundleShortVersionString)
D=build/dmg
[ -e "$D" ] && mv "$D" "build/dmg-anterior-$(date +%H%M%S)"
mkdir -p "$D"
cp -R "build/FlyShare PPC.app" "$D"/
ln -s /Applications "$D/Aplicaciones"
cp LEEME.txt "$D/LÉEME.txt"
cp ../LICENSE "$D/Licencia (MIT).txt"
cp "$SRC/LICENCE-LGPL-2.1.txt" "$D/Licencia libsmb2 (LGPL 2.1).txt"
OUT="build/FlyShare-PPC-$V.dmg"
[ -e "$OUT" ] && mv "$OUT" "build/FlyShare-PPC-$V-anterior-$(date +%H%M%S).dmg"
hdiutil create -srcfolder "$D" -volname "FlyShare PPC $V" -format UDZO -imagekey zlib-level=9 "$OUT" >/dev/null
echo "DMG: $(pwd)/$OUT"; ls -l "$OUT"

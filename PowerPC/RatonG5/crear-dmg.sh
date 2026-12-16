#!/bin/bash
# Crea build/RatonG5-<versión>.dmg (para Leopard y Tiger): el panel, el LÉEME y un enlace a la licencia.
set -e
cd "$(dirname "$0")"
./compilar.sh
V=$(sed -n 's/.*RG5_VERSION *"\(.*\)".*/\1/p' comun/ajustes.h)
D=build/dmg; mkdir -p build
[ -e "$D" ] && mv "$D" "build/dmg-anterior-$(date +%H%M%S)"
mkdir -p "$D"
cp -R build/RatonG5.prefPane "$D"/
cp LEEME.txt "$D/LÉEME.txt"
cp ../LICENSE "$D/Licencia (MIT).txt"
OUT="build/RatonG5-$V.dmg"
[ -e "$OUT" ] && mv "$OUT" "build/RatonG5-$V-anterior-$(date +%H%M%S).dmg"
hdiutil create -srcfolder "$D" -volname "Ratón G5 $V" -format UDZO -imagekey zlib-level=9 "$OUT" >/dev/null
echo "DMG: $(pwd)/$OUT"; ls -l "$OUT"

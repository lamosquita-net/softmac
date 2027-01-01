#!/bin/bash
# Prueba de las cadenas con acentos. Uso: compilar.sh carpeta. G5: la cadena; LD: el ld a probar (por defecto, el suyo);
# ANTES: un ld sin el arreglo, para el control, que debe fallar. Deja acentos.tgz para el G5: cada programa dice BIEN o MAL.
set -euo pipefail
AQUI=$(cd "$(dirname "$0")" && pwd); O=$1; mkdir -p "$O/acentos"; O=$(cd "$O" && pwd)
export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}; T=$G5/cadena/bin/powerpc-apple-darwin9; LD=${LD:-$T-ld}
for x in a b; do "$AQUI/../../ppc-clang" -O2 -std=gnu99 -c "$AQUI/$x.m" -o "$O/$x.o"; done
enlaza() { # ld salida objetos y banderas. Directo: gcc lleva dentro la ruta de su ld y no hace caso de -B
  "$1" -arch ppc -macosx_version_min 10.5 -syslibroot "$G5/sdk/MacOSX10.5.sdk" -lcrt1.10.5.o "${@:3}" \
    -lSystem -framework CoreFoundation -o "$O/acentos/$2"
}
enlaza "$LD" normal "$O/a.o" "$O/b.o"
enlaza "$LD" recorta "$O/a.o" "$O/b.o" -dead_strip
"$LD" -r -arch ppc "$O/a.o" "$O/b.o" -o "$O/ab.o"
enlaza "$LD" junto "$O/ab.o" -dead_strip
# 10 distintas en a.m y 4 más en b.m; «común» y «中文» se repiten y deben quedar una sola vez.
for p in normal recorta junto; do echo "$p:"; python3 -I "$AQUI/mira.py" "$O/acentos/$p" 14; done
if [ -n "${ANTES:-}" ]; then
  enlaza "$ANTES" antes "$O/a.o" "$O/b.o" -dead_strip
  if python3 -I "$AQUI/mira.py" "$O/acentos/antes" 14; then echo "el control no falla"; exit 1; fi
fi
( cd "$O" && tar czf acentos.tgz acentos ) && echo "listo: $O/acentos.tgz"

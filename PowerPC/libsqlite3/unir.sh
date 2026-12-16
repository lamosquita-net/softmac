#!/bin/bash
# Une la parte ppc64 de SQLite 3.7.12 (libsqlite3-ppc64.dylib, en esta misma carpeta) a la libsqlite3 de Sorbet
# Leopard, que solo trae la parte de 32 bits. Sin sudo: NO instala nada, solo deja el resultado en ./resultado/.
# Uso: ./unir.sh            (o ORIG=/ruta/libsqlite3.0.dylib ./unir.sh para usar otra copia de la original)
set -e
cd "$(dirname "$0")"
ORIG="${ORIG:-/usr/lib/libsqlite3.0.dylib}"
PARTE=libsqlite3-ppc64.dylib
SHA1=58b8edab2aea17cd6c96108bd76bdfd33f87ee37   # el openssl de Leopard no tiene sha256
[ "$(openssl sha1 < $PARTE | tr -d ' ' | sed 's/^.*=//')" = "$SHA1" ] || { echo "$PARTE no es la publicada (sha1)."; exit 1; }
lipo -info "$ORIG" | grep -q ppc64 && { echo "$ORIG ya tiene ppc64: no hace falta nada."; exit 0; }
lipo -info "$ORIG" | grep -q 'architecture: ppc7400' || { echo "$ORIG no es solo ppc7400: no es la de Sorbet."; exit 1; }
strings -a "$ORIG" | grep -qx '3\.7\.12' || { echo "$ORIG no es SQLite 3.7.12: no es la de Sorbet."; exit 1; }
otool -L "$ORIG" | sed -n 2p | grep -q '/usr/lib/libsqlite3.dylib (compatibility version 10.0.0' \
    || { echo "$ORIG tiene otro nombre o versión de instalación."; exit 1; }
R=resultado
if [ -e "$R" ]; then mv "$R" "resultado-anterior-$(date +%Y%m%d-%H%M%S)"; fi
mkdir -p "$R"
lipo -create "$ORIG" $PARTE -output $R/libsqlite3.0.dylib
lipo -thin ppc7400 $R/libsqlite3.0.dylib -output $R/parte-ppc7400.dylib
cmp $R/parte-ppc7400.dylib "$ORIG" && echo "Parte de 32 bits idéntica a la original."
lipo -info $R/libsqlite3.0.dylib
echo "Listo: $PWD/$R/libsqlite3.0.dylib. Para instalarla, ver las instrucciones de la release."

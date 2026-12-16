#!/bin/bash
# Añade a /usr/lib/libsqlite3.0.dylib de Sorbet Leopard la parte ppc64 que le falta (SQLite 3.7.12, mismas opciones).
# Se ejecuta en el G5, sin sudo. Uso: ./compilar.sh <carpeta con sqlite3.c y sqlite3.h de sqlite-autoconf-3071200>
# Resultado: build/libsqlite3.0.dylib = parte ppc7400 ORIGINAL (byte a byte) + parte ppc64 nueva. No instala nada.
set -e
cd "$(dirname "$0")"
SRC="${1:?Falta la carpeta del código de SQLite 3.7.12}"
ORIG=/usr/lib/libsqlite3.0.dylib
lipo -info "$ORIG" | grep -q ppc64 && { echo "$ORIG ya tiene ppc64: no hace falta."; exit 0; }
grep -q '"3.7.12"' "$SRC/sqlite3.h" || { echo "$SRC no es SQLite 3.7.12"; exit 1; }
SDK="-isysroot /Developer/SDKs/MacOSX10.5.sdk -mmacosx-version-min=10.5"
# Las opciones de la de Sorbet (PRAGMA compile_options)
OPC="-DSQLITE_ENABLE_FTS3 -DSQLITE_ENABLE_FTS3_PARENTHESIS -DSQLITE_ENABLE_LOCKING_STYLE=1 -DSQLITE_ENABLE_RTREE \
     -DSQLITE_OMIT_AUTORESET -DSQLITE_OMIT_BUILTIN_TEST -DSQLITE_OMIT_LOAD_EXTENSION -DSQLITE_TEMP_STORE=1 \
     -DSQLITE_THREADSAFE=2 -DHAVE_USLEEP=1 -DHAVE_LOCALTIME_R=1 -DHAVE_GMTIME_R=1"
B=build
if [ -e "$B" ]; then mv "$B" "build-anterior-$(date +%Y%m%d-%H%M%S)"; fi
mkdir -p "$B"
gcc-4.2 -arch ppc64 -O2 $SDK $OPC -dynamiclib -o $B/libsqlite3-ppc64.dylib "$SRC/sqlite3.c" \
    -install_name /usr/lib/libsqlite3.dylib -compatibility_version 10.0.0 -current_version 10.7.0
lipo -create "$ORIG" $B/libsqlite3-ppc64.dylib -output $B/libsqlite3.0.dylib
lipo -info $B/libsqlite3.0.dylib
lipo -thin ppc7400 $B/libsqlite3.0.dylib -output $B/parte-ppc7400.dylib
cmp $B/parte-ppc7400.dylib "$ORIG" && echo "Parte ppc7400 idéntica a la original."
# Prueba sin instalar: FTS3 y R*Tree en 64 y 32 bits
for a in ppc64 ppc; do
    gcc-4.2 -arch $a $SDK -I "$SRC" -o $B/prueba-$a prueba.c $B/libsqlite3.0.dylib
    DYLD_LIBRARY_PATH=$PWD/$B ./$B/prueba-$a
done
echo "Listo: $PWD/$B/libsqlite3.0.dylib (para instalar, ver README.md)."

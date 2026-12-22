#!/bin/bash
# FlyShare PPC (SMB 2/3 para Leopard PowerPC): compila libsmb2 (estática, criptografía propia, sin Kerberos ni
# OpenSSL), prueba-smb y FlyShare PPC.app.
# Se ejecuta en el Mac PowerPC, sin sudo. Uso: ./compilar.sh <carpeta del código de libsmb2-7.0.0>
# (https://github.com/sahlberg/libsmb2/releases/tag/libsmb2-7.0.0, LGPL 2.1). No instala nada.
set -e
cd "$(dirname "$0")"
SRC="${1:?Falta la carpeta del código de libsmb2 7.0.0}"
grep -q 'VERSION 7.0.0' "$SRC/CMakeLists.txt" || { echo "$SRC no es libsmb2 7.0.0"; exit 1; }
B=build
if [ -e "$B" ]; then mv "$B" "build-anterior-$(date +%Y%m%d-%H%M%S)"; fi
mkdir -p "$B/obj"
OPC="-arch ppc -isysroot /Developer/SDKs/MacOSX10.5.sdk -mmacosx-version-min=10.5 -std=gnu99 -O2 -Wall"
INC="-include time.h -I$SRC/include -I$SRC/include/smb2"
# La lista de fuentes es la de lib/CMakeLists.txt (SMB2_CORE_SOURCES)
FUENTES=$(sed -n '/^set(SMB2_CORE_SOURCES/,/^)/p' "$SRC/lib/CMakeLists.txt" | grep '\.c' | tr -d ' ')
for f in $FUENTES; do
    gcc-4.2 $OPC $INC -DHAVE_CONFIG_H -Ilibsmb2 -I"$SRC/lib" "-D_U_=__attribute__((unused))" \
        -c "$SRC/lib/$f" -o "$B/obj/${f%.c}.o"
done
ar rcs $B/libsmb2.a $B/obj/*.o
ranlib $B/libsmb2.a 2>/dev/null
gcc-4.2 $OPC $INC -o $B/prueba-smb prueba-smb.c $B/libsmb2.a
# La app
A="$B/FlyShare PPC.app/Contents"
mkdir -p "$A/MacOS" "$A/Resources"
gcc-4.2 $OPC $INC -Werror -o "$A/MacOS/FlyShare PPC" app/FlyShareApp.m $B/libsmb2.a -framework Cocoa -framework Security
# El que monta en el Finder: solo si MacFUSE 2.0.3 está instalado (para compilar hace falta su libfuse)
if [ -f /usr/local/lib/libfuse.dylib ]; then
	gcc-4.2 $OPC $INC -Werror -I/usr/local/include/fuse -D__FreeBSD__=10 -D_FILE_OFFSET_BITS=64 \
		-o "$A/MacOS/flyshare-montar" app/flyshare-montar.c $B/libsmb2.a -L/usr/local/lib -lfuse -liconv
else
	echo "Aviso: sin MacFUSE no se compila flyshare-montar (la app funciona sin montar en el Finder)"
fi
cp app/Info.plist "$A/Info.plist"
cp recursos/FlyShare.icns recursos/FlyFUSE-disco.icns "$A/Resources/"
echo "Listo: $PWD/$B/libsmb2.a, $PWD/$B/prueba-smb y $PWD/$B/FlyShare PPC.app"

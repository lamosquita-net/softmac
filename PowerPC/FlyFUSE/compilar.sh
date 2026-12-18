#!/bin/sh
# FlyFUSE: compila la extension del nucleo, sus herramientas y libfuse
# para Mac OS X 10.5 PowerPC. Se ejecuta en el propio Mac (Xcode 3.1.x).
# No instala nada ni borra nada: todo queda en build/ (la anterior pasa a antiguo/).
set -e
cd "$(dirname "$0")"
R=$PWD
B=$R/build
SDK=/Developer/SDKs/MacOSX10.5.sdk
if [ -e "$B" ]; then mkdir -p antiguo && mv "$B" "antiguo/build-$(date +%Y%m%d-%H%M%S)"; fi
mkdir -p "$B"

echo "== Extension del nucleo y herramientas (fuente/kext)"
cp -R fuente/kext "$B/kext-obj"
( cd "$B/kext-obj" && xcodebuild -configuration Release -target All -sdk $SDK \
    ARCHS=ppc ONLY_ACTIVE_ARCH=NO > "$B/kext.log" 2>&1 ) || { tail -30 "$B/kext.log"; exit 1; }
# Paquete /Library/Filesystems/fusefs.fs con la misma estructura que MacFUSE 2.0.3
O=$B/kext-obj/build/Release
cp -R "$O/fusefs.fs" "$B/"
mkdir -p "$B/fusefs.fs/Support"
cp -R "$O/fusefs.kext" "$B/fusefs.fs/Support/"
cp "$O/load_fusefs" "$O/mount_fusefs" "$B/fusefs.fs/Support/"

echo "== libfuse 2.7.3 con el parche Mac (fuente/libfuse)"
cp -R fuente/libfuse "$B/libfuse-obj"
cp fuente/kext/fuse_kernel.h "$B/libfuse-obj/include/fuse_kernel.h"
(
  cd "$B/libfuse-obj"
  glibtoolize -c -f && aclocal -I . && autoheader && autoconf && automake -a -c
  CFLAGS="-D__FreeBSD__=10 -D_POSIX_C_SOURCE=200112L -I$R/fuente/kext/common -O2 -arch ppc -isysroot $SDK -mmacosx-version-min=10.5" \
  LDFLAGS="-arch ppc -framework CoreFoundation" \
    ./configure --prefix=/usr/local --disable-dependency-tracking --disable-static
  make
) > "$B/libfuse.log" 2>&1 || { tail -30 "$B/libfuse.log"; exit 1; }
cp "$B/libfuse-obj/lib/.libs/libfuse.2.dylib" "$B/"

echo "== Resultado"
S=$B/fusefs.fs/Support
file "$S/fusefs.kext/Contents/MacOS/fusefs" "$S/load_fusefs" "$S/mount_fusefs" "$B/libfuse.2.dylib"

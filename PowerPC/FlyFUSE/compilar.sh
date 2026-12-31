#!/bin/sh
# FlyFUSE: compila la extension del nucleo, sus herramientas, libfuse
# y los sistemas de archivos incluidos (exFAT, NTFS y ext4)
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

echo "== exFAT: fuse-exfat 1.4.0 (fuente/exfat)"
mkdir -p "$B/exfat-obj" "$B/exfat"
C="gcc-4.2 -arch ppc -isysroot $SDK -mmacosx-version-min=10.5 -std=gnu99 -O2 -Wall"
I="-I$R/comun -I$R/exfat -I$R/fuente/exfat/libexfat -I$R/fuente/libfuse/include -D__FreeBSD__=10 -D_FILE_OFFSET_BITS=64"
for f in fuente/exfat/libexfat/*.c comun/flyio.c comun/diario.c fuente/exfat/fuse/main.c; do
  $C $I -c "$f" -o "$B/exfat-obj/$(basename "$f" .c).o" 2>>"$B/exfat.log" || { tail -30 "$B/exfat.log"; exit 1; }
done
$C -o "$B/exfat/mount_exfat" "$B"/exfat-obj/*.o "$B/libfuse.2.dylib" -liconv 2>>"$B/exfat.log" \
  || { tail -30 "$B/exfat.log"; exit 1; }
# exfatfsck: revisa un disco que se quitó sin expulsar antes de dejar escribir en él
$C $I -o "$B/exfat/exfatfsck" fuente/exfat/fsck/main.c $(ls "$B"/exfat-obj/*.o | grep -v '/main\.o$') -liconv \
  2>>"$B/exfat.log" || { tail -30 "$B/exfat.log"; exit 1; }
# mkexfatfs: formatea en exFAT (sistema/newfs_flyfuse)
$C $I -o "$B/exfat/mkexfatfs" fuente/exfat/mkfs/*.c $(ls "$B"/exfat-obj/*.o | grep -v '/main\.o$') -liconv \
  2>>"$B/exfat.log" || { tail -30 "$B/exfat.log"; exit 1; }
# La sonda del montaje automático (sistema/exfat.util.c): solo lee el disco, con libexfat
$C $I -o "$B/exfat/exfat.util" sistema/exfat.util.c $(ls "$B"/exfat-obj/*.o | grep -v '/main\.o$') -liconv \
  2>>"$B/exfat.log" || { tail -30 "$B/exfat.log"; exit 1; }

echo "== ext2, ext3 y ext4: libext2fs, de e2fsprogs 1.47.4 (fuente/e2fsprogs)"
# ext4/generado tiene lo que e2fsprogs genera con configure y make, hecho una vez en un G5
mkdir -p "$B/ext4-obj" "$B/ext4"
E=$R/fuente/e2fsprogs
I4="-DHAVE_CONFIG_H -DDEBUGFS -D_FILE_OFFSET_BITS=64 -D__FreeBSD__=10 -I$R/ext4/generado -I$R/ext4/generado/ext2fs -I$R/ext4 -I$R/comun -I$R/fuente/libfuse/include -I$E/lib -I$E/lib/ext2fs -I$E/lib/et -I$E/e2fsck -I$E/debugfs"
for f in $E/lib/ext2fs/*.c $E/lib/et/*.c $E/debugfs/*.c $E/e2fsck/*.c ext4/generado/ext2fs/ext2_err.c comun/flyio.c ext4/disco.c ext4/ext4-fuse.c; do
  $C $I4 -c "$f" -o "$B/ext4-obj/$(basename "$f" .c).o" 2>>"$B/ext4.log" || { tail -30 "$B/ext4.log"; exit 1; }
done
$C -Wl,-dead_strip -o "$B/ext4/ext4-fuse" "$B"/ext4-obj/*.o "$B/libfuse.2.dylib" -liconv 2>>"$B/ext4.log" \
  || { tail -30 "$B/ext4.log"; exit 1; }
# La sonda del montaje automático: solo lee el superbloque
$C -o "$B/ext4/ext4.util" ext4/ext4.util.c

echo "== Avisos (sistema/aviso.c y sistema/cortados.c)"
$C -o "$B/aviso" sistema/aviso.c -framework CoreFoundation
$C -o "$B/cortados" sistema/cortados.c -framework CoreFoundation

echo "== FlyFUSE-ppc.app (app)"
A=$B/FlyFUSE-ppc.app/Contents
mkdir -p "$A/MacOS" "$A/Resources"
$C -o "$A/MacOS/FlyFUSE" app/FlyFUSEApp.m -framework Cocoa -framework DiskArbitration
sed "s/VERSION/$(cat version.txt)/g" app/Info.plist > "$A/Info.plist"
printf 'APPL????' > "$A/PkgInfo"
cp panel/aplicar.sh "$A/Resources/"; chmod 755 "$A/Resources/aplicar.sh"
cp recursos/FlyFUSE-disco.icns "$A/Resources/FlyFUSE.icns"
echo "== FlyFUSE-ppc.prefPane (panel)"
A=$B/FlyFUSE-ppc.prefPane/Contents
mkdir -p "$A/MacOS" "$A/Resources"
$C -bundle -o "$A/MacOS/FlyFUSE" panel/FlyFUSEPane.m -framework Cocoa -framework PreferencePanes -framework Security
sed "s/VERSION/$(cat version.txt)/g" panel/Info.plist > "$A/Info.plist"
cp panel/ajustes.sh panel/aplicar.sh "$A/Resources/"; chmod 755 "$A/Resources/"*.sh
cp recursos/FlyFUSE-disco.icns "$A/Resources/FlyFUSE.icns"

echo "== NTFS: ntfs-3g 2026.12.17 (fuente/ntfs-3g)"
# Leopard no trae pkg-config: ntfs/pkg-config solo responde por nuestra libfuse (API de FUSE 2.6).
mkdir -p "$B/ntfs-obj" "$B/ntfs"
(
  cd "$B/ntfs-obj"
  export FLYFUSE_FUSE_CFLAGS="-D__FreeBSD__=10 -D_FILE_OFFSET_BITS=64 -I$R/fuente/libfuse/include"
  export FLYFUSE_FUSE_LIBS="$B/libfuse.2.dylib"
  "$R/fuente/ntfs-3g/configure" PKG_CONFIG="$R/ntfs/pkg-config" CC="gcc-4.2 -arch ppc" \
    CFLAGS="-O2 -std=gnu99 -I$R/comun -isysroot $SDK -mmacosx-version-min=10.5" LDFLAGS="-isysroot $SDK -mmacosx-version-min=10.5" \
    --prefix=/usr/local --disable-library --disable-mtab --disable-ldconfig --disable-plugins \
    --disable-dependency-tracking
  make -j$(sysctl -n hw.ncpu)
) > "$B/ntfs.log" 2>&1 || { tail -30 "$B/ntfs.log"; exit 1; }
grep -q 'FUSE_USE_VERSION=26' "$B/ntfs.log" || { echo "ntfs-3g no se ha compilado con la API de FUSE 2.6"; exit 1; }
cp "$B/ntfs-obj/src/ntfs-3g" "$B/ntfs-obj/src/ntfs-3g.probe" "$B/ntfs/"
for p in mkntfs ntfsfix ntfslabel ntfsinfo ntfsls ntfscat; do cp "$B/ntfs-obj/ntfsprogs/$p" "$B/ntfs/"; done

echo "== Resultado"
S=$B/fusefs.fs/Support
file "$S/fusefs.kext/Contents/MacOS/fusefs" "$S/load_fusefs" "$S/mount_fusefs" "$B/libfuse.2.dylib" "$B/exfat/mount_exfat" "$B/exfat/exfat.util" "$B/ntfs/ntfs-3g" "$B/ext4/ext4-fuse"
otool -L "$B/ext4/ext4-fuse" "$B/exfat/mount_exfat" "$B/exfat/exfat.util" "$B/ntfs/ntfs-3g"

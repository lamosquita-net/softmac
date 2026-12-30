#!/bin/bash
# Compila todo dentro de build/. No instala, no firma y no usa sudo.
set -e
P=$(cd "$(dirname "$0")/.." && pwd); B=$P/build; SRC=$P/../PowerPC/FlyFUSE/fuente/ntfs-3g; [ -d "$SRC" ] || SRC=$P/ref-ppc/PowerPC/FlyFUSE/fuente/ntfs-3g
motor() { # arquitectura, host, macOS mínimo
  [ -f "$B/ntfs-$1/hecho" ] && { cmp -s "$P/prototipo/ntfs-3g-arreglos/lcnalloc.c" "$B/ntfs-$1/libntfs-3g/lcnalloc.c" && return 0; cp "$P/prototipo/ntfs-3g-arreglos/lcnalloc.c" "$B/ntfs-$1/libntfs-3g/"; make -C "$B/ntfs-$1" -j8 >> "$B/ntfs-$1/make.log" 2>&1; return; }
  mkdir -p "$B/ntfs-$1"; cp -R "$SRC/" "$B/ntfs-$1"; cd "$B/ntfs-$1"; cp "$P/prototipo/ntfs-3g-arreglos/lcnalloc.c" libntfs-3g/; cp "$P/prototipo/ntfs-3g-arreglos/lcnalloc.h" include/ntfs-3g/; cp "$P/prototipo/ntfs-3g-arreglos/unix_io.c" libntfs-3g/; find . -name '*.in' -o -name configure -o -name aclocal.m4 | xargs touch
  ac_cv_header_libintl_h=no ./configure --host=$2 --build=x86_64-apple-darwin --disable-shared --enable-static --disable-ntfs-3g \
    --disable-plugins CC="clang -arch $1 -mmacosx-version-min=$3" CFLAGS="-O2" > conf.log 2>&1 && nice -n 10 make -j8 > make.log 2>&1 && touch hecho
}
motor x86_64 x86_64-apple-darwin 10.14 & motor arm64 aarch64-apple-darwin 15.4 & wait
[ -f "$B/ntfs-x86_64/hecho" ] && [ -f "$B/ntfs-arm64/hecho" ]
for x in "x86_64 10.14" "arm64 15.4"; do set -- $x; N=$B/ntfs-$1
  C="clang -arch $1 -mmacosx-version-min=$2 -O2 -Wall -Wno-unused-function -Wno-deprecated-declarations -Wno-address-of-packed-member -DHAVE_CONFIG_H -I$N -I$N/include/ntfs-3g -I$P/prototipo/nucleo"
  for s in pruebas/medir pruebas/memoria pruebas/disco nfs/flynfs; do [ -f "$P/prototipo/$s.c" ] || continue; o=$(basename $s)
    X=; [ $o = flynfs ] && X="-DAHEAD=12 -DGROUP=4 -I$P/prototipo/comun $P/prototipo/comun/flyio.c"; $C "$P/prototipo/$s.c" $X "$P/prototipo/nucleo/motor_ntfs.c" "$N/libntfs-3g/.libs/libntfs-3g.a" -framework CoreFoundation -framework DiskArbitration -o "$B/$o-$1"; done
  # El mismo frente NFS con el motor ext2/3/4 (no lleva nada de ntfs-3g)
  clang -arch $1 -mmacosx-version-min=$2 -std=gnu11 -O2 -Wall -Wno-misleading-indentation -DAHEAD=12 -DGROUP=4 -I$P/prototipo/nucleo -I$P/prototipo/comun "$P/prototipo/nfs/flynfs.c" "$P/prototipo/comun/flyio.c" "$P/prototipo/nucleo/motor_ext.c" "$P/prototipo/nucleo/ext4_hash.c" -framework CoreFoundation -framework DiskArbitration -o "$B/flynfs-ext-$1"
done
for o in flynfs-ext medir memoria disco flynfs; do [ -f "$B/$o-arm64" ] && lipo -create "$B/$o-x86_64" "$B/$o-arm64" -output "$B/$o" && lipo -info "$B/$o"; done;
clang -O2 "$P/prototipo/pruebas/azar.c" -o "$B/azar"
# Módulo FSKit: solo se compila (objeto universal); cargarlo exige firma y perfil.
for a in x86_64 arm64; do clang -arch $a -mmacosx-version-min=15.4 -isysroot "$(xcrun --show-sdk-path)" -fobjc-arc -O2 -Wall -bundle -undefined error \
  -I"$P/prototipo/nucleo" -I"$B/ntfs-$a" -I"$B/ntfs-$a/include/ntfs-3g" -DHAVE_CONFIG_H "$P/prototipo/fskit/FlyFUSENTFS.m" "$P/prototipo/nucleo/motor_ntfs.c" -Wno-unused-function -Wno-address-of-packed-member \
  "$B/ntfs-$a/libntfs-3g/.libs/libntfs-3g.a" -framework FSKit -framework Foundation -framework CoreFoundation -framework DiskArbitration -o "$B/FlyFUSENTFS-$a" || exit 1; done
lipo -create "$B"/FlyFUSENTFS-{x86_64,arm64} -output "$B/FlyFUSENTFS" && lipo -info "$B/FlyFUSENTFS"

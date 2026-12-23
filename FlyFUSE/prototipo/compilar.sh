#!/bin/bash
# Compila todo dentro de build/. No instala, no firma y no usa sudo.
set -e
P=$(cd "$(dirname "$0")/.." && pwd); B=$P/build; SRC=$P/../PowerPC/FlyFUSE/fuente/ntfs-3g   # el mismo motor que usa la version PowerPC
motor() { # arquitectura, host, macOS mínimo
  [ -f "$B/ntfs-$1/hecho" ] && return 0
  mkdir -p "$B/ntfs-$1"; cp -R "$SRC/" "$B/ntfs-$1"; cd "$B/ntfs-$1"; find . -name '*.in' -o -name configure -o -name aclocal.m4 | xargs touch
  ac_cv_header_libintl_h=no ./configure --host=$2 --build=x86_64-apple-darwin --disable-shared --enable-static --disable-ntfs-3g \
    --disable-plugins CC="clang -arch $1 -mmacosx-version-min=$3" CFLAGS="-O2" > conf.log 2>&1 && nice -n 10 make -j8 > make.log 2>&1 && touch hecho
}
motor x86_64 x86_64-apple-darwin 10.14 & motor arm64 aarch64-apple-darwin 15.4 & wait
[ -f "$B/ntfs-x86_64/hecho" ] && [ -f "$B/ntfs-arm64/hecho" ]
for x in "x86_64 10.14" "arm64 15.4"; do set -- $x; N=$B/ntfs-$1
  C="clang -arch $1 -mmacosx-version-min=$2 -O2 -Wall -Wno-unused-function -Wno-deprecated-declarations -Wno-address-of-packed-member -DHAVE_CONFIG_H -I$N -I$N/include/ntfs-3g -I$P/prototipo/nucleo"
  for s in pruebas/medir pruebas/disco nfs/flynfs; do [ -f "$P/prototipo/$s.c" ] || continue; o=$(basename $s)
    $C "$P/prototipo/$s.c" "$P/prototipo/nucleo/motor_ntfs.c" "$N/libntfs-3g/.libs/libntfs-3g.a" -framework CoreFoundation -o "$B/$o-$1"; done
done
for o in medir disco flynfs; do [ -f "$B/$o-arm64" ] && lipo -create "$B/$o-x86_64" "$B/$o-arm64" -output "$B/$o" && lipo -info "$B/$o"; done;
clang -O2 "$P/prototipo/pruebas/azar.c" -o "$B/azar"
# Módulo FSKit: solo se compila (objeto universal); cargarlo exige firma y un perfil con el permiso FSKit.
for a in x86_64 arm64; do clang -arch $a -mmacosx-version-min=15.4 -isysroot "$(xcrun --show-sdk-path)" -fobjc-arc -O2 -Wall -bundle -undefined error \
  -I"$P/prototipo/nucleo" -I"$B/ntfs-$a" -I"$B/ntfs-$a/include/ntfs-3g" -DHAVE_CONFIG_H "$P/prototipo/fskit/FlyFUSENTFS.m" "$P/prototipo/nucleo/motor_ntfs.c" -Wno-unused-function -Wno-address-of-packed-member \
  "$B/ntfs-$a/libntfs-3g/.libs/libntfs-3g.a" -framework FSKit -framework Foundation -framework CoreFoundation -o "$B/FlyFUSENTFS-$a" || exit 1; done
lipo -create "$B"/FlyFUSENTFS-{x86_64,arm64} -output "$B/FlyFUSENTFS" && lipo -info "$B/FlyFUSENTFS"

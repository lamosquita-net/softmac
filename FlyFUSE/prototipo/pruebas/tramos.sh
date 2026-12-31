#!/bin/bash
# Compila y pasa tramos.c con NTFS (tres tamaños de bloque) y ext4/3/2, a la vez. Copias de trabajo en $1; las imágenes no se tocan.
P=$(cd "$(dirname "$0")/.." && pwd); B=$P/../build; T=$1; N=$B/ntfs-x86_64; [ -d "$T" ] || exit 2
clang -std=gnu11 -O1 -g -w $SAN -DHAVE_CONFIG_H -I$N -I$N/include/ntfs-3g -I$P/nucleo $P/pruebas/tramos.c $P/nucleo/motor_ntfs.c $N/libntfs-3g/.libs/libntfs-3g.a -framework CoreFoundation -o $T/tramos &
clang -std=gnu11 -O1 -g -w $SAN -I$P/nucleo $P/pruebas/tramos.c $P/nucleo/motor_ext.c $P/nucleo/ext4_hash.c -framework CoreFoundation -o $T/tramos-ext & wait
for c in 4096 65536 512; do ( cp -c "$B/func.img" "$T/t$c.img" && "$N/ntfsprogs/mkntfs" -F -Q -c $c -L T "$T/t$c.img" >/dev/null 2>&1; r=$("$T/tramos" "$T/t$c.img" 2>&1); echo "== NTFS, bloques de $c
$r" ) & done
for t in 4 3 2; do ( r=$("$T/tramos-ext" "$B/func-ext$t.img" 2>&1); echo "== ext$t
$r" ) & done; wait

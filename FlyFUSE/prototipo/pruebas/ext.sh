#!/bin/bash
# Pruebas en memoria del motor ext2/3/4. Uso: ext.sh <carpeta de trabajo> compila|imagenes|azar [semilla-ini semilla-fin n]
# El juez es e2fsck -fn, que solo lee. Todo son imágenes propias dentro de la carpeta de trabajo.
T=$1; P=$(cd "$(dirname "$0")/.." && pwd); F="ext2-1k ext2-4k ext3-1k ext3-4k ext4 ext4-1k ext4-2k ext4-sin64 ext4-gdt ext4-semilla ext4-meta ext4-128"
mk(){ n=$1; m=$2; shift 2; [ -f "$T/$n.img" ] || { mkfile -n ${m}m "$T/$n.img" && mke2fs -q -F "$@" "$T/$n.img" || echo "no se hace $n"; }; }
PATH=/usr/local/sbin:$PATH   # mke2fs y e2fsck de la misma versión
case $2 in
compila) for t in ${3:-memoria apagon vecinos}; do clang -std=gnu11 -O2 -g -w ${SAN} -I"$P/nucleo" "$P/pruebas/$t.c" "$P/nucleo/motor_ext.c" "$P/nucleo/ext4_hash.c" -framework CoreFoundation -o "$T/$t${SUF}" || exit 1; done;;
imagenes) mk ext2-1k 48 -t ext2 -b 1024; mk ext2-4k 64 -t ext2 -b 4096; mk ext3-1k 64 -t ext3 -b 1024; mk ext3-4k 96 -t ext3 -b 4096; mk ext4 96 -t ext4 -b 4096 -O metadata_csum,64bit; mk ext4-1k 64 -t ext4 -b 1024 -O metadata_csum,64bit; mk ext4-2k 64 -t ext4 -b 2048 -O metadata_csum,64bit
  mk ext4-sin64 64 -t ext4 -b 4096 -O metadata_csum,^64bit; mk ext4-gdt 64 -t ext4 -b 1024 -O ^metadata_csum,uninit_bg,^64bit; mk ext4-semilla 64 -t ext4 -b 1024 -O metadata_csum,metadata_csum_seed,64bit; mk ext4-meta 64 -t ext4 -b 1024 -O metadata_csum,64bit,meta_bg,^resize_inode; mk ext4-128 64 -t ext4 -b 1024 -I 128 -O ^metadata_csum,^64bit; ls -lhs "$T"/*.img;;
azar) for f in ${FORMATOS:-$F}; do ( r=0; for s in $(seq $3 $4); do o="$T/sale-$f-$$"; q=$("$T/memoria" azar "$T/$f.img" $s $5 "$o" 2>&1) || { echo "MAL $f semilla $s: $q ($?)"; r=1; break; }; q=$(e2fsck -fn "$o" 2>&1) || { echo "MAL e2fsck $f semilla $s"; echo "$q" | head -12; r=1; break; }; done; [ $r = 0 ] && { echo "bien $f"; : > "$o"; } ) & done; wait;;
esac

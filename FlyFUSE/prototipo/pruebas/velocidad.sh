#!/bin/bash
echo "Guion cerrado: crea y borra imágenes de varios GB. Usar fskit/velocidad01.sh."; exit 2
# Prueba repetible de velocidad. Solo imágenes propias. Uso: velocidad.sh [MB] ; cada lectura usa un clon nuevo (sin caché).
cd "$(dirname "$0")"; . ./montar.sh; MB=${1:-1024}; FASE=${2:-todo}; N=$B/ntfs-x86_64/ntfsprogs; cd "$B"; R="$B/resultados.tsv"; : > "$R"
trap 'cd /; umount -f "$MP" 2>/dev/null; kill $SRV 2>/dev/null; [ -n "$D" ] && hdiutil detach -quiet $D' EXIT
ahora(){ perl -MTime::HiRes=time -e 'printf "%.4f",time'; }
mide(){ local n="$1" c="$2" u="$3" a b; a=$(ahora); eval "$c" >/dev/null 2>"$B/err" || { echo "FALLO $n"; head -2 "$B/err"; }; b=$(ahora); perl -e 'printf "%-46s %9.1f %s\n",$ARGV[0],$ARGV[3]/($ARGV[2]-$ARGV[1]),$ARGV[4]' "$n" $a $b $u "$4" | tee -a "$R"; }
M=$(perl -e "print $MB*1.048576")
if [ $FASE != leer ]; then
mkfile -n 6g vel.img; "$N/mkntfs" -F -Q -L VEL vel.img >/dev/null 2>&1
[ -f datos.bin ] && [ $(stat -f %z datos.bin) -eq $((MB<<20)) ] || head -c $((MB<<20)) /dev/urandom > datos.bin
mide "APFS: copiar $MB MB y vaciar a disco" 'dd if=datos.bin of=copia.bin bs=1m; perl -MPOSIX -e "open F,\"+<\",\"copia.bin\"; F->sync" -MIO::Handle' $M MB/s
for modo in seguro agrupado; do [ $modo = agrupado ] && export FV_RAPIDO=1; "$N/mkntfs" -F -Q -L VEL vel.img >/dev/null 2>&1; montar vel.img -w || exit 1
mide "$modo NFS local 1 MB: escribir y vaciar" 'dd if=datos.bin of="$MP/g" bs=1m; perl -MIO::Handle -e "open F,\"+<\",\"$MP/g\"; F->sync"' $M MB/s
mkdir "$MP/p"; mide "$modo NFS local: crear 1000 ficheros de 4 KB" 'perl -e "for(1..1000){open F,\">\",\"$MP/p/\$_\" or die; print F \"x\"x4096; close F or die}"' 1000 fich/s
desmontar; unset FV_RAPIDO; done
fi
[ $FASE = escribir ] && exit 0
comprobar(){ if [ "$(ls "$DIR/p" | wc -l)" -eq 1000 ] && [ "$(cat "$DIR"/p/* </dev/null | tr -d x | wc -c)" -eq 0 ] && [ "$(cat "$DIR"/p/* </dev/null | wc -c)" -eq 4096000 ] && cmp datos.bin "$DIR/g"; then echo "  contenido ok"; else echo "  CONTENIDO MAL"; fi; }
leer(){ DIR=$2; mide "$1: 4000 lecturas sueltas de 4 KB" '"$B/azar" "$DIR/g"' 4000 op/s; mide "$1: leer $MB MB, bloque 1 MB" 'dd if="$DIR/g" of=/dev/null bs=1m' $M MB/s; mide "$1: leer 1000 ficheros de 4 KB" 'cat "$DIR"/p/*' 1000 fich/s; mide "$1: ls -l de 1000 (2.ª vez)" 'ls -l "$DIR/p"' 1000 fich/s; comprobar; }
for io in 65536 1048576; do rm -f clon.img; cp -c vel.img clon.img; IO=$io montar clon.img; leer "NFS local $((io/1024)) KB" "$MP"; desmontar; done
rm -f clon.img; cp -c vel.img clon.img
D=$(hdiutil attach -readonly -nomount -noverify -imagekey diskimage-class=CRawDiskImage clon.img | awk 'NR==1{print $1}'); echo "disco virtual $D"; r=${D/disk/rdisk}
mide "disco virtual en crudo (techo): leer" 'dd if=$r of=/dev/null bs=1m count=$MB' $M MB/s
mkdir -p "$B/apple"; if diskutil mount readOnly nobrowse -mountPoint "$B/apple" $D >/dev/null 2>&1 || mount -t ntfs -o rdonly,nobrowse $D "$B/apple"; then mount | grep "$B/apple"; leer "ntfs.fs de Apple" "$B/apple"; diskutil unmount "$B/apple" >/dev/null; fi
hdiutil detach -quiet $D; D=

#!/bin/bash
# Lo que escribe FlyFUSE lo lee Paragon, y al revés; con e2fsck en medio. Solo su imagen: build/cruz.img
cd "$(dirname "$0")"; . ./montar.sh; export FLY=flynfs-ext FV_RAPIDO=1; IMG=$B/cruz.img; J=/usr/local/sbin; D=; libre "$IMG"; [ -f "$IMG" ] || mkfile -n 300m "$IMG"; $J/mke2fs -q -F -t ${1:-ext4} -b ${2:-1024} -L CRUZ "$IMG"; W=$B/cruz; mkdir -p $W
trap 'umount -f "$MP" 2>/dev/null; [ -n "$SRV" ] && kill $SRV 2>/dev/null; [ -n "$D" ] && hdiutil detach -quiet $D' EXIT
pp(){ D=$(hdiutil attach -nomount -noverify -imagekey diskimage-class=CRawDiskImage "$IMG" | awk 'NR==1{print $1}'); diskutil mount nobrowse $D >/dev/null || exit 1; DIR=$(mount | awk -v d=$D '$1==d{print $3}'); mount | grep -q "^$D .*ufsd" || { echo "no es Paragon"; exit 1; }; }
ps_(){ diskutil unmount $D >/dev/null; hdiutil detach -quiet $D; D=; }
llena(){ mkdir "$1/$2" "$1/$2/Año ñandú"; perl -e 'for(1..3000){ open F,">","$ARGV[0]/nombre algo largo para el indice $_" or die; print F "$ARGV[1] $_\n"; close F or die }' "$1/$2" $2; head -c 30000000 $B/datos.bin > "$1/$2/grande"; cp -R /usr/share/zoneinfo/America "$1/$2/Año ñandú/"; ln -s "../grande" "$1/$2/Año ñandú/enlace"; ln "$1/$2/grande" "$1/$2/duro"; for i in $(seq 1 7 3000); do rm "$1/$2/nombre algo largo para el indice $i"; done; }
suma(){ ( cd "$1/$2" && find . ! -name '._*' -type f -exec md5 -r {} + | sort -k2; find . -type l | sort | while read -r l; do echo "$l -> $(readlink "$l")"; done; perl -e 'for(1..3000){ $n+= -e "nombre algo largo para el indice $_" } print "por nombre $n\n"' ); }
f(){ $J/e2fsck -fn "$IMG" > $W/fsck 2>&1 && echo "  e2fsck bien ($1)" || { echo "  e2fsck PROTESTA ($1)"; head -8 $W/fsck; }; }
montar "$IMG" -w; llena "$MP" fly; suma "$MP" fly > $W/f1; desmontar >/dev/null 2>&1; SRV=; f "tras FlyFUSE"
pp; suma "$DIR" fly > $W/f2; llena "$DIR" par; suma "$DIR" par > $W/p1; ps_; f "tras Paragon"
montar "$IMG" -w; suma "$MP" fly > $W/f3; suma "$MP" par > $W/p2; rm -r "$MP/par"; desmontar >/dev/null 2>&1; SRV=; f "borrado lo de Paragon por FlyFUSE"
for x in "f1 f2" "f1 f3" "p1 p2"; do set -- $x; cmp $W/$1 $W/$2 && echo "  iguales: $x ($(wc -l < $W/$1) líneas; $(tail -1 $W/$1))"; done

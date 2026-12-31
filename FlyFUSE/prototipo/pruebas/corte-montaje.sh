# Como el gestor de discos: pregunta -q; si dice que no está limpio, -y; y monta. Tirón en plena copia.
N=$1; I=$2; X=ext; O=-${N#ext}; [ $N = ntfs ] && { X=ntfs; O=; }; R=$PWD/fs41/flyfuse_$X.fs/Contents/Resources; P=$PWD/pda-$N; mkdir -p "$P"; b=0; m=0
D=$(hdiutil attach -nomount $I | awk '{print $1;exit}'); $R/newfs_flyfuse_$X $O -v p $D >/dev/null 2>&1; $R/fsck_flyfuse_$X -q $D >/dev/null 2>&1 || echo "MAL recién formateado no limpio"
for k in 1 2 3 4 5 6; do $R/mount_flyfuse_$X $D "$P" || { echo "MAL no monta"; break; }; mkdir -p "$P/s$k"; dd if=/dev/urandom of="$P/s$k/antes" bs=1m count=8 2>/dev/null; h=$(md5 -q "$P/s$k/antes"); sleep 3
 (for j in $(seq 1 400); do dd if=/dev/zero of="$P/s$k/n$j" bs=64k count=9 2>/dev/null || break; done) 2>/dev/null & C=$!; sleep 0.$((k*2)); pkill -9 -f "flynfs $D "; umount -f "$P"; wait $C 2>/dev/null
 n=0; while mount | grep -q "$P" && [ $n -lt 25 ]; do sleep 1; n=$((n+1)); done; [ $n -gt 3 ] && echo "MAL colgado ${n}s"
 hdiutil detach $D >/dev/null 2>&1; D=$(hdiutil attach -nomount $I | awk "{print \$1;exit}"); $R/fsck_flyfuse_$X -q $D >/dev/null 2>&1; q=$?; y=-; [ $q = 0 ] || { $R/fsck_flyfuse_$X -y $D >/dev/null 2>&1; y=$?; }
 $R/mount_flyfuse_$X $D "$P"; e=no; echo z > "$P/z$k" 2>/dev/null && e=si; [ "$(md5 -q "$P/s$k/antes" 2>/dev/null)" = $h ] && t=si || t=NO; u=$(ls "$P/s$k" 2>/dev/null | wc -l | tr -d ' '); umount "$P"; sleep .4; $R/fsck_flyfuse_$X -n $D >/dev/null 2>&1; f=$?
 r=BIEN; [ "$e$t$f" = sisi0 ] || r=MAL; echo "$r $N corte $k: -q $q, -y $y, se escribe $e, lo anterior entero $t, ficheros $u, revisión final $f"; done; hdiutil detach $D >/dev/null

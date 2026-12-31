# repro.sh carpeta segundos fs : cortes seguidos; guarda la imagen de antes de reparar si no se repara
X=${4:-ntfs}; cd $1 || exit 1; F=$3; R=$F/flyfuse_$X.fs/Contents/Resources; P=$PWD/p; I=$PWD/c.img; mkdir -p q; P=$PWD/q; t0=$SECONDS; b=0; m=0; k=0
nuevo(){ : > $I; truncate -s 600000000 $I; D=$(hdiutil attach -nomount $I | awk '{print $1;exit}'); $R/newfs_flyfuse_$X -v p $D >/dev/null 2>&1; }
nuevo; while [ $((SECONDS-t0)) -lt $2 ]; do k=$((k+1)); $R/mount_flyfuse_$X $D $P || { echo "no monta"; break; }; mount | grep -q "$P " || { echo "NO MONTADO"; break; }; mkdir $P/s$k
 (for j in $(seq 1 400); do dd if=/dev/zero of=$P/s$k/n$j bs=64k count=9 2>/dev/null || break; done) 2>/dev/null & C=$!; sleep $((RANDOM%25/10.0+0.2)); pkill -9 -f "flynfs $D "; umount -f $P; wait $C 2>/dev/null
 hdiutil detach $D >/dev/null 2>&1; cp -c $I antes-$k.img; D=$(hdiutil attach -nomount $I | awk '{print $1;exit}')
 if s=$($R/fsck_flyfuse_$X -y $D 2>&1); then b=$((b+1)); mv antes-$k.img ultima-bien.img; else m=$((m+1)); echo "MAL corte $k: $s"; mv antes-$k.img MAL-$k.img; hdiutil detach $D >/dev/null 2>&1; nuevo; fi; done; hdiutil detach $D >/dev/null 2>&1; echo "bien $b mal $m"

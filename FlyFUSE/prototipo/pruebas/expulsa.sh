# ex.sh ntfs|ext   (dentro de la carpeta con aj.txt y las carpetas .fs en $1)
X=$1; R=$2/flyfuse_$X.fs/Contents/Resources; EX=$3; SU=$4; I=$5; P=$PWD/pex-$X; mkdir -p "$P"; O=; [ $X = ext ] && O=-4
b=0; m=0; di(){ [ $1 = 0 ] && { b=$((b+1)); echo "BIEN $2"; } || { m=$((m+1)); echo "MAL $2"; }; }
D=$(hdiutil attach -nomount $I | awk '{print $1;exit}'); $R/newfs_flyfuse_$X $O -v prueba $D >/dev/null 2>&1; di $? "formatear $X en $D"
for i in 1 2 3 4; do $R/mount_flyfuse_$X $D "$P"; mount | grep -q "$P" || { di 1 "montar, vuelta $i"; continue; }; dd if=/dev/urandom of="$P/a$i" bs=1m count=20 2>/dev/null; s=$(md5 -q "$P/a$i"); $EX finder "$P" > s.$X; grep -q 'SÍ $' s.$X && grep -q 'montado: no' s.$X; di $? "expulsar recién copiado $(tail -2 s.$X | head -1)"; $R/mount_flyfuse_$X $D "$P"; [ $(md5 -q "$P/a$i") = $s ]; di $? "contenido"; $EX finder "$P" >/dev/null; done
$R/mount_flyfuse_$X $D "$P"; mount | grep -q "$P"; di $? "montado antes de ocuparlo"; echo hola > "$P/z"; exec 9<"$P/z"; $EX finder "$P" > s.$X; grep -q 'expulsar: NO' s.$X; di $? "ocupado: $(grep expulsar: s.$X | cut -c1-100)"
$R/newfs_flyfuse_$X $O -v otro $D >/dev/null 2>&1; [ $? != 0 ]; di $? "no se deja formatear abierto"; $R/fsck_flyfuse_$X -y $D >/dev/null 2>&1; [ $? != 0 ]; di $? "no se deja reparar abierto"; [ "$(cat "$P/z")" = hola ]; di $? "sigue vivo"
exec 9<&-; $EX finder "$P" >/dev/null; $R/newfs_flyfuse_$X $O -v otro $D >/dev/null 2>&1; di $? "formatear justo tras expulsar"; $R/fsck_flyfuse_$X -n $D >/dev/null 2>&1; di $? "verificar"
$R/mount_flyfuse_$X $D "$P"; ./nom "$P" | grep VOL_NAME; hdiutil detach $D >/dev/null 2>&1; di $? "expulsar el disco entero"; mount | grep -q "$P"; [ $? = 1 ]; di $? "nada montado"; echo "== $X: BIEN $b MAL $m"

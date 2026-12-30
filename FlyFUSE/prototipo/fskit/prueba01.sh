#!/bin/bash
# Prueba 0.1: escribir por el módulo FSKit en una IMAGEN ya existente, y comprobar lo escrito con el NTFS de Apple. Sin sudo.
#   prueba01.sh imagen.img      OJO: da formato a esa imagen. Nunca usa discos reales.
. "$(dirname "$0")/fskit-sano.sh"; fskit_sano || exit 3
F=$(cd "$(dirname "$0")" && pwd); P=$(cd "$F/../.." && pwd); T=$P/build/prueba01-$(basename "$1" .img); M=$T/punto; mkdir -p "$M"; I=$(cd "$(dirname "$1")" 2>/dev/null && pwd -P)/$(basename "$1"); [ -f "$I" ] || { echo "solo imágenes"; exit 1; }
con(){ D=$(hdiutil attach $1 -nomount -nobrowse "$I" | awk 'NR==1{print $1}'); hdiutil info | grep -A60 "$I" | grep -q "^$D" && [[ $D == /dev/disk* ]] || { echo "$D no es la imagen"; exit 1; }; }
fuera(){ mount | grep -q " $M " && { umount "$M" || diskutil unmount force "$M"; }; [ -n "$D" ] && { sleep 1; hdiutil detach "$D" >/dev/null || hdiutil detach -force "$D"; D=; }; }; trap fuera EXIT
"$P/build/ntfs-x86_64/ntfsprogs/mkntfs" -F -Q -L PRUEBA "$I" >/dev/null 2>&1; S=$(date "+%Y-%m-%d %H:%M:%S")
con; mount -F -t flyntfs "$D" "$M" || { echo "MAL: no monta"; exit 1; }
FV_IMAGEN=1 python3 -I "$F/escribe.py" hacer "$M" "$T/esperado.json"; fuera
marca(){ python3 -I - "$I" <<'E'
import sys,struct
f=open(sys.argv[1],'rb'); b=f.read(512); f.seek(struct.unpack('<Q',b[48:56])[0]*struct.unpack('<H',b[11:13])[0]*b[13]+3072); r=f.read(1024); o=struct.unpack('<H',r[20:22])[0]
while r[o:o+4]!=b'\x70\0\0\0': o+=struct.unpack('<I',r[o+4:o+8])[0]
m=r[o+struct.unpack('<H',r[o+20:o+22])[0]+10]&1; print('MAL: queda marcado sucio' if m else 'BIEN: expulsado sin marca de sucio')
E
}; marca
"$P/build/ntfs-x86_64/ntfsprogs/ntfsresize" -i -f "$I" 2>&1 | grep -iE 'error|inconsist|corrupt|dirty|Space in use'
con -readonly; diskutil mount readOnly nobrowse -mountPoint "$M" "$D" >/dev/null && { echo -n "NTFS de Apple  "; python3 -I "$F/escribe.py" mirar "$M" "$T/esperado.json"; }; fuera
con; mount -F -t flyntfs "$D" "$M" && { echo -n "FlyFUSE otra vez  "; python3 -I "$F/escribe.py" mirar "$M" "$T/esperado.json"; }
fuera; /usr/bin/log show --start "$S" --style compact --predicate 'eventMessage BEGINSWITH "FLYTR" OR eventMessage BEGINSWITH "FlyFUSE:"' 2>&1 | sed 's/.*FLYTR//' > "$T/traza.txt"

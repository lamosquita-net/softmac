#!/bin/bash
# Casos peligrosos: hibernación y muerte del programa a mitad de escritura. Solo imágenes.
cd "$(dirname "$0")"; . ./montar.sh; N=$B/ntfs-x86_64/ntfsprogs; I=$T/pel.img; trap 'umount -f "$MP" 2>/dev/null; kill $SRV 2>/dev/null' EXIT
nueva(){ rm -f "$I"; mkfile -n 512m "$I"; "$N/mkntfs" -F -Q "$I" >/dev/null 2>&1; }
marca(){ python3 -I - "$I" <<'P'
import sys,struct
f=open(sys.argv[1],'rb'); b=f.read(512); m=struct.unpack('<Q',b[48:56])[0]*struct.unpack('<H',b[11:13])[0]*b[13]
f.seek(m+3072); r=f.read(1024); o=struct.unpack('<H',r[20:22])[0]
while True:
    t,l=struct.unpack('<II',r[o:o+8])
    if t==0x70: c=o+struct.unpack('<H',r[o+20:o+22])[0]; print('marca de sucio en el disco:', r[c+10]&1); break
    if t==0xffffffff: break
    o+=l
P
}
nueva; montar "$I" -w; perl -e 'print "hibr","\0"x8188' > "$MP/hiberfil.sys"; desmontar >/dev/null 2>&1
"$B/flynfs" "$I" -w </dev/null >/dev/null 2>"$T/e" & p=$!; sleep 1; kill $p 2>/dev/null && echo "MAL: abre hibernado" || cat "$T/e"
nueva; montar "$I" -w; ( for i in $(seq 1 3000); do head -c 20000 /dev/zero > "$MP/f$i" || break; done ) 2>/dev/null & E=$!; sleep 4; kill -9 $SRV; umount -f "$MP"; wait $E 2>/dev/null; echo "programa matado a mitad:"; marca
"$N/ntfsfix" -n "$I" | tail -2; "$B/disco" "$I" 512 2>&1 >/dev/null | tail -1; echo "ficheros legibles: $("$B/disco" "$I" 512 2>/dev/null | wc -l)"
"$B/flynfs" "$I" -w </dev/null >/dev/null 2>"$T/e" & p=$!; sleep 1; kill $p 2>/dev/null && echo "MAL: vuelve a escribir en un disco cortado" || echo "al reconectar para escribir: $(cat "$T/e")"
nueva; montar "$I" -w; echo hola > "$MP/x"; desmontar >/dev/null 2>&1; echo "tras expulsar bien:"; marca

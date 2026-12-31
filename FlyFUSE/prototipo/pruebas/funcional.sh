#!/bin/bash
# Batería de la 0.1 sobre una imagen NTFS nueva: escribe por el montaje, desmonta, revisa y vuelve a leer.
cd "$(dirname "$0")"; . ./montar.sh; N=$B/ntfs-x86_64/ntfsprogs; IMG=${IMG:-$B/func.img}; W=$B/origen; ok=0; mal=0
c(){ if ( eval "$2" ); then ok=$((ok+1)); else mal=$((mal+1)); echo "MAL: $1"; fi; }
libre "$IMG"; mkfile -n 256m "$IMG"; "$N/mkntfs" -F -Q -L FUNC "$IMG" >/dev/null 2>&1; mkdir -p "$W"; head -c 20000000 /dev/urandom > "$W/g"; 
montar "$IMG" -w || exit 1; trap 'umount -f "$MP" 2>/dev/null; kill $SRV 2>/dev/null' EXIT
c "copiar 20 MB" 'cp "$W/g" "$MP/g" && cmp "$W/g" "$MP/g"'
c "carpeta con eñe" 'mkdir "$MP/Año ñandú" && [ -d "$MP/Año ñandú" ]'
c "300 ficheros" 'for i in $(seq 300); do echo "f$i" > "$MP/Año ñandú/f$i.txt" || exit 1; done; [ $(ls "$MP/Año ñandú" | wc -l) -eq 300 ]'
c "borrar 150" 'for i in $(seq 150); do rm "$MP/Año ñandú/f$i.txt"; done; [ $(ls "$MP/Año ñandú" | wc -l) -eq 150 ]'
L=$(printf 'x%.0s' $(seq 200)); c "nombre de 200" 'echo a > "$MP/$L" && [ "$(cat "$MP/$L")" = a ]'
c "renombrar y mover" 'mv "$MP/$L" "$MP/Año ñandú/corto" && [ -f "$MP/Año ñandú/corto" ] && [ ! -e "$MP/$L" ]'
c "renombrar encima" 'echo uno>"$MP/a"; echo dos>"$MP/b"; mv -f "$MP/b" "$MP/a"; [ "$(cat "$MP/a")" = dos ] && [ ! -e "$MP/b" ]'
c "añadir" 'echo tres >> "$MP/a"; [ "$(tail -1 "$MP/a")" = tres ]'
c "escribir en medio" 'cp "$W/g" "$W/h"; for f in "$W/h" "$MP/g"; do printf HOLA | dd of="$f" bs=1 seek=7654321 conv=notrunc 2>/dev/null; done; cmp "$W/h" "$MP/g"'
c "truncar" 'truncate -s 1000 "$MP/g" && [ $(stat -f %z "$MP/g") -eq 1000 ]'
c "ampliar con hueco a ceros" 'truncate -s 5000000 "$MP/g"; [ $(tail -c 4999000 "$MP/g" | tr -d "\0" | wc -c) -eq 0 ]'
c "carpeta llena no se borra" '! rmdir "$MP/Año ñandú" 2>/dev/null && [ -f "$MP/Año ñandú/corto" ]'
c "disco lleno avisa" '! dd if=/dev/zero of="$MP/lleno" bs=1m count=400 2>/dev/null; rm -f "$MP/lleno"; echo x > "$MP/tras" && [ "$(cat "$MP/tras")" = x ]'
c "fechas con cp -p, ficheros y carpetas" 'mkdir "$W/f$$"; echo z>"$W/f$$/viejo"; touch -t 200109090346.40 "$W/f$$/viejo" "$W/f$$"; cp -Rp "$W/f$$" "$MP/fechas" && [ $(stat -f %m "$MP/fechas/viejo") -eq $(stat -f %m "$W/f$$/viejo") ] && [ $(stat -f %m "$MP/fechas") -eq $(stat -f %m "$W/f$$") ]'
( cd "$MP" && find . -type f ! -name '._*' -exec md5 -r {} + | sort -k2 ) > "$B/s1"
desmontar; trap - EXIT
c "ntfsfix -n limpio" '"$N/ntfsfix" -n "$IMG" >/dev/null 2>&1'
montar "$IMG"; ( cd "$MP" && find . -type f ! -name '._*' -exec md5 -r {} + | sort -k2 ) > "$B/s2"
c "mismas sumas tras remontar" 'cmp "$B/s1" "$B/s2" && [ $(wc -l < "$B/s1") -gt 150 ]'
c "solo lectura rechaza" '! touch "$MP/no" 2>/dev/null'
desmontar >/dev/null 2>&1
for x in 512 4096; do "$B/disco" "$IMG" $x 2>/dev/null | sort -k2 > "$B/s3"; c "disco por funciones, sector $x, en páginas de 50" 'cmp "$B/s2" "$B/s3"'; done
# disco sucio e hibernado: no debe abrirse para escribir
cp -c "$IMG" "$B/sucio.img"; python3 -I - "$B/sucio.img" <<'P'
import sys,struct
f=open(sys.argv[1],'r+b'); b=f.read(512); cl=struct.unpack('<H',b[11:13])[0]*b[13]; m=struct.unpack('<Q',b[48:56])[0]*cl
f.seek(m+3*1024); r=bytearray(f.read(1024)); o=struct.unpack('<H',r[20:22])[0]
while struct.unpack('<I',r[o:o+4])[0]!=0xffffffff:
    t,l=struct.unpack('<II',r[o:o+8])
    if t==0x70:
        c=o+struct.unpack('<H',r[o+20:o+22])[0]; r[c+10]|=1; e=struct.unpack('<Q',b[56:64])[0]*cl; [(f.seek(q+3*1024),f.write(r)) for q in (m,e)]; print('marcado sucio'); break   # la tabla y su copia
    o+=l
P
c "sucio: no escribe" '! "$B/flynfs" "$B/sucio.img" -w </dev/null >/dev/null 2>"$B/e"; grep -q "no se abre" "$B/e"'
montar "$B/sucio.img" && c "sucio: sí se lee" '[ $(find "$MP" -type f ! -name "._*" | wc -l) -gt 150 ]'; desmontar >/dev/null 2>&1
echo "BIEN $ok  MAL $mal"

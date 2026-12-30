#!/bin/bash
# Batería sobre una imagen ext nueva y propia, montada por NFS local: escribe, desmonta, e2fsck -fn y vuelve a leer.  Uso: funcional-ext.sh tipo bloque
cd "$(dirname "$0")"; . ./montar.sh; export FLY=flynfs-ext FV_RAPIDO=1; T=${1:-ext4}; IMG=$B/func-$T.img; W=$B/origen; ok=0; mal=0; J=$B/e2fs
c(){ if ( eval "$2" ); then ok=$((ok+1)); else mal=$((mal+1)); echo "MAL: $1"; fi; }
libre "$IMG"; [ -f "$IMG" ] || mkfile -n 256m "$IMG"; $J/mke2fs -q -F -t $T -b ${2:-4096} -L FUNC "$IMG"; mkdir -p "$W"; [ -f "$W/g" ] || head -c 20000000 /dev/urandom > "$W/g"
montar "$IMG" -w || exit 1; trap 'umount -f "$MP" 2>/dev/null; kill $SRV 2>/dev/null' EXIT; A="Año ñandú"
c "copiar 20 MB" 'cp "$W/g" "$MP/g" && cmp "$W/g" "$MP/g"'
c "carpeta con eñe" 'mkdir "$MP/$A" && [ -d "$MP/$A" ]'
c "300 ficheros" 'for i in $(seq 300); do echo "f$i" > "$MP/$A/f$i.txt" || exit 1; done; [ $(ls "$MP/$A" | wc -l) -eq 300 ]'
c "borrar 150" 'for i in $(seq 150); do rm "$MP/$A/f$i.txt"; done; [ $(ls "$MP/$A" | wc -l) -eq 150 ]'
L=$(printf 'x%.0s' $(seq 200)); c "nombre de 200" 'echo a > "$MP/$L" && [ "$(cat "$MP/$L")" = a ]'
c "renombrar y mover" 'mv "$MP/$L" "$MP/$A/corto" && [ -f "$MP/$A/corto" ] && [ ! -e "$MP/$L" ]'
c "renombrar encima" 'echo uno>"$MP/a"; echo dos>"$MP/b"; mv -f "$MP/b" "$MP/a"; [ "$(cat "$MP/a")" = dos ] && [ ! -e "$MP/b" ]'
c "mayúsculas son otro fichero" 'echo M > "$MP/A"; [ "$(cat "$MP/a")" = dos ] && [ "$(cat "$MP/A")" = M ]'
c "añadir" 'echo tres >> "$MP/a"; [ "$(tail -1 "$MP/a")" = tres ]'
c "enlace simbólico" 'ln -s a "$MP/sim" && [ "$(readlink "$MP/sim")" = a ] && [ "$(tail -1 "$MP/sim")" = tres ]'
c "enlace simbólico largo" 'ln -s "$L" "$MP/sim2" && [ "$(readlink "$MP/sim2")" = "$L" ]'
c "enlace duro" 'ln "$MP/a" "$MP/duro" && [ $(stat -f %l "$MP/a") -eq 2 ] && rm "$MP/a" && [ "$(tail -1 "$MP/duro")" = tres ]'
c "escribir en medio" 'cp "$W/g" "$W/h"; for f in "$W/h" "$MP/g"; do printf HOLA | dd of="$f" bs=1 seek=7654321 conv=notrunc 2>/dev/null; done; cmp "$W/h" "$MP/g"'
c "truncar" 'truncate -s 1000 "$MP/g" && [ $(stat -f %z "$MP/g") -eq 1000 ]'
c "ampliar con hueco a ceros" 'truncate -s 5000000 "$MP/g"; [ $(tail -c 4999000 "$MP/g" | tr -d "\0" | wc -c) -eq 0 ]'
c "carpeta llena no se borra" '! rmdir "$MP/$A" 2>/dev/null && [ -f "$MP/$A/corto" ]'
c "disco lleno avisa" '! dd if=/dev/zero of="$MP/lleno" bs=1m count=400 2>/dev/null; rm -f "$MP/lleno"; echo x > "$MP/tras" && [ "$(cat "$MP/tras")" = x ]'
c "árbol del sistema con permisos y enlaces" 'cp -R /usr/share/zoneinfo/Europe "$MP/arbol" && diff -r /usr/share/zoneinfo/Europe "$MP/arbol"'
c "fechas con cp -p, ficheros y carpetas" 'mkdir "$W/f$$"; echo z>"$W/f$$/viejo"; touch -t 200109090346.40 "$W/f$$/viejo" "$W/f$$"; cp -Rp "$W/f$$" "$MP/fechas" && [ $(stat -f %m "$MP/fechas/viejo") -eq $(stat -f %m "$W/f$$/viejo") ] && [ $(stat -f %m "$MP/fechas") -eq $(stat -f %m "$W/f$$") ]'
( cd "$MP" && find . -type f ! -name '._*' -exec md5 -r {} + | sort -k2 ) > "$B/s1"
desmontar; trap - EXIT
c "e2fsck -fn limpio" '$J/e2fsck -fn "$IMG" > "$B/fsck.txt" 2>&1 || { cat "$B/fsck.txt"; false; }'
montar "$IMG"; ( cd "$MP" && find . -type f ! -name '._*' -exec md5 -r {} + | sort -k2 ) > "$B/s2"
c "mismas sumas tras remontar" 'cmp "$B/s1" "$B/s2" && [ $(wc -l < "$B/s1") -gt 150 ]'
c "solo lectura rechaza" '! touch "$MP/no" 2>/dev/null'
desmontar >/dev/null 2>&1; echo "$T/${2:-4096}: BIEN $ok  MAL $mal"

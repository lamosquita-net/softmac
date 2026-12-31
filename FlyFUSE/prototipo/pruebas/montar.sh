# Uso: . montar.sh ; montar imagen [-w] ; ... ; desmontar.   Solo imágenes; sin sudo; oculto al Finder; montaje con espera: aguanta la pausa de 30 s de un USB defectuoso y, a los 50 s sin respuesta, macOS lo expulsa.
B=$(cd "$(dirname "${BASH_SOURCE:-$0}")/../../build" && pwd); MP=$B/punto
montar(){ [ -f "$1" ] || { echo "solo imágenes"; return 1; }; mkdir -p "$MP"; chmod 555 "$MP" 2>/dev/null; : > "$B/puerto"; "$B/${FLY:-flynfs}" "$1" $2 >"$B/puerto" 2>"$B/flynfs.log" & SRV=$!
  for i in 1 2 3 4 5 6 7 8 9 10; do [ -s "$B/puerto" ] && break; sleep 0.1; done; PU=$(cat "$B/puerto"); [ -n "$PU" ] || { cat "$B/flynfs.log"; return 1; }
  mount_nfs -o vers=3,tcp,port=$PU,mountport=$PU,${ESPERA:-hard,intr,timeo=50,deadtimeout=45},nolocks,locallocks,rsize=${IO:-1048576},wsize=${IO:-1048576},readahead=${RA:-16},rdirplus,nobrowse,noresvport,nosuid,nodev$([ "$2" = -w ] || echo ,rdonly) 127.0.0.1:/ "$MP"; }
desmontar(){ cd "$B"; umount "$MP" || umount -f "$MP"; kill $SRV; wait $SRV 2>/dev/null; while kill -0 $SRV 2>/dev/null; do sleep 0.1; done; cat "$B/flynfs.log"; }
# La carpeta del punto queda sin permiso de escritura: si macOS expulsa el volumen, escribir ahí da error en vez de caer en el disco interno.
# Las pruebas rehacen sus imágenes desde cero: nunca una que esté conectada (el 26-12 se vació así la de «Prueba FlyFUSE»).
libre(){ hdiutil info | grep -qF "$1" && { echo "PARADO: $1 está conectada; expúlsala antes o usa otra"; exit 1; }; return 0; }

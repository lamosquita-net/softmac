# Uso: . montar.sh ; montar imagen [-w] ; ... ; desmontar.   Solo imágenes; sin sudo; oculto al Finder; montaje blando.
A=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd); B=$A/build; T=${FLYFUSE_TMP:-$B}; MP=$B/punto; mkdir -p "$T"   # T: donde van las imágenes
montar(){ [ -f "$1" ] || { echo "solo imágenes"; return 1; }; mkdir -p "$MP"; : > "$B/puerto"; "$B/flynfs" "$1" $2 >"$B/puerto" 2>"$B/flynfs.log" & SRV=$!
  for i in 1 2 3 4 5 6 7 8 9 10; do [ -s "$B/puerto" ] && break; sleep 0.1; done; PU=$(cat "$B/puerto"); [ -n "$PU" ] || { cat "$B/flynfs.log"; return 1; }
  mount_nfs -o vers=3,tcp,port=$PU,mountport=$PU,soft,intr,timeo=50,retrans=2,deadtimeout=20,nolocks,locallocks,rsize=${IO:-1048576},wsize=${IO:-1048576},readahead=${RA:-16},rdirplus,nobrowse,noresvport,nosuid,nodev$([ "$2" = -w ] || echo ,rdonly) 127.0.0.1:/ "$MP"; }
desmontar(){ cd "$B"; umount "$MP" || umount -f "$MP"; kill $SRV; wait $SRV; cat "$B/flynfs.log"; }

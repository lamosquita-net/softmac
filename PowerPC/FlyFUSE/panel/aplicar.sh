#!/bin/bash
# FlyFUSE: vuelve a montar discos para que tomen los ajustes nuevos. Lo usan el panel y la app, sin permisos especiales.
#   aplicar.sh formato exfat|ntfs [cargar]   los de ese formato que estén montados; con «cargar», también los exFAT sin montar
#   aplicar.sh disco diskNsM                 ese disco
# Escribe el nombre de los que no se han podido desmontar, porque algo los está usando.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
R=/var/run/flyfuse        # un fichero por disco, con su formato y su número de serie: lo escriben mount_exfat y mount_ntfs-3g
nombre() { mount | sed -n "s|^/dev/$1 on /Volumes/\(.*\) ([^(]*\$|\1|p"; }
de_formato() {
  mount | sed -n 's|^/dev/\(disk[0-9s]*\) on .* (fusefs,.*|\1|p' | while read -r d; do
    grep -q "^$1-" "$R/$d" 2>/dev/null && echo "$d"
  done
  if [ "$1" = ntfs ]; then
    mount | sed -n 's|^/dev/\(disk[0-9s]*\) on .* (ntfs,.*|\1|p'
  elif [ "$2" = cargar ]; then
    for f in "$R"/disk*; do
      d=$(basename "$f")
      grep -q '^exfat-' "$f" 2>/dev/null && [ -e "/dev/$d" ] && [ -z "$(nombre "$d")" ] && echo "$d"
    done
  fi
}
case "$1" in
  formato) L=$(de_formato "$2" "$3");;
  disco) L=$2;;
  *) exit 64;;
esac
for d in $L; do
  n=$(nombre "$d")
  if [ -n "$n" ]; then
    diskutil unmount "$d" >/dev/null 2>&1
    [ -n "$(nombre "$d")" ] && { echo "$n"; continue; }
  fi
  diskutil mount "$d" >/dev/null 2>&1
done
exit 0

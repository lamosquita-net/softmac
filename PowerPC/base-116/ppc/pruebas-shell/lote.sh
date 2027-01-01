#!/bin/bash
# Prepara el lote de content_shell para el G5. Uso: lote.sh <src> <out> <carpeta de lotes> <nombre>   En el G5: bash todo.sh
set -eu
A=$(cd "$(dirname "$0")" && pwd); S=$(cd "$1" && pwd); L=$3; N=$4; D=$L/$N; export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}
[ ! -e "$D" ] || { echo "ya existe $D"; exit 1; }
mkdir -p "$D"; cp -Rc "$S/out/$2/Content Shell.app" "$D/"; cp "$A"/{todo.sh,basica.html} "$D/"
"$G5/cadena/bin/powerpc-apple-darwin9-gcc" -std=gnu99 -O2 -isysroot "$G5/sdk/MacOSX10.5.sdk" -mmacosx-version-min=10.5 "$A/foto.c" -framework ApplicationServices -o "$D/foto"
find "$D" -type f -perm +111 ! -name todo.sh | while read -r x; do
  "$A/../herramientas/strip" -S "$x"
  ! strings -a "$x" | grep -q "$HOME" || { echo "lleva una ruta de esta máquina: $x"; exit 1; }
done
tar czf "$D.tgz" -C "$L" "$N"; ls -la "$D.tgz"; shasum -a 256 "$D.tgz"; md5 -q "$D.tgz"

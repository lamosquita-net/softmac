#!/bin/bash
# Vuelve a enlazar todas las imágenes de <src>/out/<nombre> tras cambiar la capa: ninja no se entera de que cambió. No recompila nada.
set -eu
G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}; unset SDKROOT CPATH LIBRARY_PATH
bash "$(dirname "$0")/construye.sh" "$1/leopard"; cd "$1"
{ find . -name '*.dylib.enlace'; find . -name '*.enlace' ! -name '*.dylib.enlace' ! -name 'prueba*'; } | sed 's|^\./||' | while read -r e; do
  f=${e%.enlace}; [ -f "$f" ] || continue
  nice -n 19 "$G5/cadena/bin/powerpc-apple-darwin9-g++" "@$e"; echo "$f"
done

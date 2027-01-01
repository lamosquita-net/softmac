#!/bin/bash
# Construye libleopard.a en la carpeta indicada. Lo llama gn.sh.
set -eu
A=$(cd "$(dirname "$0")" && pwd); O=$1; H=$A/../herramientas; mkdir -p "$O"
export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}
for f in "$A"/{leopard,puertos,kevent64,dispatch,seguridad,fileport,registro,coretext,iosurface,zona,complejos}.c "$A/../../../v8/guiones/compat/compat.c"; do
  "$H/clang" -c -O2 -Wall -Wno-deprecated-declarations "$f" -o "$O/$(basename "$f" .c).o"
done
for f in leopard-objc appkit; do
  "$H/clang" -c -O2 -Wall -fobjc-arc -Wno-deprecated-declarations "$A/$f.m" -o "$O/$f.o"
done
"$H/clang" -c -O2 -Wall "$A/excepciones.m" -o "$O/excepciones.o"
"$H/libtool" -static -o "$O/libleopard.a" "$O"/{leopard,puertos,kevent64,dispatch,seguridad,fileport,registro,coretext,iosurface,zona,complejos,compat,excepciones}.o

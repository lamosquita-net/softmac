#!/bin/bash
# Construye libleopard.a en la carpeta indicada. Lo llama gn.sh.
set -eu
A=$(cd "$(dirname "$0")" && pwd); O=$1; H=$A/../herramientas; mkdir -p "$O"
export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}
for f in "$A"/{leopard,puertos,kevent64,dispatch,seguridad,fileport,registro}.c "$A/../../../v8/guiones/compat/compat.c"; do
  "$H/clang" -c -O2 -Wall -Wno-deprecated-declarations "$f" -o "$O/$(basename "$f" .c).o"
done
"$H/clang" -c -O2 -fobjc-arc -Wno-deprecated-declarations "$A/leopard-objc.m" -o "$O/leopard-objc.o"
"$H/libtool" -static -o "$O/libleopard.a" "$O"/{leopard,puertos,kevent64,dispatch,seguridad,fileport,registro,compat}.o

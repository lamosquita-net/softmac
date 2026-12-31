#!/bin/bash
# ¿Lleva este llc el arreglo del acarreo (parches/llvm-23-acarreo-al-partir-bloques.patch)? Sin él, aborta con acarreo.ll.
# Uso: mira-llc.sh [llc]
P=$(cd "$(dirname "$0")" && pwd); L=${1:-${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}/cadena/llvm/bin/llc}
[ -x "$L" ] || { echo "FALLO: no hay llc en $L"; exit 1; }
s=$("$L" -O2 -mtriple=powerpc-apple-macosx10.5 -mcpu=7400 -relocation-model=pic -verify-machineinstrs "$P/acarreo.ll" -o /dev/null 2>&1) && { echo "acarreo: BIEN"; exit 0; }
echo "acarreo: FALLO"; grep -m2 -E 'LLVM ERROR|needs to be live|Bad machine' <<< "$s"; exit 1

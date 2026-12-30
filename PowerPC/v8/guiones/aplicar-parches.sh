#!/bin/bash
# Aplica la serie de powerpc-ports/lang/v8-13.6 en el orden del Portfile. Uso: aplicar-parches.sh <src> <files>
set -u; cd "$1"
for p in "$2"/0*.patch; do
  out=$(/usr/bin/patch -p1 --no-backup-if-mismatch < "$p" 2>&1); r=$?
  n=$(printf '%s\n' "$out" | grep -c '^patching'); f=$(printf '%s\n' "$out" | grep -ciE 'fuzz|offset')
  echo "$(basename "$p") estado=$r ficheros=$n desplazados=$f"
  if [ $r -ne 0 ]; then printf '%s\n' "$out"; exit 1; fi
done

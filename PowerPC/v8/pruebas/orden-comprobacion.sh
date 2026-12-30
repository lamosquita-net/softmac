#!/bin/bash
# d8 de comprobación (todos los DCHECK). Primero, lo urgente: humo, pruebas propias, las que fallaron por -fno-strict-aliasing y las 88 que piden verificadores.
# Con RESTO=1, además las demás de mjsunit. Reanudable: si se corta, se repite la misma orden.
cd "$(dirname "$0")" || exit 1; ulimit -c 0; mkdir -p salida
if [ ! -f salida/propias.txt ]; then
  { for p in d8-smoke indices-altos typed-arrays-le atomicos-wasm; do ./d8 --verify-heap $p.js > salida/$p.txt 2>&1; echo "$p: estado $? $(grep -E 'checks passed|MAL$|bien' salida/$p.txt | tail -1)"; done; } 2>&1 | tee salida/propias-parcial.txt
  mv salida/propias-parcial.txt salida/propias.txt
fi
cd v8
c() { python ../correr-lista.py ../d8 ../$1.tsv ../salida/$1.tsv -t $2 -j 2 2>&1 | tee -a ../salida/registro.txt; }
c lista-corta 900; c lista-88 900
[ -z "$RESTO" ] || c lista-resto 600

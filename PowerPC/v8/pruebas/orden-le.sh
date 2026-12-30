#!/bin/bash
# d8 con typed arrays en little-endian y atómicos de WebAssembly. Reanudable. Primero lo rápido (humo y pruebas propias en cuatro modos, medidas); luego las listas.
cd "$(dirname "$0")" || exit 1; ulimit -c 0; mkdir -p salida
if [ ! -f salida/rapido.txt ]; then
  { ./d8 d8-smoke.js; echo "estado=$?"; } > salida/humo.txt 2>&1; tail -3 salida/humo.txt
  for m in "--no-opt" "" "--always-turbofan" "--jitless"; do for p in indices-altos typed-arrays-le atomicos-wasm asmjs-memoria; do
    [ "$m$p" = "--jitlessatomicos-wasm" ] || [ "$m$p" = "--jitlessasmjs-memoria" ] && continue   # sin JIT no hay WebAssembly
    echo "== $p.js $m"; ./d8 --allow-natives-syntax $m $p.js > salida/$p$m.txt 2>&1; echo "estado=$?" >> salida/$p$m.txt; tail -4 salida/$p$m.txt | cut -c1-300
  done; done 2>&1 | tee salida/rapido-parcial.txt
  for i in 1 2; do ./d8 medir-typed-arrays.js > salida/ta-le-$i.txt 2>&1; ./d8-be medir-typed-arrays.js > salida/ta-be-$i.txt 2>&1
    ./d8 medir.js > salida/medir-$i.txt 2>&1; ./d8 motor-extra.js > salida/extra-$i.txt 2>&1; done
  mv salida/rapido-parcial.txt salida/rapido.txt
fi
[ -z "$RAPIDO" ] || exit 0
cd v8
c() { python ../correr-lista.py ../d8 ../$1.tsv ../salida/$1.tsv -t $2 -j $3 2>&1 | tee -a ../salida/registro.txt; }
c mjsunit 120 2; c wasm 120 2; c lentas 1800 1

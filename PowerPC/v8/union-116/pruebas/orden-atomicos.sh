#!/bin/bash
# Repite 150 veces una prueba de atómicos con hilos, con el d8 de antes, el de ahora y el de G4.
cd "$(dirname "$0")/v8" || exit 1; ulimit -c 0; p=atomics64-stress
for d in antes 970 g4; do b=0; m=0; i=0
  while [ $i -lt 150 ]; do i=$((i+1))
    if ../d8-$d --test test/mjsunit/mjsunit.js test/mjsunit/wasm/$p.js --random-seed=$i --nohard-abort --testing-d8-test-runner > ../salida/ultimo.log 2>&1; then b=$((b+1)); else m=$((m+1)); fi
  done; echo "$p $d: $b bien, $m mal"; done 2>&1 | tee ../salida/repite.txt

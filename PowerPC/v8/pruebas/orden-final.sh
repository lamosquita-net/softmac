#!/bin/bash
# Las V8 definitivas: d8-970, d8-sin970 y d8-comp3 (la del 970 con todas las comprobaciones internas). Reanudable.
# Primero, unos 10 minutos: el perfilador (señales) y las pruebas propias. Con LISTAS=1, además mjsunit con comprobaciones y mjsunit y WebAssembly con d8-970.
cd "$(dirname "$0")" || exit 1; ulimit -c 0; mkdir -p salida
if [ ! -f salida/perfilador.txt ]; then
  for d in comp3 970 sin970; do for o in "--prof" "--log --log-all" "--prof --prof-sampling-interval=100"; do for i in 1 2 3 4 5; do
    ./d8-$d $o --logfile=/dev/null perfilador.js > salida/ultimo.txt 2>&1; e=$?
    echo "$d $o ($i): estado $e; $(grep -ac '^tick,' salida/ultimo.txt) señales; $(grep -aoE 'performance.now: .*|Debug check failed.*|CSA_DCHECK failed.*|Received signal.*' salida/ultimo.txt | tail -1 | cut -c1-150)"
  done; done; done 2>&1 | tee salida/perfilador-parcial.txt; mv salida/perfilador-parcial.txt salida/perfilador.txt
fi
if [ ! -f salida/propias.txt ]; then
  for d in comp3 970 sin970; do for p in d8-smoke conversiones-exactas indices-altos typed-arrays-le atomicos-wasm asmjs-memoria; do
    v=; [ $d = comp3 ] && v=--verify-heap
    ./d8-$d --allow-natives-syntax $v $p.js > salida/$d-$p.txt 2>&1; echo "$d $p: estado $? $(grep -E 'checks passed|bien|MAL$|fallos$' salida/$d-$p.txt | tail -1 | cut -c1-130)"
  done; done 2>&1 | tee salida/propias-parcial.txt; mv salida/propias-parcial.txt salida/propias.txt
fi
[ -n "$LISTAS" ] || exit 0
cd v8; c() { python ../correr-lista.py ../d8-$1 ../$2.tsv ../salida/$2-$1.tsv -t $3 -j 2 2>&1 | tee -a ../salida/registro.txt; }
c 970 mjsunit 120; c 970 wasm 120; c comp3 lista-88 900; c comp3 lista-lenta 2400; c comp3 lista-comp 600

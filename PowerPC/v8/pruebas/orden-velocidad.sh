#!/bin/bash
# Compara d8-antes, d8-sin970 (separar bien guardados y lecturas) y d8-970 (además, V8_PPC_970). Primero, que calculen bien; luego, tiempos.
# Con LISTAS=1, mjsunit y WebAssembly oficial con los dos nuevos. Reanudable.
cd "$(dirname "$0")" || exit 1; ulimit -c 0; mkdir -p salida
if [ ! -f salida/exactas.txt ]; then
  for d in sin970 970; do echo "=== $d"; ./d8-$d d8-smoke.js 2>&1 | tail -1
    for m in "" --no-opt --always-turbofan --jitless; do for p in conversiones-exactas indices-altos typed-arrays-le atomicos-wasm asmjs-memoria; do
      case "$m$p" in --jitlessatomicos-wasm|--jitlessasmjs-memoria) continue;; esac   # sin JIT no hay WebAssembly
      ./d8-$d --allow-natives-syntax $m $p.js > salida/$d-$p$m.txt 2>&1; echo "$p $m: estado $? $(grep -E 'bien|MAL$|fallos$' salida/$d-$p$m.txt | tail -1 | cut -c1-150)"
    done; done; done 2>&1 | tee salida/exactas-parcial.txt; mv salida/exactas-parcial.txt salida/exactas.txt
fi
if [ ! -f salida/tiempos.txt ]; then
  for i in 1 2 3; do for d in antes sin970 970; do for p in medir medir-typed-arrays conversion motor-extra; do
    o=; [ $p = conversion ] && o=--no-use-osr   # si compila a media vuelta, lo que aprende de los tipos depende del azar
    ./d8-$d --allow-natives-syntax $o $p.js > salida/$p-$d-$i.txt 2>&1; done; done
    [ ! -f d8-be ] || ./d8-be medir-typed-arrays.js > salida/medir-typed-arrays-be-$i.txt 2>&1; done; date > salida/tiempos.txt
fi
[ -n "$LISTAS" ] || exit 0
cd v8; for d in 970 sin970; do for l in mjsunit wasm; do python ../correr-lista.py ../d8-$d ../$l.tsv ../salida/$l-$d.tsv -t 120 -j 2 2>&1 | tee -a ../salida/registro.txt; done; done

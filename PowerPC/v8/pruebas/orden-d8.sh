#!/bin/bash
# Primer arranque de d8, prueba de humo y medidas. bash orden.sh
cd "$(dirname "$0")" || exit 1
ulimit -c 0; mkdir -p salida; malas=0
corre() { # nombre, argumentos de d8...
  n=$1; shift; ( time ./d8 "$@" ) > salida/$n.txt 2>&1; e=$?; echo "estado=$e" >> salida/$n.txt
  echo "$n: estado $e; $(grep -c '^FAIL' salida/$n.txt) FAIL, $(grep -c '^PASS' salida/$n.txt) PASS"
  if [ $e -gt 1 ]; then malas=1; printf "run\nbt 40\ninfo registers\nx/24i \$pc-48\nkill\nquit\n" > salida/gdb.txt
    /usr/bin/gdb -batch -x salida/gdb.txt --args ./d8 "$@" > salida/$n-gdb.txt 2>&1 < /dev/null; fi
}
corre 1-primera -e 'print("hola desde el G5, V8 " + version() + ", 6*7=" + 6*7)'; cat salida/1-primera.txt
corre 2-jit --allow-natives-syntax --trace-opt -e 'function f(a,b){return (a*b+a)|0} %PrepareFunctionForOptimization(f); f(3,4); f(5,6); %OptimizeFunctionOnNextCall(f); print("optimizada: " + f(6,7) + ", estado " + %GetOptimizationStatus(f).toString(2))'
corre 3-humo d8-smoke.js
corre 4-humo-sin-jit --no-opt d8-smoke.js
corre 5-humo-jitless --jitless d8-smoke.js -- skip=wasm
for v in 1 2 3; do
  corre 6-medir-jit-$v medir.js
  corre 7-medir-sin-opt-$v --no-opt medir.js
  corre 8-extra-jit-$v motor-extra.js
  corre 9-extra-sin-opt-$v --no-opt motor-extra.js
done
corre a-medir-jitless --jitless medir.js
corre b-extra-jitless --jitless motor-extra.js
tail -4 salida/3-humo.txt; grep '^FAIL' salida/3-humo.txt | head -20; cat salida/6-medir-jit-1.txt salida/7-medir-sin-opt-1.txt
exit $malas

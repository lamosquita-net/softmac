#!/bin/bash
# bash atomics64-tamanos.sh <d8> <carpeta v8 con test/mjsunit> [semillas]
# ¿Los fallos de atomics64-stress vienen de mezclar tamaños? La misma prueba con todo mezclado, solo 64 bits y solo 8, 16 y 32.
# Hay que mirar "sin decidir" aparte: la prueba se da por buena cuando agota la búsqueda (10 millones de pasos).
d8=$(cd "$(dirname "$1")" && pwd)/$(basename "$1"); cd "$2" || exit 1; N=${3:-40}
w=test/mjsunit/wasm; antes='Math.floor(random \* opCodes.length)'
[ "$(grep -c "$antes" $w/atomics64-stress.js)" = 1 ] || { echo "atomics64-stress.js no es la esperada"; exit 1; }
sed "s/$antes/Math.floor(random * 8) * 4/" $w/atomics64-stress.js > $w/at-solo64.js
sed "s/$antes/Math.floor(random * 8) * 4 + 1 + Math.floor(Math.random() * 3)/" $w/atomics64-stress.js > $w/at-menores.js
cp $w/atomics64-stress.js $w/at-mezcla.js
for v in mezcla solo64 menores; do b=0; m=0; s=0; o=0; i=1
  while [ $i -le $N ]; do
    t=$("$d8" --experimental-wasm-exnref --test test/mjsunit/mjsunit.js $w/at-$v.js --random-seed=$i --nohard-abort --testing-d8-test-runner 2>&1 < /dev/null)
    case "$t" in *"Search timed out"*) s=$((s+1));; *FAIL*) m=$((m+1));; *PASS*) b=$((b+1));; *) o=$((o+1));; esac; i=$((i+1))
  done; echo "$v: $b bien, $m mal, $s sin decidir, $o otra cosa"
done

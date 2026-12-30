#!/bin/bash
# Diagnóstico: ¿por qué «enteros» tardó una vez 2.858 ms en vez de 307? Muchas pasadas con y sin carga, guardando la traza de las lentas. Y la caída con --prof.
cd "$(dirname "$0")" || exit 1; ulimit -c 0; mkdir -p salida
serie() { # nombre pasadas opciones...
  n=$1; k=$2; shift 2; echo "== $n: $(uptime)"; i=0
  while [ $i -lt $k ]; do i=$((i+1)); ./d8 --trace-opt --trace-osr --trace-deopt "$@" enteros.js > salida/t.txt 2>&1
    m=$(awk '/^MS/{print $2}' salida/t.txt); printf '%s ' $m; [ "$m" -gt 600 ] && cp salida/t.txt salida/lenta-$n-$i-$m.txt; done; echo; cp salida/t.txt salida/ultima-$n.txt; }
{
ps -axo pcpu,comm | sort -rn | head -5
serie libre 40
serie sin-segundo-plano 10 --no-concurrent-recompilation
serie sin-osr-concurrente 10 --no-concurrent-osr
C=""; for x in 1 2; do ( while :; do :; done ) & C="$C $!"; done
serie carga2 12
for x in 3 4; do ( while :; do :; done ) & C="$C $!"; done
serie carga4 8
serie carga4-sin-segundo-plano 4 --no-concurrent-recompilation
kill $C; wait 2>/dev/null
serie libre-otra-vez 10
echo "== prof"; cd v8
printf 'run\ninfo threads\nthread apply all bt\nx/6i $pc-12\ninfo registers\nkill\nquit\n' > ../salida/gdb.txt
for i in 1 2 3; do ../d8 --test test/mjsunit/mjsunit.js test/mjsunit/wasm/interrupt-worker-with-perf.js --prof --logfile=../salida/v8.log > ../salida/prof-$i.txt 2>&1; echo "prof $i estado $?"; done
echo 'print(1)' > ../salida/uno.js; ../d8 --prof --logfile=../salida/v8b.log ../salida/uno.js > ../salida/prof-simple.txt 2>&1; echo "prof simple estado $?"
/usr/bin/gdb -batch -x ../salida/gdb.txt --args ../d8 --test test/mjsunit/mjsunit.js test/mjsunit/wasm/interrupt-worker-with-perf.js --prof --logfile=../salida/v8.log > ../salida/prof-gdb.txt 2>&1 < /dev/null
cd ..; tail -c 200000 salida/v8.log > salida/v8-cola.log 2>/dev/null; mv salida/v8.log salida/v8b.log . 2>/dev/null
} 2>&1 | tee salida/registro.txt

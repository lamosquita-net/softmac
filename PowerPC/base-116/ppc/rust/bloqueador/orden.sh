#!/bin/bash
# El bloqueador hecho desde GN, en el G5. Solo ejecuta los dos programas de esta carpeta, sin ventanas ni red.
# Los errores a propósito dejan informes en CrashReporter (r2_gn): son los esperados.
cd "$(dirname "$0")"; export LC_ALL=C; mkdir -p salida/r2 salida/motor salida/limpia; exec > >(tee salida/resumen.txt) 2>&1
M=0; mal() { echo "MAL: $*"; M=$((M+1)); }
igual() { if cmp -s "$1" "esperado/$2"; then echo "IGUAL a Intel: $2 ($(wc -l < "esperado/$2" | tr -d ' ') lineas)"; else mal "distinto $1"; diff "$1" "esperado/$2" | cut -c1-200 | head -10; fi; }
date; sw_vers; sysctl hw.model hw.memsize hw.ncpu; md5 r2_gn motor_gn
echo; echo "== r2_gn"; ./r2_gn entrada salida/r2 esperado 2> salida/r2.err; C=$?; [ $C = 0 ] || mal "r2_gn salida $C"; cat salida/r2.err
for f in peticiones csp ocultar nombres expresiones varios dat; do igual salida/r2/$f.txt $f.txt; done
./r2_gn complejos > salida/complejos.txt 2>&1; igual salida/complejos.txt complejos.txt
for m in url hilo medio; do ./r2_gn panico-$m > salida/panico-$m.txt 2>&1; C=$?; [ $C = 134 ] || mal "panico-$m salida $C"
  if grep -q 'SIGUE CON DATOS MALOS' salida/panico-$m.txt; then mal "panico-$m sigue"; else echo "panico-$m: se para, salida $C"; fi; done
for m in motor limpia; do echo; echo "== motor_gn ($m)"; ./motor_gn entrada salida/$m $([ $m = limpia ] && echo limpia) 2> salida/$m.err; C=$?; [ $C = 0 ] || mal "motor_gn $m salida $C"; cat salida/$m.err
  for f in peticiones csp; do igual salida/$m/$f.txt $f.txt; done; done
N=$(cat salida/*.err salida/panico-*.txt | grep -c 'malloc: \*\*\*'); [ "$N" = 0 ] || mal "quejas de malloc: $N"
date; echo "FIN $M mal"

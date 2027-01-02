#!/bin/bash
# G5-CADENA, prueba R2: el bloqueador de la 1.15.2 (Rust) unido a C++. Solo ejecuta los programas de esta carpeta, sin ventanas ni red.
# Los errores a propósito dejan informes en CrashReporter (r2 y r2-desenrolla): son los esperados.
cd "$(dirname "$0")"; export LC_ALL=C; exec > >(tee salida-lote.txt) 2>&1
date; sw_vers; sysctl hw.model hw.memsize hw.ncpu; vm_stat | head -2; uptime
for p in r2 r2-desenrolla; do echo; echo "== $p"; md5 -q $p; mkdir -p salida-$p
  ./$p entrada salida-$p esperado 2> $p.err; echo "salida=$?"; cat $p.err
  for f in peticiones csp ocultar nombres expresiones varios dat; do
    if cmp -s salida-$p/$f.txt esperado/$f.txt; then echo "IGUAL a Intel: $f ($(wc -l < esperado/$f.txt | tr -d ' ') lineas)"
    else echo "DISTINTO: $f"; diff salida-$p/$f.txt esperado/$f.txt | grep -c '^<'; diff salida-$p/$f.txt esperado/$f.txt | cut -c1-300 | head -20; fi; done
  for f in defecto adicional; do cmp salida-$p/$f.crudo.dat esperado/$f.crudo.dat && echo "IGUAL a Intel, byte a byte: $f.crudo.dat"; done
  for m in url hilo medio; do echo "-- error a proposito: panico-$m (debe dar 134)"; ./$p panico-$m > $p-$m.txt 2>&1; echo "salida=$?"; cut -c1-200 $p-$m.txt | head -40
    [ $(grep -c 'SIGUE CON DATOS MALOS' $p-$m.txt) = 0 ] && echo "se para: si" || echo "MAL: SIGUE"; done
  echo "-- lo mismo con RUST_BACKTRACE=1"; RUST_BACKTRACE=1 ./$p panico-url > $p-traza.txt 2>&1; echo "salida=$?"; cut -c1-160 $p-traza.txt | head -40
  echo "quejas de malloc: $(cat $p.err $p-*.txt | grep -c 'malloc: \*\*\*')"; done
echo; echo "== C20: complejos"; for p in r2 r2-sin-libgcc; do ./$p complejos > $p.complejos 2>&1; echo "$p salida=$?"; cmp $p.complejos esperado/complejos.txt && echo "$p: IGUAL a Intel"; done
echo "(r2-sin-libgcc es el control: se espera que falle)"; head -c 600 r2-sin-libgcc.complejos
date; echo FIN

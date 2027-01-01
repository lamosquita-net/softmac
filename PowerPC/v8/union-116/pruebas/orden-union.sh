#!/bin/bash
# d8 con la V8 de FlyWeb y la cadena definitiva: d8-970 (G5), d8-g4 (sin V8_PPC_970), d8-antes (con el que se compara).
# D="970 g4" elige cuáles en rapido y listas. d8-vigila y d8-control, para control: control-vigila.sh.
# bash orden.sh [rapido|control|tiempos|posicion|listas|largo|memoria|test262|comp]...   Sin nada: rapido y tiempos. No pregunta nada. Reanudable: lo acabado no se repite.
cd "$(dirname "$0")" || exit 1; ulimit -c 0; mkdir -p salida; D=${D:-970 g4}
plazo() { # plazo segundos orden...: la corta si se pasa
  local s=$1; shift; "$@" & local p=$!; ( sleep $s; kill -9 $p 2>/dev/null ) > /dev/null 2>&1 & local g=$!
  wait $p; local e=$?; pkill -P $g 2>/dev/null; kill $g 2>/dev/null; wait $g 2>/dev/null; return $e; }
paso() { [ -f "salida/$1.txt" ] && return 1; echo "=== $1"; return 0; }
rapido() {
  for d in $D; do [ -x d8-$d ] && paso propias-$d && { for p in d8-smoke json-claves join-separadores conversiones-exactas indices-altos typed-arrays-le atomicos-wasm asmjs-memoria; do
      for m in "" --no-opt --always-turbofan --jitless; do
        case "$m$p" in --jitlessatomicos-wasm|--jitlessasmjs-memoria) continue;; esac
        plazo 900 ./d8-$d --allow-natives-syntax $m $p.js > salida/$d-$p$m.log 2>&1
        echo "$d $p $m: estado $? $(grep -aE 'checks passed|BIEN|FALLO|bien|MAL$|fallos$' salida/$d-$p$m.log | tail -1 | cut -c1-130)"
      done; done 2>&1 | tee salida/propias.tmp; mv salida/propias.tmp salida/propias-$d.txt; }; done
  for d in $D; do [ -x d8-$d ] && paso perfilador-$d && { for o in "--prof" "--log --log-all" "--prof --prof-sampling-interval=100"; do for i in 1 2 3; do
      plazo 300 ./d8-$d $o --logfile=/dev/null perfilador.js > salida/ultimo.log 2>&1
      echo "$d $o ($i): estado $? $(grep -aoE 'performance.now: .*|Debug check failed.*|Received signal.*' salida/ultimo.log | tail -1 | cut -c1-150)"
    done; done 2>&1 | tee salida/perfilador.tmp; mv salida/perfilador.tmp salida/perfilador-$d.txt; }; done
  [ -x orden-debil-antes ] && paso orden-debil && { for i in 1 2 3; do for v in antes oficial flyweb; do echo "--- $v ($i)"; plazo 600 ./orden-debil-$v 10; echo "estado $?"; done; done 2>&1 | tee salida/orden-debil.tmp; mv salida/orden-debil.tmp salida/orden-debil.txt; }
}
control() { # d8-control tiene que pararse con VigilaCR, y d8-vigila no
  paso control && { for d in control vigila; do plazo 300 ./d8-$d --allow-natives-syntax control-vigila.js > salida/control-$d.log 2>&1; echo "$d: estado $? $(grep -aE 'VigilaCR|^ok$' salida/control-$d.log | head -1)"
    done 2>&1 | tee salida/control.tmp; mv salida/control.tmp salida/control.txt; }
}
tiempos() {
  paso tiempos && { for i in 1 2 3; do for d in antes 970 g4; do [ -x d8-$d ] || continue; for p in medir medir-typed-arrays conversion motor-extra; do
      o=; [ $p = conversion ] && o=--no-use-osr
      ./d8-$d --allow-natives-syntax $o $p.js > salida/$p-$d-$i.log 2>&1; done; done; done; date > salida/tiempos.txt; }
}
posicion() { # lo que tarda en escribirse un float según dónde caiga la pila
  for d in antes 970 g4; do [ -x d8-$d ] && paso posicion-$d && { ./d8-$d --allow-natives-syntax medir-posicion.js > salida/posicion.tmp 2>&1; mv salida/posicion.tmp salida/posicion-$d.txt; }; done
}
largo() { # sin el arreglo de join, d8-antes recorre 4.000 millones de huecos antes de fallar
  paso largo && { for d in 970 antes; do [ -x d8-$d ] || continue; t=$(date +%s); plazo 7200 ./d8-$d join-separadores.js -- largo > salida/largo-$d.log 2>&1
      echo "$d: estado $? en $(($(date +%s) - t)) s: $(tail -3 salida/largo-$d.log | tr '\n' ' ' | cut -c1-300)"; done 2>&1 | tee salida/largo.tmp; mv salida/largo.tmp salida/largo.txt; }
}
c() { (cd v8; python ../correr-lista.py ../d8-$1 ../$2.tsv ../salida/$2-$1.tsv -t $3 -j 2 $4 "$5" 2>&1 | tee -a ../salida/registro.txt); }
listas() { local d; for d in $D; do c $d mjsunit 120 -x --experimental-wasm-exnref; c $d wasm 120 -x --experimental-wasm-exnref; c $d nuevas 900; done; }
comp() { c comp nuevas 1800; c comp lista-88 900 -x --experimental-wasm-exnref; c comp mjsunit 600 -x --experimental-wasm-exnref; }
test262() { c 970 test262 180; }
memoria() {
  una() { local s=salida/$1 m=$2; shift 2; [ -f $s.txt ] && return
    ./d8-970 --expose-gc "$@" memoria-larga.js -- $m > $s.tmp 2>&1 & local p=$!; : > $s-ps.log
    while kill -0 $p 2>/dev/null; do ps -o rss= -o vsz= -p $p >> $s-ps.log; sleep 30; done
    wait $p; echo "estado=$?" >> $s.tmp; awk '{if(NR<3)a=$1; if($1>m)m=$1; if($1)u=$1} END{print "KB reales, primera, máxima y última:", a, m, u}' $s-ps.log >> $s.tmp; mv $s.tmp $s.txt; tail -4 $s.txt; }
  una memoria-normal ${MIN:-60}; una memoria-gc $((${MIN:-60} / 3 + 1)) --gc-interval=2000 --stress-compaction
}
for f in ${*:-rapido tiempos}; do $f; done
grep -al 'malloc: \*\*\*' salida/*.log salida/*.txt 2>/dev/null | sed 's/^/AVISO DE MALLOC en /'
exit 0

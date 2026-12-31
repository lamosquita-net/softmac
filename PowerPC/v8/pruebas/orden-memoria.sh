#!/bin/bash
# Prueba larga de memoria: normal, y con recolecciones forzadas a menudo. Uso: [MIN=minutos] orden-memoria.sh. Apunta la memoria real del proceso cada 30 s.
cd "$(dirname "$0")" || exit 1; ulimit -c 0; mkdir -p salida; MIN=${MIN:-60}
una() { # nombre, minutos, opciones
  local s=salida/$1 m=$2; shift 2
  ./d8 --expose-gc "$@" memoria-larga.js -- $m > $s.txt 2>&1 & local p=$!
  : > $s-ps.txt; while kill -0 $p 2>/dev/null; do ps -o rss= -o vsz= -p $p >> $s-ps.txt; sleep ${CADA:-30}; done
  wait $p; echo "estado=$?" >> $s.txt; echo "== $s"; tail -4 $s.txt; echo "memoria real en KB, primera, máxima y última:"; awk '{if(NR==2||NR==1)a=$1; if($1>m)m=$1; if($1)u=$1} END{print a, m, u}' $s-ps.txt
}
una normal $MIN
una gc-frecuente $((MIN / 3 + 1)) --gc-interval=2000 --stress-compaction

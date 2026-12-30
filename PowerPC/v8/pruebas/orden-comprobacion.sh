#!/bin/bash
# d8 de comprobación (todos los DCHECK): humo, las 88 pruebas que piden verificadores y, con RESTO=1, las demás de mjsunit. Reanudable.
cd "$(dirname "$0")" || exit 1; ulimit -c 0; mkdir -p salida
[ -f salida/humo.txt ] || { ./d8 --verify-heap d8-smoke.js > salida/humo.txt 2>&1; echo "estado=$?" >> salida/humo.txt; tail -3 salida/humo.txt; }
cd v8
python ../correr-lista.py ../d8 ../lista-88.tsv ../salida/lista-88.tsv -t 900 -j 2 2>&1 | tee -a ../salida/registro.txt; e=${PIPESTATUS[0]}
[ -z "$RESTO" ] || python ../correr-lista.py ../d8 ../lista-resto.tsv ../salida/lista-resto.tsv -t 600 -j 2 2>&1 | tee -a ../salida/registro.txt
exit $e

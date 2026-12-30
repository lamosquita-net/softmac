#!/bin/bash
# test262 (94.913 órdenes, dos a la vez), las mismas y con la misma semilla que en la 7,1. Reanudable: si se corta, se repite la misma orden y sigue donde iba.
cd "$(dirname "$0")/v8" || exit 1; ulimit -c 0; mkdir -p ../salida
python ../correr-lista.py ../d8 ../lista.tsv ../salida/g5.tsv -t 180 -j 2 2>&1 | tee -a ../salida/registro.txt
exit ${PIPESTATUS[0]}

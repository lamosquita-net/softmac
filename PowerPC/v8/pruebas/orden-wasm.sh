#!/bin/bash
# Suites oficiales de WebAssembly (especificación y API de JavaScript), dos a la vez. Reanudable: si se corta, se repite la misma orden y sigue donde iba.
cd "$(dirname "$0")/v8" || exit 1
ulimit -c 0; mkdir -p ../salida
python ../correr-lista.py ../d8 ../lista.tsv ../salida/wasm.tsv -t 120 -j 2 2>&1 | tee -a ../salida/registro.txt
exit ${PIPESTATUS[0]}

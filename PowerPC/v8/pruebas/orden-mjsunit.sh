#!/bin/bash
# d8 con el arreglo de los bool: medidas, JSON con trazas, mjsunit entero (dos a la vez) y las tres pruebas lentas con más plazo. Reanudable.
cd "$(dirname "$0")" || exit 1; ulimit -c 0; mkdir -p salida
if [ ! -f salida/json-traza.txt ]; then
  ./d8 -e 'class A{}; print(Array.from.call(A,[1]) instanceof A, Array.of.call(A,1) instanceof A)' > salida/arreglo.txt 2>&1
  for i in 1 2 3; do ./d8 medir.js > salida/medir-$i.txt 2>&1; ./d8 motor-extra.js > salida/extra-$i.txt 2>&1; done
  ./d8 --trace-opt --trace-deopt --trace-gc motor-extra.js > salida/json-traza.txt 2>&1
fi
cd v8
python ../correr-lista.py ../d8 ../lista.tsv ../salida/mjsunit.tsv -t 120 -j 2 2>&1 | tee -a ../salida/registro.txt; e=${PIPESTATUS[0]}
python ../correr-lista.py ../d8 ../lentas.tsv ../salida/lentas.tsv -t 900 -j 1 2>&1 | tee -a ../salida/registro.txt
exit $e

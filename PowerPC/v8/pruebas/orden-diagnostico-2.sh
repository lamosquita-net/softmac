#!/bin/bash
# Coste de pasar de double a entero en el código que genera TurboFan. Unos 20 segundos.
cd "$(dirname "$0")" || exit 1; mkdir -p salida
for i in 1 2 3; do ./d8 --allow-natives-syntax --trace-deopt conversion.js > salida/conversion-$i.txt 2>&1; e=$?; done; exit $e

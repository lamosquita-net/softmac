#!/bin/bash
# compara.sh imagen servidor1 servidor2 [vueltas]    Velocidad de dos versiones nuestras sobre la misma imagen propia, alternadas. Borra solo lo que crea.
. "$(dirname "$0")/montar.sh"; libre "$1"; export FV_RAPIDO=1 MB=${MB:-600}; P=$(cd "$(dirname "$0")" && pwd)
for v in $(seq ${4:-3}); do for b in "$2" "$3"; do export FLY=$b; X=vel-$$-$RANDOM; echo "== $b"; montar "$1" -w || exit 1; python3 -I "$P/velusb.py" escribir "$MP/$X"; desmontar >/dev/null; montar "$1" -w || exit 1; python3 -I "$P/velusb.py" leer "$MP/$X"; rm -r "$MP/$X"; desmontar | grep -v "cierre: 0\|NFS\|µs"; done; done

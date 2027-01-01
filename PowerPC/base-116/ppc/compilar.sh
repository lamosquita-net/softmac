#!/bin/bash
# Compila para PowerPC en la 7,1 lo que ya preparó gn.sh. Uso: compilar.sh <src> <out> <registro> <objetivo>... (admite -k 0)
# No arranca con otra compilación en marcha ni con menos de 300 GiB libres. Para si baja de ahí o si out/ pasa de 40 GB.
set -eu
S=$(cd "$1" && pwd); O=$2; REG=$(cd "$(dirname "$3")" && pwd)/$(basename "$3"); shift 3
MIN=300; TOPE=40
export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}
export PATH="$S/buildtools/mac:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin" PYTHONDONTWRITEBYTECODE=1
BC=$S/brave; export PYTHONPATH="$BC/chromium_src/python_modules:$BC/script:$S/tools/grit/grit/extern:$BC/vendor/requests:$S/build:$S/third_party/depot_tools"
libre() { df -g "$S" | awk 'NR==2{print $4}'; }
usado() { du -sk "$S/out" | awk '{print int($1/1000/1000*1.024)}'; }
OTRA=$(pgrep -lf '^([^ ]*/)?(ninja|siso|cmake|make) ' | cut -c1-120 || true)
[ -z "$OTRA" ] || { echo "Hay otra compilación: $OTRA"; exit 3; }
[ "$(libre)" -ge $MIN ] || { echo "Solo $(libre) GiB libres"; exit 4; }
cd "$S"; date; echo "libres $(libre) GiB, out $(usado) GB"
nice -n 19 ninja -C "out/$O" -j "${J:-24}" "$@" > "$REG" 2>&1 & N=$!
while kill -0 $N 2>/dev/null; do
  sleep 20
  L=$(libre); U=$(usado)
  if [ "$L" -lt $MIN ] || [ "$U" -gt $TOPE ]; then echo "PARO: libres $L GiB, out $U GB"; kill -INT $N; wait $N || true; exit 5; fi
done
C=0; wait $N || C=$?
date; echo "código $C, libres $(libre) GiB, out $(usado) GB"; grep -c '^FAILED' "$REG" || true; tail -1 "$REG" | cut -c1-300; exit $C

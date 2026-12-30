#!/bin/bash
# about_credits.html exige la licencia de todo brave-core, también de lo que content_shell no usa y no se ha bajado.
# Pone un marcador donde falte. Uso: licencias.sh <base> <out>. ARBOL elige el árbol.
set -u
B=$1; S=$B/${ARBOL:-arbol}/src; BC=$S/brave; T=licencias.tmp
export PYTHONDONTWRITEBYTECODE=1 PYTHONPATH="$BC/chromium_src/python_modules:$BC/script:$S/tools/grit/grit/extern:$BC/vendor/requests:$S/build:$S/third_party/depot_tools"
cd "$S/out/$2"; mkdir -p $T; trap 'rm -rf "$S/out/'"$2"'/licencias.tmp"' EXIT
# Rutas que fija script/brave_license_helper.py en vez de un README.
grep -o '"/brave/[^"]*"' "$BC/script/brave_license_helper.py" | tr -d '"' | while read -r f; do
  [ -e "$S$f" ] || { mkdir -p "$(dirname "$S$f")"; echo "G5-BASE: marcador; esta pieza no se ha bajado." > "$S$f"; echo "marcador $f"; }; done
for i in $(seq 1 60); do
  python3 ../../tools/licenses/licenses.py --target-os=mac --depfile "$T/c.d" credits "$T/c.html" > "$T/log" 2>&1 && { echo "bien tras $((i-1)) marcadores"; exit 0; }
  D=$(sed -n 's/^LicenseError: Errors in \(.*\):$/\1/p' "$T/log" | tail -1); grep -q 'License file not found' "$T/log" || { tail -5 "$T/log"; exit 1; }
  L=$(sed -n 's/^License File: *//p' "$S/$D/README.chromium" 2>/dev/null | head -1); case "$L" in /*) F=$S$L ;; "") F=$S/$D/LICENSE ;; *) F=$S/$D/$L ;; esac
  [ -e "$F" ] && { echo "existe $F y aun así falla"; tail -4 "$T/log"; exit 1; }
  mkdir -p "$(dirname "$F")"; echo "G5-BASE: marcador; esta pieza no se ha bajado." > "$F"; echo "marcador ${F#$S/}"
done

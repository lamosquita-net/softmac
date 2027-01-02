#!/bin/bash
# Comprueba que aplicar.py no cambia la compilación de Intel: gn gen con los ficheros de serie y con los cambiados,
# en la misma carpeta de salida, y compara todos los .ninja. No compila. Deja el árbol como estaba.
# ARGS: otros argumentos de GN. Los de ../guiones apuntan a un Rust ajeno; sin esas dos líneas, el de Chromium, que es el de la 1.15.2 publicada.
# Uso: comprobar-intel.sh <src con la capa puesta> <src de Intel sin capa> <V8 unida sin capa> <carpeta temporal> <redirect_cc>
set -euo pipefail
AQUI=$(cd "$(dirname "$0")" && pwd); S=$1; I=$2; V=$3; T=$4; W=$5
SDK=${SDK:-$HOME/proyectos/sdk/MacOSX13.3.sdk}; O=out/PruebaIntel
export PATH="$S/buildtools/mac:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin" PYTHONDONTWRITEBYTECODE=1
BC=$S/brave; export PYTHONPATH="$BC/chromium_src/python_modules:$BC/script:$S/tools/grit/grit/extern:$BC/vendor/requests:$S/build:$S/third_party/depot_tools"
F=$(grep -oE '^cambia\("[^"]+' "$AQUI/aplicar.py" | cut -d'"' -f2 | sort -u); [ -n "$F" ]
genera() { (cd "$S" && gn gen "$O" --root-target=//content/shell:content_shell > "$T/gn-$1.txt" || { head -20 "$T/gn-$1.txt"; exit 1; }; tail -1 "$T/gn-$1.txt"
  find "$O" -name '*.ninja' -type f | sort | xargs shasum -a 256 > "$T/$1.sha"); echo "$1: $(wc -l < "$T/$1.sha") .ninja"; }
mkdir -p "$S/$O" "$T/capa"
{ cat "${ARGS:-$AQUI/../guiones/args.gn}"; echo "mac_sdk_path = \"$SDK\""; echo "cc_wrapper = \"$W\""; } > "$S/$O/args.gn"
for f in $F; do mkdir -p "$T/capa/$(dirname "$f")"; cp -p "$S/$f" "$T/capa/$f"; done
repone() { for f in $F; do cp -p "$T/capa/$f" "$S/$f"; done; }
trap repone EXIT
genera con
for f in $F; do case $f in v8/*) cp "$V/${f#v8/}" "$S/$f";; *) cp "$I/$f" "$S/$f";; esac; done
genera sin
diff "$T/sin.sha" "$T/con.sha" > "$T/difiere.txt" && echo "Intel no cambia" || { echo "CAMBIA:"; grep -c '^>' "$T/difiere.txt"; head -20 "$T/difiere.txt"; }

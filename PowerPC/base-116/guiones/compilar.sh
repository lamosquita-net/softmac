#!/bin/bash
# ARBOL elige el árbol (por defecto arbol); el envoltorio es siempre el mismo, para que un clon del árbol con su out
# recompile solo lo que cambia. Uso: compilar.sh <base> <out> [objetivo] [opciones de ninja…]. No arranca si hay otra compilación en la máquina.
set -eu
B=$1; O=$2; T=${3:-content_shell}; shift 3 2>/dev/null || shift $#
S=$B/${ARBOL:-arbol}/src; W=$B/arbol/src/out/redirect_cc/redirect_cc; R=$B/registros; mkdir -p "$R"
SDK=${SDK:-$HOME/proyectos/sdk/MacOSX13.3.sdk}
export PATH="$S/buildtools/mac:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin" PYTHONDONTWRITEBYTECODE=1
# Las mismas rutas de Python que pone brave-core (build/commands/lib/config.js); sin ellas falla todo lo de mojom.
BC=$S/brave; export PYTHONPATH="$BC/chromium_src/python_modules:$BC/script:$S/tools/grit/grit/extern:$BC/vendor/requests:$S/build:$S/third_party/depot_tools"
otra() { pgrep -lf '^([^ ]*/)?ninja ' | grep -v "$B" || true; }
[ "${SOLO_GN:-}" = 1 ] || [ -z "$(otra)" ] || { echo "Hay otra compilación: $(otra | cut -c1-120)"; exit 3; }
LIBRE=$(df -g "$B" | awk 'NR==2{print $4}'); [ "$LIBRE" -ge 320 ] || { echo "Solo $LIBRE GiB libres"; exit 4; }
cd "$S"
if [ ! -x "$W" ]; then
  gn gen out/redirect_cc --root-target=//brave/tools/redirect_cc \
    --args="import(\"//brave/tools/redirect_cc/args.gni\") enable_rust=false mac_sdk_path=\"$SDK\""
  nice -n 19 ninja -C out/redirect_cc -j 24 brave/tools/redirect_cc
fi
mkdir -p "out/$O"
{ cat "$B/guiones/args.gn"; echo "mac_sdk_path = \"$SDK\""; echo "cc_wrapper = \"$W\""; } > "out/$O/args.gn.nuevo"
cmp -s "out/$O/args.gn.nuevo" "out/$O/args.gn" || cp "out/$O/args.gn.nuevo" "out/$O/args.gn"
gn gen "out/$O" --root-target=//content/shell:content_shell
[ "${SOLO_GN:-}" = 1 ] && exit 0
date; nice -n 19 ninja -C "out/$O" -j "${J:-24}" "$@" "$T"; date

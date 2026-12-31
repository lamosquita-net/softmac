#!/bin/bash
# Prepara una prueba para el G5: el ejecutable, los ficheros que GN dice que lee y un todo.sh.
# Uso: lote.sh <src> <out> <carpeta de lotes> <nombre> <//objetivo:prueba>...     «leopard» es la prueba de la capa.
# En el G5: bash todo.sh   No borra nada y todo queda en la carpeta del lote, en salida/.
set -eu
AQUI=$(cd "$(dirname "$0")" && pwd)
S=$(cd "$1" && pwd); O=$2; L=$3; N=$4; shift 4; D=$L/$N
[ ! -e "$D" ] || { echo "ya existe $D"; exit 1; }
export PATH="$S/buildtools/mac:$PATH"; mkdir -p "$D/src/out/$O" "$D/salida"; cd "$S/out/$O"
copia() { [ -e "$1" ] || return 0; local d="$D/src/out/$O/$(dirname "$1")"; mkdir -p "$d"; cp -Rc "${1%/}" "$d/"; }
PRUEBAS=
for t in "$@"; do
  if [ "$t" = leopard ]; then copia leopard/prueba; PRUEBAS="$PRUEBAS leopard/prueba"; continue; fi
  p=${t##*:}; PRUEBAS="$PRUEBAS $p"
  gn desc . "$t" runtime_deps | grep -vE '\.py$|/testing/|/build/util/|\.vpython|^bin/' | while read -r f; do copia "$f"; done
done
cat > "$D/todo.sh" <<T
#!/bin/bash
cd "\$(dirname "\$0")" || exit 1
A=\$PWD/salida; cd src/out/$O || exit 1
sw_vers > "\$A/equipo.txt"; sysctl -n hw.model hw.ncpu hw.memsize >> "\$A/equipo.txt"
for p in $PRUEBAS; do
  n=\$(basename \$p); echo "== \$n: \$(date)"
  # En serie y sin límite corto: el G5 es más lento que los equipos para los que se midieron los plazos.
  m="--test-launcher-jobs=1 --test-launcher-timeout=180000 --ui-test-action-timeout=60000 --ui-test-action-max-timeout=120000 --test-launcher-retry-limit=0 --test-launcher-bot-mode"
  [ \$n = prueba ] && m=
  ./\$p \$m > "\$A/\$n.txt" 2>&1; echo "== \$n: estado \$?"
done 2>&1 | tee "\$A/resumen.txt"
tar czf "\$A/../resultados.tgz" -C "\$A/.." salida
T
# Fuera la información de depuración: lleva las rutas de este equipo. Solo en la copia.
find "$D/src/out/$O" -type f | while read -r f; do case $(file -b "$f") in Mach-O*) "$AQUI/herramientas/strip" -S "$f";; esac; done
! grep -raq "$(id -un)" "$D" || { echo "RUTA LOCAL en:"; grep -ral "$(id -un)" "$D" | head; }
COPYFILE_DISABLE=1 tar czf "$D.tgz" -C "$L" "$N"; ls -la "$D.tgz"; shasum -a 256 "$D.tgz"

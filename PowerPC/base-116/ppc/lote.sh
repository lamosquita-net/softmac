#!/bin/bash
# Prepara una prueba para el G5: el ejecutable, los ficheros que GN dice que lee y un todo.sh.
# Uso: lote.sh <src> <out> <carpeta de lotes> <nombre> <//objetivo:prueba>...     «leopard» es la prueba de la capa.
# TROZOS=n parte cada prueba en n; FILTRO=… va a --gtest_filter; LISTA=fichero, a --test-launcher-filter-file; OPCIONES=…, tal cual.
# FECHA=segundos desde 1970: las pruebas creen que es ese día (herramientas/fecha-falsa.c). EJECUTABLE=fichero cambia el de la prueba (net-fecha.sh).
# DATOS=<src de otro Chromium>: de ahí salen los ficheros de prueba que no trae el código de la 116. Pueden ser de otra versión.
# EXCLUYE=expresión regular: lo que GN dice que se lee y no hace falta llevar.
# En el G5: bash todo.sh           todo
#           bash todo.sh 3 7       solo los trozos del 3 al 7 (desde el 1): las pruebas se reparten al azar entre trozos
#           bash todo.sh repesca   otra vez lo que no salió bien, cada prueba en su proceso
# No borra nada y todo queda en la carpeta del lote, en salida/.
set -eu
AQUI=$(cd "$(dirname "$0")" && pwd); G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}
S=$(cd "$1" && pwd); O=$2; L=$(cd "$3" && pwd); N=$4; shift 4; D=$L/$N
[ ! -e "$D" ] || { echo "ya existe $D"; exit 1; }
export PATH="$S/buildtools/mac:$PATH"; mkdir -p "$D/src/out/$O" "$D/salida"; cd "$S/out/$O"
copia() {
  local d="$D/src/out/$O/$(dirname "$1")" de=$1
  case $1 in ../../*) [ -z "${DATOS:-}" ] || [ -n "$(find "$1" -type f 2>/dev/null | head -1)" ] || { de="$DATOS/${1#../../}"; [ ! -e "$de" ] || echo "de $DATOS: ${1#../../}"; };; esac
  [ -e "$de" ] || return 0; mkdir -p "$d"
  # content/test/data: aquí solo hay unos pocos ficheros; el resto, de DATOS, y los de aquí encima. gpu (708 MB) no la lee ninguna prueba de unidad.
  if [ "$1" = ../../content/test/data/ ] && [ -n "${DATOS:-}" ]; then
    rsync -a --exclude=/gpu --exclude=/accessibility "$DATOS/content/test/data/" "$d/data/"; echo "de $DATOS: content/test/data, sin gpu ni accessibility"
    [ -z "${DATOS_CONTENT:-}" ] || cp -Rc "$DATOS_CONTENT/" "$d/data/"   # los de la 116: ver datos-content.sh
  fi
  cp -Rc "${de%/}" "$d/"
}
PRUEBAS=
for t in "$@"; do
  if [ "$t" = leopard ]; then
    copia leopard/prueba; copia prueba-cxx; copia Libraries/libtest_trace_processor.dylib; PRUEBAS="$PRUEBAS leopard/prueba prueba-cxx"; continue
  fi
  p=${t##*:}; PRUEBAS="$PRUEBAS $p"
  gn desc . "$t" runtime_deps | grep -vE '\.py$|^(\.\./)+testing/|/build/util/|\.vpython|^bin/|goldctl' | grep -vE "${EXCLUYE:-^$}" | sort -u | while read -r f; do copia "$f"; done
done
[ -z "${EJECUTABLE:-}" ] || { [ $# = 1 ]; cp "$EJECUTABLE" "$D/src/out/$O/$p"; }
[ -z "${LISTA:-}" ] || cp "$LISTA" "$D/lista.txt"
if [ -n "${FECHA:-}" ]; then
  "$G5/cadena/bin/powerpc-apple-darwin9-gcc" -O2 -dynamiclib -isysroot "$G5/sdk/MacOSX10.5.sdk" -mmacosx-version-min=10.5 \
    -install_name fecha-falsa.dylib "$AQUI/herramientas/fecha-falsa.c" -o "$D/fecha-falsa.dylib"
  "$AQUI/herramientas/strip" -S "$D/fecha-falsa.dylib"
fi
cat > "$D/todo.sh" <<T
#!/bin/bash
# Se puede cortar (TERM o Control-C) y volver a lanzar: los trozos terminados no se repiten.
cd "\$(dirname "\$0")" || exit 1
RAIZ=\$PWD; A=\$RAIZ/salida; cd src/out/$O || exit 1
corta() { trap - TERM INT HUP; [ -n "\$H" ] && { kill "\$H"; wait "\$H"; } 2>/dev/null; echo "cortado: \$(date)" >> "\$A/resumen.txt"; exit 130; }
H=; trap corta TERM INT HUP
FALSA="${FECHA:+DYLD_INSERT_LIBRARIES=\$RAIZ/fecha-falsa.dylib FECHA_FALSA=$FECHA}"
di() { echo "\$*" | tee -a "\$A/resumen.txt"; }
DESDE=1; HASTA=99999; REPESCA=
case \$1 in '') ;; repesca) REPESCA=1;; *) DESDE=\$1; HASTA=\${2:-\$1};; esac
sw_vers > "\$A/equipo.txt"; sysctl -n hw.model hw.ncpu hw.memsize >> "\$A/equipo.txt"
for p in $PRUEBAS; do
  n=\$(basename \$p); T=${TROZOS:-1}; case \$n in prueba*) T=1;; esac
  if [ -n "\$REPESCA" ]; then
    # En la salida del lanzador, un fallo sale como «[  FAILED  ] nombre (n ms)» y una caída como «[3/99] nombre (CRASHED)».
    l="\$A/repesca-\$n.lista"; r="\$A/suelto-\$n"; [ -e "\$r.fin" ] && continue
    cat "\$A/\$n"-[0-9]*.txt | sed -nE -e 's/^\[  FAILED  \] ([A-Za-z0-9_.\/]+)(, where .*)? \([0-9]+ ms\)\$/\1/p' -e 's/^\[[0-9]+\/[0-9]+\] ([A-Za-z0-9_.\/]+) \([A-Z].*\)\$/\1/p' | sort -u > "\$l"
    di "== \$n, repesca de \$(wc -l < "\$l"): \$(date)"; [ -s "\$l" ] || continue
    env \$FALSA ./\$p --test-launcher-filter-file="\$l" --test-launcher-batch-limit=1 --test-launcher-jobs=1 --test-launcher-timeout=180000 --ui-test-action-timeout=60000 --ui-test-action-max-timeout=120000 --test-launcher-retry-limit=0 --test-launcher-bot-mode ${OPCIONES:-} > "\$r.txt" 2>&1 & H=\$!
    wait \$H; e=\$?; H=; echo \$e > "\$r.fin"; di "== \$n, repesca: estado \$e, \$(date)"; continue
  fi
  for ((i = DESDE - 1; i < T && i < HASTA; i++)); do
    r="\$A/\$n-\$i"; [ -e "\$r.fin" ] && continue
    # En serie y sin límite corto: el G5 es más lento que los equipos para los que se midieron los plazos.
    m="--test-launcher-total-shards=\$T --test-launcher-shard-index=\$i --test-launcher-jobs=1 --test-launcher-timeout=180000 --ui-test-action-timeout=60000 --ui-test-action-max-timeout=120000 --test-launcher-retry-limit=0 --test-launcher-bot-mode ${FILTRO:+--gtest_filter=$FILTRO} ${LISTA:+--test-launcher-filter-file=../../../lista.txt} ${OPCIONES:-}"
    case \$n in prueba*) m=;; esac
    di "== \$n, trozo \$((i + 1)) de \$T: \$(date)"
    env \$FALSA ./\$p \$m > "\$r.txt" 2>&1 & H=\$!
    wait \$H; e=\$?; H=
    echo \$e > "\$r.fin"; di "== \$n, trozo \$((i + 1)) de \$T: estado \$e, \$(date)"
    tar czf "\$A/../resultados.tgz" -C "\$A/.." salida
  done
done
di "terminado: \$(date)"; tar czf "\$A/../resultados.tgz" -C "\$A/.." salida
T
# Una imagen con símbolos débiles a la vista se mezcla con el libstdc++ del sistema: ver herramientas/clang.
find "$D/src/out/$O" -type f | while read -r f; do case $(file -b "$f") in Mach-O*)
  if "$G5/cadena/bin/powerpc-apple-darwin9-otool" -hv "$f" | grep -q WEAK_DEFINES; then echo "EXPORTA SÍMBOLOS DÉBILES: $f"; fi;; esac; done
# Fuera la información de depuración: lleva las rutas de este equipo. Solo en la copia.
find "$D/src/out/$O" -type f | while read -r f; do case $(file -b "$f") in Mach-O*) "$AQUI/herramientas/strip" -S "$f";; esac; done
! grep -raq "$(id -un)" "$D" || { echo "RUTA LOCAL en:"; grep -ral "$(id -un)" "$D" | head; }
COPYFILE_DISABLE=1 tar czf "$D.tgz" -C "$L" "$N"; ls -la "$D.tgz"; shasum -a 256 "$D.tgz"

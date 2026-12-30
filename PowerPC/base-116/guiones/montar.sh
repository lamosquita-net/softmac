#!/bin/bash
# Monta el árbol de FlyWeb 1.15.2 (Chromium 116.0.5845.188 sin historial) para compilar content_shell en Intel.
# Uso: montar.sh <base>   con <base>/bajadas (paquete y herr/), <base>/brave (brave-core), <base>/v8/<131|136>.
# Pasos sueltos: montar.sh <base> abrir|herramientas|v8 <131|136>|parches|parches-v8|suplemento|union
# Orden desde cero: «todo», completar-lite.sh, «suplemento»; para la 13.6, después
#   ARBOL=arbol136 RAMA=<brave-core con la unión> montar.sh <base> v8 136; … parches-v8; … union
# ARBOL elige el árbol (por defecto arbol).
set -eu
B=$1; PASO=${2:-todo}; NV=${3:-131}
S=$B/${ARBOL:-arbol}/src
BR=${RAMA:-$S/brave}
R=$B/registros; mkdir -p "$R"
# git apply fuera de un repositorio: que no encuentre ninguno hacia arriba.
export GIT_CEILING_DIRECTORIES=$B

abrir() {
  [ -e "$S" ] && { echo "ya existe $S"; return; }
  mkdir -p "$B/arbol/tmp"
  tar -xJf "$B/bajadas/chromium-116.0.5845.188-lite.tar.xz" -C "$B/arbol/tmp" --strip-components 1
  mv "$B/arbol/tmp" "$S"
  mv "$S/v8" "$B/v8/116-del-paquete"
}

herramientas() {
  H=$B/bajadas/herr; C=$S/third_party/llvm-build/Release+Asserts
  mkdir -p "$C" "$S/buildtools/mac" "$S/third_party/node/mac"
  tar -xJf "$H/clang.tar.xz" -C "$C"; tar -xJf "$H/llvmobjdump.tar.xz" -C "$C"
  echo "llvmorg-17-init-12166-g7586aeab-3" > "$C/cr_build_revision"
  unzip -qo "$H/gn.zip" gn -d "$S/buildtools/mac"; chmod +x "$S/buildtools/mac/gn"
  tar -xzf "$H/node.tar.gz" -C "$S/third_party/node/mac"
  rm -rf "$S/third_party/node/node_modules"; tar -xzf "$H/node_modules.tar.gz" -C "$S/third_party/node"
  D=$S/third_party/devtools-frontend/src/third_party/esbuild; mkdir -p "$D"
  unzip -qo "$H/esbuild.zip" -d "$D"; find "$D" -name esbuild -type f -exec chmod +x {} +
}

# Aplica <carpeta de parches>/*.patch en <destino>, uno a uno; lo que no entra queda en el registro.
aplicar() {
  local P=$1 D=$2 L=$3 ok=0 mal=0 f
  : > "$R/$L"
  [ -d "$D" ] || { echo "$D no está en el paquete: $(ls "$P"/*.patch | wc -l) parches sin aplicar" | tee -a "$R/$L"; return; }
  cd "$D"
  for f in "$P"/*.patch; do
    if git apply --ignore-space-change --ignore-whitespace "$f" 2>"$R/err"; then ok=$((ok+1))
    else mal=$((mal+1)); echo "NO ${f##*/}: $(head -1 "$R/err")" >> "$R/$L"; fi
  done
  echo "$D: $ok bien, $mal no" | tee -a "$R/$L"
}

parches() {
  # brave-core va dentro de src de verdad (gn y redirect_cc usan rutas relativas); fuera queda un enlace.
  [ -L "$B/brave" ] || { mv "$B/brave" "$S/brave"; ln -s arbol/src/brave "$B/brave"; }
  aplicar "$B/brave/patches" "$S" parches-src.txt
  local d
  (cd "$B/brave/patches" && find . -mindepth 2 -name '*.patch' -exec dirname {} \; | sort -u | grep -v '^./v8$') |
  while read -r d; do aplicar "$B/brave/patches/${d#./}" "$S/${d#./}" "parches-$(echo "${d#./}" | tr / -).txt"; done
}

# V8: clon de APFS de la limpia; no duplica bloques.
v8() {
  rm -rf "$S/v8"; cp -cR "$B/v8/$NV" "$S/v8"; rm -rf "$S/v8/.git"
}

dep_fast_float() {
  local REV D=$S/third_party/fast_float/src
  REV=$(grep -v '^#' "$BR/FlyWeb/fast_float-revision" | awk 'NF{print $1; exit}')
  [ -d "$B/v8/fast_float-$REV" ] || { git init -q "$B/v8/fast_float-$REV"
    git -C "$B/v8/fast_float-$REV" fetch -q --depth 1 https://chromium.googlesource.com/external/github.com/fastfloat/fast_float.git "$REV"
    git -C "$B/v8/fast_float-$REV" checkout -q --detach FETCH_HEAD; }
  mkdir -p "$(dirname "$D")"; rm -rf "$D"; cp -cR "$B/v8/fast_float-$REV" "$D"; rm -rf "$D/.git"
  echo "fast_float $REV"
}

# V8 13.6 sobre el árbol de la 1.15.2: simdutf, la tabla del §6.0 y, con PROPIO=1, lo que solo necesita la 116.
union() {
  local G; G=$(cd "$(dirname "$0")" && pwd)
  mkdir -p "$B/ref/simdutf"; cp "$BR"/patches/third_party-simdutf-*.patch "$B/ref/simdutf/"
  [ -e "$S/third_party/simdutf/simdutf.h" ] || aplicar "$B/ref/simdutf" "$S" parches-simdutf.txt
  if [ "${PROPIO:-0}" = 1 ]; then python3 "$G/union-136-propio-116.py" "$S" "$S"
  else python3 "$G/union-136.py" "$S" "$S"; fi
}

case $PASO in
  abrir) abrir ;;
  herramientas) herramientas ;;
  v8) v8; dep_fast_float ;;
  parches) parches ;;
  parches-v8) aplicar "$BR/patches/v8" "$S/v8" "parches-v8-$NV.txt" ;;
  suplemento) tar -xzf "$B/bajadas/suplemento-116.tar.gz" -C "$S"; echo "G5-BASE: marcador" > "$S/brave/components/brave_new_tab_ui/data/LICENSE" ;;
  union) union ;;
  todo) abrir; herramientas; parches; v8; dep_fast_float; aplicar "$B/brave/patches/v8" "$S/v8" parches-v8.txt ;;
esac
du -sh "$S" 2>/dev/null; df -g "$B" | awk 'NR==2{print $4" GiB libres"}'

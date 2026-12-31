#!/bin/bash
# Junta los parches de PowerPC con la V8 13.6.233.10 de FlyWeb, desde un árbol limpio. Solo fuentes: no compila nada.
# Uso: montar.sh <destino nuevo>
#   <destino>/v8           la V8 de FlyWeb con todo encima (y el arnés de CMake del port al lado)
#   <destino>/third_party  el abseil de Chromium 116 con los tres parches que le tocan
# D8=1 añade a <destino>/v8/third_party las bibliotecas de la V8 de Node, que es lo que pide el arnés para un d8 suelto.
# Entradas (se cambian por variable): V8 limpia, brave-core con patches/v8, abseil de la 116, serie del port y V8 de Node.
set -euo pipefail
AQUI=$(cd "$(dirname "$0")" && pwd); PPC=$AQUI/../..
T=${T:-/Users/titin/proyectos/softmac/temp}
V8=${V8:-$T/g5-base/v8/136}
BRAVE=${BRAVE:-$T/g5-base/brave136}
# La rama local/g5-base-136-v8 no está subida: G5-BASE la guarda en un bundle (PowerPC/base-116/README.md, «Repetirlo»).
ABSEIL=${ABSEIL:-$T/g5-base/arbol136/src/third_party/abseil-cpp}
PORT=${PORT:-$T/g5-v8/ports/lang/v8-13.6/files}
NODE=${NODE:-$T/g5-v8/node/deps/v8}
S=${1:?falta el destino}; [ ! -e "$S" ] || { echo "ya existe $S"; exit 1; }
mkdir -p "$S/third_party"; S=$(cd "$S" && pwd); REG=$S/registro.txt
# git apply no usa aproximación; que no encuentre un repositorio hacia arriba y que hable en inglés para contar desplazamientos.
export GIT_CEILING_DIRECTORIES=/ LC_ALL=C LANGUAGE=C

[ "$(git -C "$V8" rev-parse HEAD)" = 5297e56d91816747d539abca52b578e5832135f0 ] || { echo "la V8 no es la 13.6.233.10"; exit 1; }
[ -z "$(git -C "$V8" status --porcelain)" ] || { echo "la V8 de partida no está limpia"; exit 1; }
cp -Rc "$V8" "$S/v8"; rm -rf "$S/v8/.git"
cp -Rc "$ABSEIL" "$S/third_party/abseil-cpp"
# Huella de las entradas: con las mismas, el resultado tiene que ser el mismo.
huella() { cat "$@" | shasum -a 256 | cut -c1-16; }
echo "entradas: flyweb $(huella "$BRAVE"/patches/v8/*.patch) port $(huella "$PORT"/0*.patch) propios $(huella "$PPC"/v8/parches/*.patch) union $(huella "$AQUI"/parches/*.patch)" | tee "$REG"

N=0
pon() { # pon <carpeta relativa> <niveles> <parche>
  local sal d; sal=$(cd "$S/$1" && git apply -v -p"$2" "$3" 2>&1) || { echo "NO ENTRA $3"; echo "$sal" | grep -v '^Checking\|^Applied'; exit 1; }
  # git apply calla y sale bien si se salta el parche entero: que haya tocado algo.
  echo "$sal" | grep -q '^Applied patch' || { echo "NO TOCA NADA $3"; exit 1; }
  d=$(echo "$sal" | grep -c 'offset' || true); N=$((N+1)); echo "$(basename "$3") desplazados=$d" >> "$REG"
}
fase() { echo "$1: $N parches"; echo "== $1: $N" >> "$REG"; N=0; }

# Traen ya dentro los de base-116/parches/v8-union-136.patch.
for p in "$BRAVE"/patches/v8/*.patch; do pon v8 1 "$p"; done
fase "FlyWeb"
for p in "$PORT"/0*.patch; do
  case $(basename "$p") in
    0001-*|0002-*) pon third_party 3 "$p" ;;           # solo abseil, que en Chromium está fuera de V8
    0003-*) pon . 1 "$AQUI"/parches/abseil-116-0003-*.patch ;;  # no entra en el de la 116: va rehecho
    *) pon . 1 "$p" ;;
  esac
done; fase "Port de PowerPC"
for p in "$PPC"/v8/parches/*.patch; do pon . 1 "$p"; done; fase "Nuestros de PowerPC"
for p in "$AQUI"/parches/{json,ppc,seguridad}-*.patch; do pon . 1 "$p"; done; fase "Retoques de la unión"

suma() { (cd "$S" && find "$@" -type f -print0 | LC_ALL=C sort -z | xargs -0 shasum -a 256 | shasum -a 256 | cut -d' ' -f1); }
echo "resultado: v8 $(suma v8) abseil $(suma third_party/abseil-cpp)" | tee -a "$REG"

if [ "${D8:-0}" = 1 ]; then
  # Van las de Node, y no las de la 116, porque la 13.6 pide versiones más nuevas y son las del d8 que ya funciona en el G5.
  for d in abseil-cpp simdutf zlib jinja2 markupsafe ittapi; do cp -Rc "$NODE/third_party/$d" "$S/v8/third_party/$d"; done
  for d in fast_float googletest highway fp16; do cp -Rc "$NODE/third_party/$d/src" "$S/v8/third_party/$d/src"; done
  # Brave mete aquí código suyo desde chromium_src, que un d8 suelto no tiene.
  echo 'set_source_files_properties(v8/src/codegen/compiler.cc PROPERTIES COMPILE_DEFINITIONS "BRAVE_COMPILER_GET_FUNCTION_FROM_EVAL=")' >> "$S/CMakeLists.txt"
  for p in "$PORT"/000[123]-*.patch; do pon . 1 "$p"; done; fase "Abseil de Node, para d8"
  echo "resultado con D8=1: $(suma v8)" | tee -a "$REG"
fi

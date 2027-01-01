#!/bin/bash
# Orden de ~unique_ptr, list::clear y function = nullptr. Uso: compilar.sh carpeta. G5: la cadena; ANTES: otra sin el cambio, para el control. En la 7,1, el propio
# compilador decide ~unique_ptr (constexpr); en carpeta/lote deja los programas del G5, que deciden los tres y dicen qué se ve con los demás tipos.
set -euo pipefail
P=$(cd "$(dirname "$0")" && pwd); S=${1:?carpeta del lote}; export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}; mkdir -p "$S/lote" "$S/obra"; O=$S/obra
fijos=(-ffixed-cr2 -ffixed-cr3 -ffixed-cr4); printf '_main\n' > "$O/exporta.txt"
gcc() { local c=$1; shift; "$c/cadena/bin/powerpc-apple-darwin9-g++" -mmacosx-version-min=10.5 "${fijos[@]}" "$@"; }
haz() { # cadena prefijo
  local f=(-nodefaultrpaths -static-libstdc++ -static-libgcc "-Wl,-exported_symbols_list,$O/exporta.txt")
  gcc "$1" -O2 -std=c++20 -c "$P/orden.cc" -o "$O/$2gcc.o"; G5=$1 "$P/../../ppc-clang++" -O2 -std=c++20 -c "$P/orden.cc" -o "$O/$2clang.o"
  for x in gcc clang; do gcc "$1" "${f[@]}" "$O/$2$x.o" -o "$S/lote/$2orden-$x"; "$1/cadena/bin/powerpc-apple-darwin9-strip" -S "$S/lote/$2orden-$x"; done
  gcc "$1" -std=c++26 -fsyntax-only "$P/fijo.cc" 2> "$O/$2fijo.txt"
}
for n in 11 14 17 20 23; do for d in "" -D_GLIBCXX_DEBUG; do gcc "$G5" -std=c++$n $d -O1 -c "$P/solo-mover.cc" -o "$O/solo.o"; "$P/../../ppc-clang++" -std=c++$n $d -O1 -c "$P/solo-mover.cc" -o "$O/solo.o"; done; done
echo "BIEN  unique_ptr, list y function, de C++11 a C++23"
haz "$G5" ""; echo "BIEN  ~unique_ptr pone el cero antes de borrar, con objeto y con tabla"
if [ -n "${ANTES:-}" ]; then if haz "$ANTES" antes-; then echo "FALLO: el control no falla"; exit 1; else grep -q 'static assertion' "$O/antes-fijo.txt" && echo "el control falla, como debe"; fi; fi
if LC_ALL=C grep -a -r -l "$HOME" "$S/lote"; then echo "FALLO: rutas de esta máquina"; exit 1; fi
echo "LOTE BIEN"

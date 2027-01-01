#!/bin/bash
# Números complejos entre clang y GCC. Uso: compilar.sh carpeta. G5: la cadena; CLANG: el clang a probar (por defecto, el suyo);
# ANTES: un clang sin el arreglo, para el control, que tiene que fallar. En la 7,1 compara el sitio de cada byte (sitios.py) y deja en
# carpeta/lote los programas del G5: cada uno dice BIEN o MAL.
set -euo pipefail
P=$(cd "$(dirname "$0")" && pwd); S=${1:?carpeta del lote}; export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}; C=$G5/cadena
CLANG=${CLANG:-$C/llvm/bin/clang}; T=$C/bin/powerpc-apple-darwin9; O=$S/obra; mkdir -p "$S/lote" "$O"; I=$(echo "$C"/powerpc-apple-darwin9/include/c++/*)
g=(-mmacosx-version-min=10.5 -ffixed-cr2 -ffixed-cr3 -ffixed-cr4 -w -O2); k=(-arch ppc7400 -mmacosx-version-min=10.5 -isysroot "$G5/sdk/MacOSX10.5.sdk" -w -O2)
sitio=(-mno-altivec -mdynamic-no-pic -fno-common -S)
python3 -I "$P/sitios.py" genera > "$O/sitios.c"; "$T-gcc" "${g[@]}" "${sitio[@]}" "$O/sitios.c" -o "$O/gcc.s"
python3 -I "$P/cruce.py" "$O"; "$T-gcc" "${g[@]}" -DL=gcc -c "$O/lado.c" -o "$O/lado-gcc.o"; "$T-gcc" "${g[@]}" -O1 -c "$O/principal.c" -o "$O/principal.o"
printf '_main\n' > "$O/exporta.txt"; fin=(-nodefaultrpaths -static-libgcc "-Wl,-exported_symbols_list,$O/exporta.txt")
haz() { # clang prefijo
  "$1" "${k[@]}" "${sitio[@]}" "$O/sitios.c" -o "$O/$2clang.s"
  "$1" "${k[@]}" -DL=clang -c "$O/lado.c" -o "$O/$2lado.o"; "$T-gcc" "${fin[@]}" "$O/principal.o" "$O/lado-gcc.o" "$O/$2lado.o" -o "$S/lote/$2cruce"
  "$1" --driver-mode=g++ "${k[@]}" -std=gnu++20 -nostdinc++ -isystem "$I" -isystem "$I/powerpc-apple-darwin9" -c "$P/sistema.cc" -o "$O/$2sistema.o"
  "$T-g++" "${fin[@]}" -static-libstdc++ "$O/$2sistema.o" -o "$S/lote/$2sistema"; "$T-strip" -S "$S/lote/$2cruce" "$S/lote/$2sistema"
  python3 -I "$P/sitios.py" compara "$O/gcc.s" "$O/$2clang.s"
}
haz "$CLANG" ""
"$T-g++" "${g[@]}" -std=gnu++20 "${fin[@]}" -static-libstdc++ "$P/sistema.cc" -o "$S/lote/sistema-gcc"; "$T-strip" -S "$S/lote/sistema-gcc"
if [ -n "${ANTES:-}" ]; then if haz "$ANTES" antes-; then echo "FALLO: el control no falla"; exit 1; else echo "el control falla, como debe"; fi; fi
if LC_ALL=C grep -a -r -l "$HOME" "$S/lote"; then echo "FALLO: rutas de esta máquina"; exit 1; fi
echo "LOTE BIEN"

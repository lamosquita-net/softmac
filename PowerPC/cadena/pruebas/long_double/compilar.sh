#!/bin/bash
# Funciones con long double en clang. Uso: compilar.sh carpeta. G5: la cadena; CLANG: el clang a probar (por defecto, el suyo); ANTES: un clang
# sin el arreglo, para el control. En la 7,1 mira que nada pida la variante de 64 bits (sin $LDBL128); en carpeta/lote, los programas del G5.
set -euo pipefail
P=$(cd "$(dirname "$0")" && pwd); S=${1:?carpeta del lote}; export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}; C=$G5/cadena
CLANG=${CLANG:-$C/llvm/bin/clang}; T=$C/bin/powerpc-apple-darwin9; O=$S/obra; mkdir -p "$S/lote" "$O"; I=$(echo "$C"/powerpc-apple-darwin9/include/c++/*)
g=(-mmacosx-version-min=10.5 -ffixed-cr2 -ffixed-cr3 -ffixed-cr4 -O2 -std=gnu++20 -I"$O"); k=(--driver-mode=g++ -arch ppc7400 -mmacosx-version-min=10.5 -isysroot "$G5/sdk/MacOSX10.5.sdk" -std=gnu++20 "-ffile-prefix-map=$G5=." -nostdinc++ -isystem "$I" -isystem "$I/powerpc-apple-darwin9")
# Las que tienen dos variantes, sacadas del propio sistema.
"$T-nm" -arch ppc "$G5"/sdk/MacOSX10.5.sdk/usr/lib/{libSystem.B,system/libmathCommon.A}.dylib 2>/dev/null | grep -o '_[A-Za-z_0-9]*\$LDBL128' | sed 's/\$LDBL128//' | sort -u > "$O/dobles.txt"; [ "$(wc -l < "$O/dobles.txt")" -gt 100 ]
/usr/bin/clang++ -w -std=c++20 -DREFERENCIA -DLADO=de_gcc "$P/lado.cc" -o "$O/intel"; "$O/intel" > "$O/referencia.h"
"$T-g++" "${g[@]}" -DLADO=de_gcc -c "$P/lado.cc" -o "$O/gcc.o"; "$T-g++" "${g[@]}" -c "$P/principal.cc" -o "$O/principal.o"; printf '_main\n' > "$O/exporta.txt"
sueltas() { "$T-nm" -u "$@" | awk 'NF {print $NF}' | sort -u | grep -Fxf "$O/dobles.txt" | tr '\n' ' ' || true; }
haz() { # clang prefijo
  "$1" "${k[@]}" -O2 -DLADO=de_clang -c "$P/lado.cc" -o "$O/$2k.o"; "$1" "${k[@]}" -O2 -fmath-errno -DLADO=de_clang_errno -c "$P/lado.cc" -o "$O/$2ke.o"; "$1" "${k[@]}" -O0 -DLADO=de_clang_O0 -c "$P/lado.cc" -o "$O/$2k0.o"
  "$T-g++" -nodefaultrpaths -static-libgcc -static-libstdc++ "-Wl,-exported_symbols_list,$O/exporta.txt" "$O/principal.o" "$O/gcc.o" "$O/$2"{k,ke,k0}.o -o "$S/lote/$2larga"; "$T-strip" -S "$S/lote/$2larga"
}
mira() { local s; s=$(sueltas "$O/$1"{k,ke,k0}.o); [ -z "$s" ] || { echo "MAL   piden la de 64 bits: $s"; return 1; }; echo "BIEN  clang pide siempre la de 128 bits"
}
[ -z "$(sueltas "$O/gcc.o")" ] || { echo "FALLO: GCC pide la de 64 bits: $(sueltas "$O/gcc.o")"; exit 1; }
haz "$CLANG" ""; mira ""
if [ -n "${ANTES:-}" ]; then haz "$ANTES" antes-; if mira antes-; then echo "FALLO: el control no falla"; exit 1; else echo "el control falla, como debe"; fi; fi
if LC_ALL=C grep -a -r -l "$HOME" "$S/lote"; then echo "FALLO: rutas de esta máquina"; exit 1; fi
echo "LOTE BIEN"

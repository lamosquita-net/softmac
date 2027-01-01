#!/bin/bash
# «bool» de 1 byte: programa que mezcla GCC y clang, y comprobación de que el enlace falla si una pieza va con 4. Deja el programa en $1.
set -uo pipefail
P=$(cd "$(dirname "$0")" && pwd); S=${1:?carpeta de salida}; export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}; C=$G5/cadena; T=$C/bin/powerpc-apple-darwin9; O=$G5/obra/bool; mkdir -p "$S" "$O"; mal=0
g() { "$T-g++" -mmacosx-version-min=10.5 -ffixed-cr2 -ffixed-cr3 -ffixed-cr4 -O2 -std=c++20 "$@"; }; k() { "$P/../../ppc-clang++" -O2 -std=c++20 "$@"; }
printf '_main\n' > "$O/exporta.txt"; FIN=(-nodefaultrpaths -static-libstdc++ -static-libgcc "-Wl,-exported_symbols_list,$O/exporta.txt" -Wl,-dead_strip -framework ApplicationServices)
for c in g k; do "$c" -c "$P/main.cc" -o "$O/main-$c.o"; done
g -DLADO_MIO=de_gcc -c "$P/lado.cc" -o "$O/g.o"; k -DLADO_MIO=de_clang -c "$P/lado.cc" -o "$O/k.o"
for c in g k; do n=bool-$([ $c = g ] && echo gcc || echo clang); g -o "$S/$n" "$O/main-$c.o" "$O/g.o" "$O/k.o" "${FIN[@]}" && "$T-strip" -S "$S/$n" || mal=1; done
g -mno-one-byte-bool -DLADO_MIO=de_gcc -c "$P/lado.cc" -o "$O/g4.o"; k -mno-one-byte-bool -DLADO_MIO=de_clang -c "$P/lado.cc" -o "$O/k4.o"
falla() { if g -o "$O/no" "${@:2}" "${FIN[@]}" 2> "$O/no.err"; then echo "FALLO se enlaza: $1"; mal=1; elif grep -q MEZCLA_bool "$O/no.err"; then echo "BIEN  el enlace falla: $1"; else echo "FALLO otro error: $1"; head -4 "$O/no.err"; mal=1; fi; }
falla 'una pieza de GCC con 4 bytes' "$O/main-g.o" "$O/g4.o" "$O/k.o"
falla 'una pieza de clang con 4 bytes' "$O/main-g.o" "$O/g.o" "$O/k4.o"
"$T-ar" rc "$O/lib4.a" "$O/k4.o"; "$T-ranlib" "$O/lib4.a"; falla 'dentro de una biblioteca' "$O/main-g.o" "$O/g.o" "$O/lib4.a"
"$T-ld" -r -arch ppc -o "$O/junto.o" "$O/k.o" "$O/g4.o"; falla 'dentro de un objeto ya juntado con ld -r' "$O/main-g.o" "$O/junto.o"
# Nada de lo que trae la cadena puede ir con 4 bytes, y todo lo compilado lleva su marca.
for a in "$C"/powerpc-apple-darwin9/lib/{libstdc++,libsupc++,libatomic,libobjc}.a "$C"/lib/gcc/powerpc-apple-darwin9/*/{libgcc,libgcc_eh}.a "$C"/flyweb/libarc.a "$C"/flyweb/revisa-clases.o; do
  [ -f "$a" ] || continue; "$T-nm" -arch ppc -a "$a" > "$O/nm.txt" 2>/dev/null || "$T-nm" -a "$a" > "$O/nm.txt" 2>/dev/null
  echo "$(basename "$a"): $(grep -c l_flyweb_bool_1 "$O/nm.txt") con 1 byte, $(grep -c MEZCLA_bool "$O/nm.txt") con 4, $(grep -c '(.*):$\|\.o:$' "$O/nm.txt") objetos"; grep -q MEZCLA_bool "$O/nm.txt" && mal=1; done
if LC_ALL=C grep -a -r -l "$HOME" "$S"; then echo "FALLO: esos programas llevan rutas de esta máquina"; mal=1; fi
exit $mal

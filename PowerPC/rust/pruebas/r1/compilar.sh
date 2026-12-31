#!/bin/bash
# Compila R1 en la 7,1: para el G5 (con el C++ de GCC y con el de clang) y para Intel, de referencia. Deja el lote del G5 en $1.
set -euo pipefail
P=$(cd "$(dirname "$0")" && pwd); S=${1:?carpeta de salida}; T=$HOME/proyectos/softmac/temp
export G5=${G5:-$T/g5-cadena-desde-cero-3}; R=${G5RUST:-$T/g5-rust}; J=${JOBS:-8}; W=$R/obra/r1; mkdir -p "$S" "$W" "$R/herramientas"
C=$G5/cadena; TT=powerpc-apple-darwin9; CAD=$P/../../../cadena
export CARGO_HOME=$R/cargo RUSTC=$R/obra/rust/x86_64-apple-darwin/stage1/bin/rustc PATH=$R/obra/rust/x86_64-apple-darwin/stage0/bin:$PATH
RUTAS="--remap-path-prefix=$R=. --remap-path-prefix=$W=r1 --remap-path-prefix=$HOME=."     # ni una ruta de esta máquina en los programas
# cxx y su generador, con el parche de bool. Se bajan con sus sumas de crates.io (Cargo.lock y --locked) y se parchean en una copia.
X=$R/fuentes/cxx-1.0.202
if [ ! -d "$X" ]; then
  mkdir -p "$X.x/cxxbridge-cmd"; cargo fetch --locked --manifest-path "$P/Cargo.toml"
  cp -R "$(ls -d "$CARGO_HOME"/registry/src/*/cxx-1.0.202)" "$X.x/cxx"
  curl -fsSL https://static.crates.io/crates/cxxbridge-cmd/cxxbridge-cmd-1.0.202.crate -o "$R/descargas/cxxbridge-cmd-1.0.202.crate"
  echo "07bae89236c811fd4d08ed3441759ac4ac98d752cbfd3de341315ba16ad20ec3  $R/descargas/cxxbridge-cmd-1.0.202.crate" | shasum -a 256 -c -
  tar -xzf "$R/descargas/cxxbridge-cmd-1.0.202.crate" --strip-components 1 -C "$X.x/cxxbridge-cmd"
  ( cd "$X.x"; GIT_CEILING_DIRECTORIES=$R/fuentes git apply --whitespace=nowarn "$P/../../parches/cxx-0001-bool-de-4-bytes.patch" ); mv "$X.x" "$X"
  RUSTC=$R/obra/rust/x86_64-apple-darwin/stage0/bin/rustc cargo install --path "$X/cxxbridge-cmd" --locked --force --root "$R/herramientas" -j "$J"
fi
B=$R/herramientas/bin/cxxbridge; mkdir -p "$W/gen"
"$B" "$P/src/lib.rs" --header -o "$W/gen/lib.rs.h"; "$B" "$P/src/lib.rs" -o "$W/gen/lib.rs.cc"; "$B" --header -o "$W/gen/cxx.h"
# El proyecto se compila en una copia, con el cxx parcheado en vez del de crates.io.
cp -R "$P"/{Cargo.toml,Cargo.lock,src} "$W/"; printf '\n[patch.crates-io]\ncxx = { path = "%s" }\n' "$X/cxx" >> "$W/Cargo.toml"; cd "$W"
cp "$P"/{main.cc,puente.h} "$W/"
echo "== intel"
CARGO_TARGET_DIR=$W/intel RUSTFLAGS="$RUTAS" cargo build --release --target x86_64-apple-darwin -j "$J"
clang++ -std=c++20 -O2 -I"$W/gen" -I. main.cc "$W/gen/lib.rs.cc" "$W/intel/x86_64-apple-darwin/release/libr1.a" -o "$W/r1-intel"
"$W/r1-intel" > "$S/esperado.txt" 2>/dev/null
printf '_main\n' > "$W/exporta.txt"
gcc_()  { "$C/bin/$TT-g++" -mmacosx-version-min=10.5 -O2 -std=c++20 -ffile-prefix-map="$W"=r1 -ffile-prefix-map="$HOME"=. "$@"; }
clang_(){ "$CAD/ppc-clang++" -O2 -std=c++20 -ffile-prefix-map="$W"=r1 -ffile-prefix-map="$HOME"=. "$@"; }
for k in gcc clang; do
  echo "== ppc, C++ de $k"; mkdir -p "$W/$k"
  if [ $k = gcc ]; then X=$C/bin/$TT-g++; else X=$CAD/ppc-clang++; fi
  # cxx compila su cxx.cc con el mismo compilador de C++ que el programa.
  CARGO_TARGET_DIR=$W/ppc-$k RUSTFLAGS="$RUTAS" CXX_powerpc_apple_darwin=$X AR_powerpc_apple_darwin=$C/bin/$TT-ar RANLIB_powerpc_apple_darwin=$C/bin/$TT-ranlib \
    CRATE_CC_NO_DEFAULTS=1 CXXFLAGS_powerpc_apple_darwin="-O2 -mmacosx-version-min=10.5 -ffile-prefix-map=$HOME=." \
    cargo build --release --target powerpc-apple-darwin -j "$J"
  "${k}_" -maltivec -I"$W/gen" -I. -c main.cc -o "$W/$k/main.o"; "${k}_" -I"$W/gen" -I. -c "$W/gen/lib.rs.cc" -o "$W/$k/puente.o"
  "${k}_" -x c++ -c "$P/../../capa/leopard.cc" -o "$W/$k/leopard.o"
  gcc_ -o "$S/r1-$k" "$W/$k/main.o" "$W/$k/puente.o" "$W/ppc-$k/powerpc-apple-darwin/release/libr1.a" "$W/$k/leopard.o" "$C/$TT/lib/libatomic.a" \
    -nodefaultrpaths -static-libstdc++ -static-libgcc "-Wl,-exported_symbols_list,$W/exporta.txt" -Wl,-dead_strip
  "$C/bin/$TT-strip" -S "$S/r1-$k"; "$C/bin/$TT-otool" -L "$S/r1-$k"
done
cat > "$S/lote.sh" <<'L'
#!/bin/bash
# G5-CADENA, prueba R1 (Rust unido a C++). Solo ejecuta los programas de esta carpeta, sin ventanas. Vueltas: $1 (100 si no se dice).
cd "$(dirname "$0")"; N=${1:-100}
{ date; sw_vers; for p in r1-gcc r1-clang; do echo "== $p"; md5 -q "$p"; bien=0; : > "$p.err"
  for ((i=1;i<=N;i++)); do "./$p" > "$p.txt" 2>> "$p.err"; r=$?
    if [ $r = 0 ] && cmp -s "$p.txt" esperado.txt; then bien=$((bien+1)); else echo "vuelta $i: salida=$r"; diff "$p.txt" esperado.txt | head -20; cp "$p.txt" "$p.mal-$i.txt"; [ $((i-bien)) -ge 5 ] && { echo "cinco malas: se deja"; break; }; fi; done
  echo "vueltas iguales a Intel: $bien de $N"; echo "quejas de malloc: $(grep -c 'malloc: \*\*\*' "$p.err")"; tail -1 "$p.err"
  "./$p" panico > "$p.panico" 2>&1; echo "error a proposito: salida=$? (debe 134)"; grep -c "SIGUE CON DATOS MALOS" "$p.panico"; cat "$p.panico"; done; } > salida-lote.txt 2>&1; cat salida-lote.txt
L
chmod +x "$S/lote.sh"; ls -l "$S"
if LC_ALL=C grep -a -r -l -e "$HOME" -e /opt/local "$S"; then echo "FALLO: esos ficheros llevan rutas de esta máquina o de MacPorts"; exit 1; fi

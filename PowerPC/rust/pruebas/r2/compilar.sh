#!/bin/bash
# R2 en la 7,1: el bloqueador de la 1.15.2 para Intel (referencia) y para el G5, y el lote del G5 en $1. Explicado en README.md.
set -euo pipefail
P=$(cd "$(dirname "$0")" && pwd); S=${1:?carpeta de salida}; T=$HOME/proyectos/softmac/temp; export G5=${G5:-$T/g5-cadena-definitiva}
R=${G5RUST:-$T/g5-rust-sin-cr2}; J=${JOBS:-4}; W=${R2:-$T/g5-r2-adblock}; SRC=${SRC:-$T/g5-base/arbolppc/src}   # SRC: la 1.15.2 preparada por PowerPC/base-116
PPC=${PPC:-out/G5d}; INTEL=${INTEL:-out/IntelRed}   # carpetas de GN ya compiladas: de ellas se leen las opciones y base, url y net
CAD=$P/../../../cadena; O=$W/obra; B=$R/obra/rust/x86_64-apple-darwin; mkdir -p "$S" "$O/ffi/src"
export CARGO_HOME=$W/cargo RUSTC=$B/stage1/bin/rustc PATH=$B/stage0/bin:$PATH
# La unión en Rust es la de brave-core, sin cambiar una letra de su código; la edición, la que le pone BUILD.gn.
F=$SRC/brave/components/adblock_rust_ffi; cp "$F/src/lib.rs" "$O/ffi/src/"; sed 's/^edition = "2018"/edition = "2021"/; /^\[profile/,$d' "$F/Cargo.toml" > "$O/ffi/Cargo.toml"
cp -R "$P"/{Cargo.toml,Cargo.lock,src} "$O/"; cd "$O"
# adblock: el de crates.io, comprobado, con nuestro parche. SIN_PARCHE=1 lo deja como viene, para ver el fallo. Los demás los comprueba cargo.
A=$W/descargas/adblock-0.7.9.crate; [ -f "$A" ] || curl -sSfL -o "$A" https://static.crates.io/crates/adblock/adblock-0.7.9.crate
echo "bdada5fda852952c89e064b4267c3c4816b957c5ae0e768f1cc7a27bb9be61e7  $A" | shasum -a 256 -c -
mkdir -p "$O/adblock"; tar xzf "$A" --strip-components 1 -C "$O/adblock"
[ -n "${SIN_PARCHE:-}" ] || patch -s -p1 -d "$O/adblock" < "$P/../../parches/adblock-0001-mas-de-nueve-argumentos.patch"
export RUSTFLAGS="--remap-path-prefix=$W=. --remap-path-prefix=$R=. --remap-path-prefix=$HOME=."
for p in release desenrolla; do nice -n 19 cargo build --profile $p --locked -j "$J" --target x86_64-apple-darwin --target powerpc-apple-darwin; done
GCC=$(unset SDKROOT; "$G5/cadena/bin/powerpc-apple-darwin9-gcc" -print-libgcc-file-name)
# El clock_gettime de la capa de Leopard, al día aunque el árbol se compilara antes: Rust pide CLOCK_UPTIME_RAW.
RELOJ=$O/compat.o; "$P/../../../base-116/ppc/herramientas/clang" -c -O2 -Wall "$P/../../../v8/guiones/compat/compat.c" -o "$RELOJ"
for p in release desenrolla; do n=$([ $p = release ] && echo r2 || echo r2-desenrolla)
  nice -n 19 python3 -I "$P/une.py" "$SRC" "$INTEL" "$P/r2.cc" "$O/cc-intel" "$O/$n-intel" "$O/target/x86_64-apple-darwin/$p/libr2.a"
  # libgcc, delante de Rust: trae otras __muldc3 y compañía, con otra forma de devolver (C20 de leopard-guia.md).
  R2_CAPA="$P/../../capa/leopard.cc" nice -n 19 python3 -I "$P/une.py" "$SRC" "$PPC" "$P/r2.cc" "$O/cc-ppc" "$S/$n" "$O/target/powerpc-apple-darwin/$p/libr2.a" "$RELOJ" "$GCC"
  "$G5/cadena/bin/powerpc-apple-darwin9-strip" -S "$S/$n"
done
# Control de C20: enlazado sin libgcc delante. Solo se ejecuta «complejos».
R2_CAPA="$P/../../capa/leopard.cc" nice -n 19 python3 -I "$P/une.py" "$SRC" "$PPC" "$P/r2.cc" "$O/cc-ppc" "$S/r2-sin-libgcc" "$O/target/powerpc-apple-darwin/release/libr2.a" "$RELOJ"
"$G5/cadena/bin/powerpc-apple-darwin9-strip" -S "$S/r2-sin-libgcc"
# El lote: los programas, la entrada, lo que da Intel y los datos de ICU que GURL necesita.
mkdir -p "$S/esperado"; cp "$P/lote.sh" "$S/"; cp -R "$W/entrada" "$S/"
ICU() { cp "$SRC/$1/$2" "$3/"; }; ICU "$INTEL" icudtl.dat "$O"; ICU "$PPC" icudtb.dat "$S"; rm -f "$S"/*.enlace
"$O/r2-intel" complejos > "$S/esperado/complejos.txt"; "$O/r2-intel" "$S/entrada" "$S/esperado" 2> "$O/intel.err"; mkdir -p "$O/intel-2"; "$O/r2-desenrolla-intel" "$S/entrada" "$O/intel-2" "$S/esperado" 2> "$O/intel-2.err"
for f in peticiones csp ocultar nombres expresiones varios dat; do cmp "$S/esperado/$f.txt" "$O/intel-2/$f.txt"; done   # lo que se compara tiene que ser estable
for n in r2 r2-desenrolla; do "$G5/cadena/bin/powerpc-apple-darwin9-otool" -L "$S/$n"; "$CAD/pruebas/mira-cr.sh" -v "$S/$n" || true; done
if LC_ALL=C grep -a -l -e "$HOME" -e /opt/local "$S"/r2*; then echo "FALLO: llevan rutas de esta máquina o de MacPorts"; exit 1; fi

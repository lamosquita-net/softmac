#!/bin/bash
# cr2, cr3 y cr4 en Rust. Deja en $1 el lote del G5: bash lote/todo.sh. El rustc que se prueba, en G5RUST.
# Con ANTES=carpeta de un Rust sin el parche hace también el control, antes-rust, que tiene que FALLAR en los casos A.
set -euo pipefail
P=$(cd "$(dirname "$0")" && pwd); S=${1:?carpeta del lote}; T=$HOME/proyectos/softmac/temp; export G5=${G5:-$T/g5-cadena-definitiva}
R=${G5RUST:-$T/g5-rust-sin-cr2}; C=$G5/cadena; TT=$C/bin/powerpc-apple-darwin9; CAD=$P/../../../cadena; O=$R/obra/prueba-cr; mkdir -p "$S/lote" "$O"; mal=0
"$TT-as" -arch ppc "$CAD/pruebas/cr/vigila.s" -o "$O/vigila.o"; printf '_main\n' > "$O/exporta.txt"
g() { "$TT-g++" -mmacosx-version-min=10.5 -O2 -ffixed-cr2 -ffixed-cr3 -ffixed-cr4 "$@"; }
printf 'extern "C" { unsigned valor_ape = 0x00400000; int prueba(); }\nint main() { return prueba() != 0; }\n' > "$O/main.cc"
g -c "$O/main.cc" -o "$O/main.o"; g -c "$P/../../capa/leopard.cc" -o "$O/leopard.o"
hace() { # nombre, carpeta de Rust
  "$2/obra/rust/x86_64-apple-darwin/stage1/bin/rustc" --edition 2024 --crate-type staticlib --target powerpc-apple-darwin -O -C panic=abort -A static_mut_refs \
    --remap-path-prefix="$2"=. --remap-path-prefix="$P"=cr "$P/cr.rs" -o "$O/lib$1.a"
  g -o "$S/lote/$1" "$O/main.o" "$O/lib$1.a" "$O/vigila.o" "$O/leopard.o" "$C/powerpc-apple-darwin9/lib/libatomic.a" -nodefaultrpaths -static-libstdc++ \
    -static-libgcc "-Wl,-exported_symbols_list,$O/exporta.txt" -Wl,-dead_strip; "$TT-strip" -S "$S/lote/$1"; "$CAD/pruebas/mira-cr.sh" -v "$S/lote/$1" || true; }
# Regla A en las bibliotecas que trae Rust.
mkdir -p "$O/l"; i=0; for f in "$R"/obra/rust/x86_64-apple-darwin/stage1/lib/rustlib/powerpc-apple-darwin/lib/*.rlib; do
  n=$(basename "$f"); ln -sf "$f" "$O/l/$n"; r=$("$CAD/pruebas/mira-cr.sh" "$f") || true; case $r in USA*) echo "$r"; mal=1;; BIEN*) i=$((i+1));; esac; done; echo "$i bibliotecas de Rust sin usar cr2-cr4"
hace rust "$R"; if [ -n "${ANTES:-}" ]; then hace antes-rust "$ANTES"; fi
cat > "$S/lote/todo.sh" <<'L'
#!/bin/bash
# G5-CADENA: cr2-cr4 en Rust. Sin ventanas. Esperado: rust BIEN; antes-rust MAL en casos A (es el control).
cd "$(dirname "$0")"; { date; uname -a; for p in rust antes-rust; do [ -x $p ] || continue; echo "== $p"; md5 -r $p; ./$p; echo "salida=$?"; done; } 2>&1 | tee salida.txt
L
if LC_ALL=C grep -a -r -l "$HOME" "$S/lote"; then echo "FALLO: rutas de esta máquina"; mal=1; fi
(cd "$S" && COPYFILE_DISABLE=1 tar czf cr-rust.tgz lote && md5 -r cr-rust.tgz lote/*)
if [ $mal = 0 ]; then echo "LOTE BIEN"; else echo "LOTE CON FALLOS"; fi; exit $mal

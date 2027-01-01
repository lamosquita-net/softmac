#!/bin/bash
# Rust 1.100.1 en la 7,1 (macOS 15, x86_64) con biblioteca estándar para powerpc-apple-darwin (Leopard, 32 bits). No instala nada.
# Necesita la cadena de PowerPC/cadena ($G5). Se puede repetir paso a paso.
set -euo pipefail
AQUI=$(cd "$(dirname "$0")" && pwd); T=$HOME/proyectos/softmac/temp
R=${G5RUST:-$T/g5-rust-sin-cr2}; export G5=${G5:-$T/g5-cadena-definitiva}; JOBS=${JOBS:-24}; LENTO="nice -n 19"
RDP=bdc7706bc282012db8fb08590aa7c0a652c0b4c2; RUST=1.100.1; LLVM=22.1.8
mkdir -p "$R"/{descargas,fuentes,obra}
baja() { local f=$R/descargas/$2; [ -f "$f" ] || { curl -fsSL --retry 3 -o "$f.parcial" "$1"; mv "$f.parcial" "$f"; }; echo "$3  $f" | shasum -a 256 -c -; }
parchea() { ( cd "$1"; GIT_CEILING_DIRECTORIES=$(dirname "$1") git apply --whitespace=nowarn --exclude='*.pyc' "$2" ) && echo "  $(basename "$2")"; }

paso_bajar() {
  baja https://codeload.github.com/cmstuberg/rust-darwin-ppc/tar.gz/$RDP rust-darwin-ppc.tar.gz 090f4d3902cebe0fb69c775bc95881fe95568eda0960ede73217d502efc4fab3
  baja https://static.rust-lang.org/dist/rustc-$RUST-src.tar.xz rustc-$RUST-src.tar.xz 0478d9d8c0e462dfc51bc277c77dab80de8f93d83a39ad8f258bf92e6678a5ad
  baja https://github.com/llvm/llvm-project/releases/download/llvmorg-$LLVM/llvm-project-$LLVM.src.tar.xz llvm-project-$LLVM.src.tar.xz 922f1817a0df7b1489272d18134ee0087a8b068828f87ac63b9861b1a9965888
}
paso_abrir() {
  cd "$R/fuentes"
  [ -d rust-darwin-ppc ] || { mkdir rust-darwin-ppc; tar -xzf ../descargas/rust-darwin-ppc.tar.gz --strip-components 1 -C rust-darwin-ppc; }
  if [ ! -d llvm-$LLVM ]; then
    [ -d llvm.x ] || { mkdir llvm.x; tar -xJf ../descargas/llvm-project-$LLVM.src.tar.xz --strip-components 1 -C llvm.x llvm-project-$LLVM.src/{llvm,cmake,third-party,libunwind}; }
    for p in "$G5"/fuentes/llvm-darwin-ppc-a3eee2cc/patches/llvm-22/*.patch; do   # solo la parte de llvm/: clang, flang y mlir no se usan
      ( cd llvm.x; GIT_CEILING_DIRECTORIES=$PWD/.. git apply --whitespace=nowarn --include='llvm/*' "$p" ) && echo "  $(basename "$p")"; done
    # Los mismos arreglos que lleva clang: el del acarreo y no usar cr2-cr4 (ver «Application Enhancer» en el README de la cadena).
    for p in llvm-23-acarreo-al-partir-bloques llvm-23-darwin-sin-cr2-cr4; do parchea "$PWD/llvm.x" "$AQUI/../cadena/parches/$p.patch"; done
    mv llvm.x llvm-$LLVM
  fi
  if [ ! -d rust-$RUST ]; then
    [ -d rust.x ] || { mkdir rust.x; tar -xJf ../descargas/rustc-$RUST-src.tar.xz --strip-components 1 -C rust.x; }
    for p in rust-darwin-ppc/patches/rust-$RUST/*.patch "$AQUI"/parches/rust-*.patch; do parchea "$PWD/rust.x" "$(cd "$(dirname "$p")" && pwd)/$(basename "$p")"; done
    mv rust.x rust-$RUST
  fi
}
paso_llvm() { # x86 para las herramientas de la 7,1 y PowerPC para el G5
  $LENTO cmake -G Ninja -S "$R/fuentes/llvm-$LLVM/llvm" -B "$R/obra/llvm" -DCMAKE_BUILD_TYPE=Release -DLLVM_ENABLE_ASSERTIONS=ON \
    "-DLLVM_TARGETS_TO_BUILD=X86;PowerPC" -DLLVM_BUILD_LLVM_DYLIB=ON -DLLVM_LINK_LLVM_DYLIB=ON -DLLVM_INCLUDE_TESTS=OFF \
    -DLLVM_INCLUDE_BENCHMARKS=OFF -DLLVM_INCLUDE_EXAMPLES=OFF -DLLVM_ENABLE_ZLIB=OFF -DLLVM_ENABLE_ZSTD=OFF -DLLVM_ENABLE_LIBXML2=OFF \
    -DLLVM_INSTALL_UTILS=ON -DLLVM_PARALLEL_LINK_JOBS=4 -DCMAKE_INSTALL_PREFIX="$R/llvm"
  $LENTO ninja -C "$R/obra/llvm" -j "$JOBS" install
  install_name_tool -id "$R/llvm/lib/libLLVM.dylib" "$R/llvm/lib/libLLVM.dylib"
}
paso_rust() { # rustc para la 7,1 y biblioteca estándar para la 7,1 y para el G5; nada de rustc ni cargo para el G5
  # De arranque, el Rust oficial que fija src/stage0 (1.99.0): lo baja x.py de static.rust-lang.org y comprueba su suma.
  # El de Chromium 156 no vale: es del 9-9-2026 y le falta «mem_conjure_zst». Y x.py enlazaría sus fuentes encima de las nuestras.
  cd "$R/fuentes/rust-$RUST"; export CARGO_HOME=$R/cargo
  cat > bootstrap.toml <<T
change-id = "ignore"
profile = "dist"
[llvm]
download-ci-llvm = false
link-shared = true
[build]
build = "x86_64-apple-darwin"
host = ["x86_64-apple-darwin"]
target = ["x86_64-apple-darwin", "powerpc-apple-darwin"]
build-dir = "$R/obra/rust"
docs = false
extended = false
vendor = true
locked-deps = true
[install]
prefix = "$R/rust"
sysconfdir = "etc"
[rust]
channel = "stable"
deny-warnings = false
download-rustc = false
llvm-tools = false
lld = false
remap-debuginfo = true
[target.x86_64-apple-darwin]
llvm-config = "$R/llvm/bin/llvm-config"
[target.powerpc-apple-darwin]
cc = "$AQUI/../cadena/ppc-clang"
cxx = "$AQUI/../cadena/ppc-clang++"
ar = "$G5/cadena/bin/powerpc-apple-darwin9-ar"
ranlib = "$G5/cadena/bin/powerpc-apple-darwin9-ranlib"
linker = "$G5/cadena/bin/powerpc-apple-darwin9-gcc"
T
  $LENTO python3 x.py build --stage 1 -j "$JOBS" library
  # rustc lo llama al enlazar las herramientas de la 7,1; es el llvm-objcopy de siempre.
  local h=$R/obra/rust/x86_64-apple-darwin/stage1/lib/rustlib/x86_64-apple-darwin/bin; mkdir -p "$h"; ln -sfn "$R/llvm/bin/llvm-objcopy" "$h/rust-objcopy"
  local f; for f in "$R"/obra/rust/x86_64-apple-darwin/stage1/lib/rustlib/powerpc-apple-darwin/lib/*.rlib; do
    LC_ALL=C grep -q . <<<"$("$G5/cadena/bin/powerpc-apple-darwin9-nm" "$f" 2>/dev/null | grep ' [Tt] ')" || continue   # sin código: solo datos de Rust
    "$AQUI/../cadena/pruebas/mira-cr.sh" "$f"; done
}
if [ $# -eq 0 ]; then set -- bajar abrir llvm rust; fi
for paso; do echo "== $paso $(date '+%H:%M:%S')"; set +e; ( set -e; "paso_$paso" ); r=$?; set -e
  [ $r = 0 ] || { echo "FALLA el paso $paso"; exit 1; }; done; echo "== fin $(date '+%H:%M:%S')"

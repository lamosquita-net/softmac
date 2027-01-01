#!/bin/bash
# Rehace desde cero la cadena cruzada de la 7,1 (macOS x86_64) hacia powerpc-apple-darwin9.
# No instala nada en el sistema: todo queda en $G5. Uso: montar.sh [paso...]
# Variables: G5 (carpeta de trabajo), G5_ARCH (ppc; ppc64 queda preparado donde no cuesta), JOBS (24 como máximo).
set -euo pipefail
AQUI=$(cd "$(dirname "$0")" && pwd)
G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}
G5_ARCH=${G5_ARCH:-ppc}
JOBS=${JOBS:-24}
CADENA=$G5/cadena; SDK=$G5/sdk/MacOSX10.5.sdk
LENTO="nice -n 19"

XTOOLS=7e5dec828d2197685950e4651643126e0cf13d36   # iains/darwin-xtools, rama darwin-xtools-0-7-0r1
PPCLLVM=a3eee2cc46075b8959c459a20a401adb0a6b0c41  # cmstuberg/llvm-darwin-ppc
GCC=1cd019eff44d14c1f3de9a691c1574a4540f60c7      # iains/gcc-15-branch, gcc-15-3-darwin
PORTS=ff1d2c3b7fd40f00c09b6486f05ddfcff5c7bcad    # macos-powerpc/powerpc-ports (bloque 2)
LLVM=23.1.8; NODE=24.22.3

mkdir -p "$G5"/{descargas,fuentes,obra,logs,sdk}

baja() { # url fichero sha256
  local f=$G5/descargas/$2
  [ -f "$f" ] || { curl -fsSL --retry 3 -o "$f.parcial" "$1"; mv "$f.parcial" "$f"; }
  echo "$3  $f" | shasum -a 256 -c -
}
abre() { # fichero carpeta
  local d=$G5/fuentes/$2
  [ -d "$d" ] && return 0
  mkdir -p "$d.parcial"; tar xf "$G5/descargas/$1" -C "$d.parcial" --strip-components 1; mv "$d.parcial" "$d"
}

paso_bajar() {
  local gh=https://codeload.github.com
  baja $gh/iains/darwin-xtools/tar.gz/$XTOOLS darwin-xtools-7e5dec82.tar.gz faba1fb59370a9627552fc7a4990e7c9aa25bc6d87cebe4b43c8932d8d40741b
  baja $gh/cmstuberg/llvm-darwin-ppc/tar.gz/$PPCLLVM llvm-darwin-ppc-a3eee2cc.tar.gz 3ba61c074e1b7beffe13c2236518b4eadc827a3d8150e6fb8f2ccf0f9b7b7144
  baja https://github.com/llvm/llvm-project/releases/download/llvmorg-$LLVM/llvm-project-$LLVM.src.tar.xz llvm-project-$LLVM.src.tar.xz 3c29e3e3f31b01df916fabbbf3590bb1901e6e88f96daa1891f9722a33916433
  baja $gh/iains/gcc-15-branch/tar.gz/$GCC gcc-15-1cd019ef.tar.gz d5824ce66f418ea9c5d7b1dc5daeef58c6d67aabbc45c398091045a9920bd23e
  # Solo para el bloque 2 (V8):
  baja $gh/macos-powerpc/powerpc-ports/tar.gz/$PORTS powerpc-ports-ff1d2c3b.tar.gz 3d0941f27c5f83c714acc023b5006d30504cc6a7c921dbfffd6563882e4b9113
  baja https://nodejs.org/dist/v$NODE/node-v$NODE.tar.xz node-v$NODE.tar.xz 48ca3aa8a9b02133356922ef4fc80200e00598c80a4ef446f7c39a459222593d
}

paso_abrir() {
  abre darwin-xtools-7e5dec82.tar.gz darwin-xtools-7e5dec82
  abre llvm-darwin-ppc-a3eee2cc.tar.gz llvm-darwin-ppc-a3eee2cc
  abre gcc-15-1cd019ef.tar.gz gcc-15-1cd019ef
  if [ ! -d "$G5/fuentes/llvm-$LLVM" ]; then
    abre llvm-project-$LLVM.src.tar.xz llvm-$LLVM.sin-parches
    for p in "$G5"/fuentes/llvm-darwin-ppc-a3eee2cc/patches/llvm-23/*.patch; do
      patch -d "$G5/fuentes/llvm-$LLVM.sin-parches" -p1 -s -N < "$p"
    done
    for p in "$AQUI"/parches/llvm-23-*.patch; do patch -d "$G5/fuentes/llvm-$LLVM.sin-parches" -p1 -s -N < "$p"; done   # los nuestros
    mv "$G5/fuentes/llvm-$LLVM.sin-parches" "$G5/fuentes/llvm-$LLVM"
  fi
}

paso_xtools() { # ld64, as, ar, lipo, otool… para ppc y ppc64
  # Los puentes de salto van cada 30 MB y solo dejan 2 MB para ellos: con un millón de funciones el enlace falla
  # («bl PPC branch out of range»). Cada 24 MB caben 1 millón de puentes por grupo. Solo cambia PowerPC (primera aparición).
  local bi=$G5/fuentes/darwin-xtools-7e5dec82/ld64/src/ld/passes/branch_island.cpp
  perl -0pi -e 's/(maxDistanceBetweenIslands\(const.*?)30\*1024\*1024/${1}24*1024*1024/s unless /24\*1024\*1024/' "$bi"
  # La marca de «bool» de 4 bytes (__DATA,__fw_bool) no se descarta nunca: «ld -r» le quita el atributo no_dead_strip.
  local rf=$G5/fuentes/darwin-xtools-7e5dec82/ld64/src/ld/parsers/macho_relocatable_file.cpp
  perl -pi -e 's/\(this->_machOSection->flags\(\) & S_ATTR_NO_DEAD_STRIP\)/((this->_machOSection->flags() & S_ATTR_NO_DEAD_STRIP) || strncmp(this->_machOSection->sectname(), "__fw_bool", 16) == 0)/ unless /__fw_bool/' "$rf"
  grep -q __fw_bool "$rf" || { echo "no entra el cambio de ld para la marca de bool"; return 1; }
  python3 -I "$AQUI/parches/ld64-retoques.py" "$G5/fuentes/darwin-xtools-7e5dec82"   # cadenas @"…" con acentos
  $LENTO cmake -G Ninja -S "$G5/fuentes/darwin-xtools-7e5dec82" -B "$G5/obra/xtools" \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$CADENA/xtools" \
    -DCMAKE_CXX_FLAGS="-std=gnu++98 -U__STRICT_ANSI__" -DXTOOLS_HOST_IS_64B=YES -DPACKAGE_VERSION=flyweb-g5
  $LENTO ninja -C "$G5/obra/xtools" -j "$JOBS" install
}

paso_llvm() { # clang cruzado; el port rechaza ppc64 a propósito
  $LENTO cmake -G Ninja -S "$G5/fuentes/llvm-$LLVM/llvm" -B "$G5/obra/llvm" \
    -DCMAKE_BUILD_TYPE=Release -DLLVM_ENABLE_ASSERTIONS=ON -DLLVM_TARGETS_TO_BUILD=PowerPC \
    -DLLVM_ENABLE_PROJECTS=clang -DLLVM_PARALLEL_LINK_JOBS=4 -DLLVM_INCLUDE_BENCHMARKS=OFF \
    -DLLVM_INCLUDE_EXAMPLES=OFF -DLLVM_INCLUDE_TESTS=OFF -DLLVM_ENABLE_ZSTD=OFF -DLLVM_ENABLE_LIBXML2=OFF \
    -DLLVM_DEFAULT_TARGET_TRIPLE=powerpc-apple-darwin9 -DCMAKE_INSTALL_PREFIX="$CADENA/llvm" \
    -DLLVM_DISTRIBUTION_COMPONENTS="clang;clang-resource-headers;llc;llvm-mc;llvm-objdump;dsymutil"
  $LENTO ninja -C "$G5/obra/llvm" -j "$JOBS" install-distribution
  "$AQUI/pruebas/acarreo/mira-llc.sh" "$CADENA/llvm/bin/llc"
}

paso_sdk() { # codeG5 deja el tar del SDK en $G5/sdk; aquí solo se abre. No sale nunca de esta máquina.
  [ -d "$SDK" ] || abre_sdk
  # El SDK trae dos enlaces absolutos que aquí apuntarían a lo instalado en la 7,1: se apartan.
  local e
  for e in Library/Frameworks usr/local/lib; do
    if [ -L "$SDK/$e" ]; then mv "$SDK/$e" "$SDK/$e.enlace-apartado"; mkdir "$SDK/$e"; fi
  done
  python3 -I "$AQUI/parches/sdk-bool.py" "$SDK"   # las cabeceras con «bool» en memoria, con 4 bytes
  python3 -I "$AQUI/parches/sdk-parametros.py" "$SDK"   # NSArray<…>, NSDictionary<…>, NSSet<…>, solo para clang
}
abre_sdk() {
  local t; t=$(ls "$G5"/sdk/*10.5*.tar* 2>/dev/null | head -1)
  [ -n "$t" ] || { echo "Falta el tar de MacOSX10.5.sdk en $G5/sdk (lo copia codeG5 desde el G5)"; return 1; }
  mkdir -p "$G5/sdk/abriendo"; tar xf "$t" -C "$G5/sdk/abriendo"
  mv "$(find "$G5/sdk/abriendo" -maxdepth 4 -type d -name MacOSX10.5.sdk | head -1)" "$SDK"
}

paso_alias() { # GCC las busca con el nombre del destino delante. Sin prefijo no van al PATH: taparían las del Mac.
  local d=$CADENA/powerpc-apple-darwin9/bin h; mkdir -p "$d" "$CADENA/bin"
  for h in ar as ld nm ranlib strip lipo otool libtool install_name_tool; do
    ln -sf "../../xtools/bin/$h" "$d/$h"; ln -sf "../xtools/bin/$h" "$CADENA/bin/powerpc-apple-darwin9-$h"
  done
  rm -f "$d/dsymutil" "$CADENA/bin/powerpc-apple-darwin9-dsymutil"
  cp "$AQUI/dsymutil-g5" "$d/dsymutil"; cp "$AQUI/dsymutil-g5" "$CADENA/bin/powerpc-apple-darwin9-dsymutil"
}

paso_prerrequisitos() { # GMP, MPFR y MPC (LGPL), las versiones y sha512 que fija el propio GCC; estáticas y solo para compilar GCC
  local s=$G5/fuentes/gcc-15-1cd019ef f
  for f in gmp-6.2.1.tar.bz2 mpfr-4.1.0.tar.bz2 mpc-1.2.1.tar.gz; do
    [ -f "$G5/descargas/$f" ] || { curl -fsSL --retry 3 -o "$G5/descargas/$f.parcial" "https://gcc.gnu.org/pub/gcc/infrastructure/$f"; mv "$G5/descargas/$f.parcial" "$G5/descargas/$f"; }
    (cd "$G5/descargas" && grep " $f\$" "$s/contrib/prerequisites.sha512" | shasum -a 512 -c -)
    abre "$f" "${f%.tar.*}"; ln -sfn "../${f%.tar.*}" "$s/${f%%-*}"
  done
}

paso_gcc() { # C, C++, Objective-C y Objective-C++; ppc por defecto y ppc64 como multilib
  python3 -I "$AQUI/parches/gcc-retoques.py" "$G5/fuentes/gcc-15-1cd019ef"
  mkdir -p "$G5/obra/gcc"; cd "$G5/obra/gcc"
  export PATH="$CADENA/bin:$PATH"
  # Sin esto, libstdc++ mete la ruta de esta máquina (con el nombre del usuario) dentro de cada programa.
  local LIMPIA="-g -O2 -ffile-prefix-map=$G5=."
  [ -f Makefile ] || $LENTO "$G5/fuentes/gcc-15-1cd019ef/configure" --prefix="$CADENA" --target=powerpc-apple-darwin9 \
    --with-sysroot="$SDK" --with-as="$CADENA/bin/powerpc-apple-darwin9-as" --with-ld="$CADENA/bin/powerpc-apple-darwin9-ld" \
    --enable-languages=c,c++,objc,obj-c++ --disable-nls --disable-bootstrap --without-isl --without-zstd \
    --disable-libsanitizer --disable-libgomp --disable-libitm --disable-libssp --disable-libquadmath \
    --enable-checking=release --with-pkgversion="FlyWeb G5" \
    CFLAGS_FOR_TARGET="$LIMPIA" CXXFLAGS_FOR_TARGET="$LIMPIA"
  # Lo nuestro no usa cr2, cr3 ni cr4 (Application Enhancer pisa cr2; ver README). libgcc y libgcc_eh van antes y sin esas opciones:
  # son las que guardan y devuelven los registros de otros.
  local SIN="$LIMPIA -ffixed-cr2 -ffixed-cr3 -ffixed-cr4"
  $LENTO make -j "$JOBS" all-gcc all-target-libgcc
  $LENTO make -j "$JOBS" CFLAGS_FOR_TARGET="$SIN" CXXFLAGS_FOR_TARGET="$SIN"
  # Si una herramienta se cae durante una prueba de configure, GCC lo toma por un «no» y sigue sin avisar.
  if find . -name config.log -exec grep -H 'terminated with signal' {} + ; then echo "Una herramienta se cayó al configurar GCC"; return 1; fi
  $LENTO make install
  "$AQUI/pruebas/mira-cr.sh" "$CADENA"/powerpc-apple-darwin9/lib/lib{stdc++,supc++,atomic}.a
}

paso_arc() { # biblioteca de ARC y de bloques para Leopard (libarc.a), la comprobación de arranque y la cabecera de los literales
  local d=$CADENA/flyweb o=$G5/obra/arc b=$G5/fuentes/llvm-$LLVM/compiler-rt/lib/BlocksRuntime k=$AQUI/ppc-clang f; mkdir -p "$d" "$o"
  export G5; local OP=(-O2 -Wall -ffile-prefix-map="$G5"=. -ffile-prefix-map="$AQUI"=cadena)
  : > "$o/config.h"
  for f in runtime data; do "$k" "${OP[@]}" -w -I"$o" -DHAVE_AVAILABILITY_MACROS_H -DHAVE_TARGET_CONDITIONALS_H -DHAVE_LIBKERN_OSATOMIC_H \
    -DHAVE_OSATOMIC_COMPARE_AND_SWAP_INT -DHAVE_OSATOMIC_COMPARE_AND_SWAP_LONG -c "$b/$f.c" -o "$o/bloques-$f.o"; done
  "$k" "${OP[@]}" -c "$AQUI/arc/arc.m" -o "$o/arc.o"; "$k" "${OP[@]}" -c "$AQUI/arc/revisa-clases.c" -o "$d/revisa-clases.o"
  rm -f "$d/libarc.a"; "$CADENA/bin/powerpc-apple-darwin9-ar" rc "$d/libarc.a" "$o"/{arc,bloques-runtime,bloques-data}.o; "$CADENA/bin/powerpc-apple-darwin9-ranlib" "$d/libarc.a"
  "$AQUI/pruebas/mira-cr.sh" "$d/libarc.a"
  cp "$AQUI/arc/leopard-objc.h" "$AQUI/arc/revisa-clases.py" "$b/Block.h" "$d/"
}

if [ $# -eq 0 ]; then set -- bajar abrir xtools sdk llvm alias prerrequisitos gcc arc; fi
for paso; do echo "== $paso $(date '+%H:%M:%S')"; set +e; ( set -e; "paso_$paso" ); r=$?; set -e  # con «||» bash ignoraría set -e dentro del paso
  [ $r = 0 ] || { echo "FALLA el paso $paso"; exit 1; }; done

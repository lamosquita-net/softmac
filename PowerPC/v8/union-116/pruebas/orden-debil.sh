#!/bin/bash
# Compila orden-debil.cc para el G5 de tres formas: con el mapa de bits sin arreglar (antes), con el arreglo tal cual de V8 (oficial) y con el nuestro.
# Uso: orden-debil.sh <carpeta de salida>. Necesita la V8 ya compilada en $O (por defecto obra/v8-970).
set -e; AQUI=$(cd "$(dirname "$0")" && pwd); . "$AQUI/../../guiones/entorno.sh"; mkdir -p "$1"; S=$(cd "$1" && pwd); cd $G5V8
O=${O:-obra/v8-970}; t=$G5/cadena/bin/powerpc-apple-darwin9-; H=src/heap/cppgc/object-start-bitmap.h
A=$(find $G5/cadena -name libatomic.a | grep -v ppc64 | head -1); V=obra/orden-debil
mkdir -p $V/{antes,oficial,flyweb}/src/heap/cppgc; cp src/v8/$H $V/flyweb/$H
sed 's/^#if defined(V8_HOST_ARCH_PPC) || defined(V8_HOST_ARCH_PPC64)$/#if 0/' src/v8/$H > $V/oficial/$H
mkdir -p $V/antes/v8; cp -R $V/antes/src $V/antes/v8/; cp src/v8/$H $V/antes/v8/$H
(cd $V/antes && sed -n '/^diff .*object-start-bitmap/,/^diff .*heap-page/p' "$AQUI/../parches/seguridad-0002-cppgc-orden-debil.patch" | sed '$d' | /usr/bin/patch -s -R -p1); cp $V/antes/v8/$H $V/antes/$H
for v in antes oficial flyweb; do
  ${t}g++ $G5_FIJOS -std=gnu++20 -O2 -DNDEBUG -DV8_TARGET_ARCH_PPC -DV8_TARGET_OS_MACOS -DV8_HAVE_TARGET_OS -fno-strict-aliasing -fpermissive -w -D_GLIBCXX_USE_C99_MATH=1 \
    "-ffile-prefix-map=$G5V8=." "-ffile-prefix-map=$AQUI=." -I$G5V8/guiones/compat -I$V/$v -Isrc/v8 -Isrc/v8/include -Isrc/v8/third_party/abseil-cpp "$AQUI/orden-debil.cc" \
    -mmacosx-version-min=10.5 -nodefaultrpaths -static-libstdc++ -static-libgcc -Wl,-exported_symbols_list,guiones/exporta.txt \
    $O/libv8_libbase.a $(for i in 1 2 3; do find $O/v8/third_party/abseil-cpp -name "*.a"; done) dep-ppc/lib/libcompat105.a $A -framework CoreFoundation -o "$S/orden-debil-$v"
  ${t}strip -S "$S/orden-debil-$v"
done

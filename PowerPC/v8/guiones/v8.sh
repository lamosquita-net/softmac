#!/bin/bash
# Configura (si hace falta) y construye V8 13.6 para ppc. Uso: [SRC=fuente] [O=carpeta] [V8_EXTRA="-D…"] v8.sh [objetivos de ninja]
set -e; . "$(dirname "$0")/entorno.sh"; cd $G5V8; O=${O:-obra/v8-gcc}
A=$G5/cadena/powerpc-apple-darwin9/lib/libatomic.a; [ -f $A ] || A=$(find $G5/cadena -name libatomic.a | grep -v ppc64 | head -1)
K=dep-ppc/lib/libcompat105.a; T=$G5/cadena/bin/powerpc-apple-darwin9-
if [ guiones/compat/compat.c -nt $K ]; then
  ${T}gcc $G5_FIJOS -O2 -mmacosx-version-min=10.5 -Iguiones/compat -ffile-prefix-map=$G5V8=. -c guiones/compat/compat.c -o obra/compat.o && ${T}ar rcs $K obra/compat.o
fi
[ -f $O/build.ninja ] || nice -n 19 cmake -G Ninja -S ${SRC:-src} -B $O -DCMAKE_TOOLCHAIN_FILE=$G5V8/guiones/g5-gcc.cmake -DCMAKE_BUILD_TYPE=Release \
  -DV8_ENABLE_I18N=ON -DV8_ENABLE_LEAPTIERING=OFF -DV8_USE_SYSTEM_SIMDUTF=OFF -DV8_USE_SYSTEM_HIGHWAY=OFF -DV8_TYPED_ARRAYS_LITTLE_ENDIAN=ON \
  -DICU_ROOT=$G5V8/dep-ppc -DPYTHON_EXECUTABLE=/usr/local/bin/python3 -DCMAKE_CXX_STANDARD_LIBRARIES="$G5V8/$K $A" $V8_EXTRA
e=0; nice -n 19 ninja -k 0 -C $O -j 24 "$@" || e=$?
guiones/mira-cr-obra.sh $O $K || exit 1   # también a medias: se para en mksnapshot y eso ya va al G5
exit $e

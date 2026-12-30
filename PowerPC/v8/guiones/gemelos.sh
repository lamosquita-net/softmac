#!/bin/bash
# Gemelos para la 7,1 de los tres generadores que no dependen de la máquina: V8_TARGET_ARCH_PPC sobre x86_64.
set -e; . "$(dirname "$0")/entorno.sh"; cd $G5V8
I=$G5V8/node/deps/icu-small/source; mkdir -p obra/icu-mac-le dep-mac/lib dep-mac/include obra/host
nice -n 19 cmake -G Ninja -S guiones/icu -B obra/icu-mac-le -DCMAKE_BUILD_TYPE=Release -DICU_SOURCE=$I -DICU_DAT=$G5V8/obra/icu-dat/icudt78l.dat
nice -n 19 ninja -C obra/icu-mac-le -j 24
cp obra/icu-mac-le/libicu*.a dep-mac/lib/; cp -R dep-ppc/include/unicode dep-mac/include/
# Clon con el static_assert de kTaggedSize quitado: en la 7,1 el puntero mide 8 y torque ya recibe -m32.
[ -d obra/host-src ] || cp -Rc src obra/host-src
/usr/bin/sed -i '' 's/^static_assert(kTaggedSize == 8) == TAGGED_SIZE_8_BYTES.*//; s/^static_assert((kTaggedSize == 8) == TAGGED_SIZE_8_BYTES);//' obra/host-src/v8/src/common/globals.h
nice -n 19 cmake -G Ninja -S obra/host-src -B obra/host -DCMAKE_BUILD_TYPE=Release -DCMAKE_SYSTEM_NAME=Darwin -DCMAKE_SYSTEM_PROCESSOR=ppc \
  -DCMAKE_PROJECT_V8_INCLUDE=$G5V8/guiones/host-ppc.cmake -DV8_USE_SYSTEM_SIMDUTF=OFF -DV8_USE_SYSTEM_HIGHWAY=OFF -DICU_ROOT=$G5V8/dep-mac \
  -DPYTHON_EXECUTABLE=/usr/local/bin/python3
nice -n 19 ninja -k 0 -C obra/host -j 24 torque bytecode_builtins_list_generator gen-regexp-special-case

#!/bin/bash
# El mismo V8 13.6 para la propia 7,1 (x64): sirve de referencia de test262. Uso: v8-mac.sh [objetivos]
set -e; . "$(dirname "$0")/entorno.sh"; cd $G5V8; O=obra/v8-mac
[ -f $O/build.ninja ] || nice -n 19 cmake -G Ninja -S ${SRC:-src} -B $O -DCMAKE_BUILD_TYPE=Release -DV8_ENABLE_I18N=ON -DV8_ENABLE_LEAPTIERING=OFF \
  -DV8_USE_SYSTEM_SIMDUTF=OFF -DV8_USE_SYSTEM_HIGHWAY=OFF -DICU_ROOT=$G5V8/dep-mac -DPYTHON_EXECUTABLE=/usr/local/bin/python3 $V8_EXTRA
nice -n 19 ninja -k 0 -C $O -j 24 "$@"

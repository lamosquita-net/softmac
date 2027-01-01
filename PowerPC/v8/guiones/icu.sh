#!/bin/bash
# ICU: icupkg en la 7,1 -> datos big-endian -> bibliotecas ppc en dep-ppc/
set -e; . "$(dirname "$0")/entorno.sh"; cd $G5V8
I=$G5V8/node/deps/icu-small/source; mkdir -p obra/icu-mac obra/icu-ppc dep-ppc/lib dep-ppc/include obra/icu-dat
bzcat $I/data/in/icudt78l.dat.bz2 > obra/icu-dat/icudt78l.dat
nice -n 19 cmake -G Ninja -S guiones/icu -B obra/icu-mac -DCMAKE_BUILD_TYPE=Release -DICU_SOURCE=$I
nice -n 19 ninja -C obra/icu-mac -j 24 icupkg
obra/icu-mac/icupkg -tb obra/icu-dat/icudt78l.dat obra/icu-dat/icudt78b.dat
nice -n 19 cmake -G Ninja -S guiones/icu -B obra/icu-ppc -DCMAKE_TOOLCHAIN_FILE=$G5V8/guiones/g5-gcc.cmake -DCMAKE_BUILD_TYPE=Release -DICU_SOURCE=$I -DICU_DAT=$G5V8/obra/icu-dat/icudt78b.dat
nice -n 19 ninja -C obra/icu-ppc -j 24
guiones/mira-cr-obra.sh obra/icu-ppc
cp obra/icu-ppc/libicu*.a dep-ppc/lib/; rm -rf dep-ppc/include/unicode; mkdir dep-ppc/include/unicode
cp $I/common/unicode/*.h $I/i18n/unicode/*.h dep-ppc/include/unicode/

#!/bin/bash
# Centinela G5: compila la kext (ppc) y el lector (ppc + ppc64) en build/. Se ejecuta en el Mac PowerPC, sin sudo.
# No instala ni carga nada: para eso, ver README.md.
set -e
cd "$(dirname "$0")"
SDK=/Developer/SDKs/MacOSX10.5.sdk
K=$SDK/System/Library/Frameworks/Kernel.framework/Headers
MIN=-mmacosx-version-min=10.4
if [ -e build ]; then mkdir -p antiguo && mv build "antiguo/build-$(date +%Y%m%d-%H%M%S)"; fi
mkdir -p build/obj build/CentinelaG5.kext/Contents/MacOS

# Kext: las mismas opciones que usa la plantilla «Generic Kernel Extension» de Xcode 3.1.4 (código de kernel, sin
# biblioteca C ni flotante), enlazada como objeto reubicable, que es lo que cargan Tiger y Leopard en PowerPC.
KCFLAGS="-arch ppc -mkernel -nostdinc -isysroot $SDK -I$K -DKERNEL -DKERNEL_PRIVATE -DDRIVER_PRIVATE -DAPPLE -DNeXT
         -static -fno-builtin -fno-common -finline -fno-keep-inline-functions -force_cpusubtype_ALL -msoft-float
         -Os -std=gnu99 -Wall -Wextra -Wno-unused-parameter -Werror $MIN"
gcc-4.0 $KCFLAGS -c kext/centinela.c -o build/obj/centinela.o
gcc-4.0 $KCFLAGS -c kext/info.c -o build/obj/info.o
gcc-4.0 -arch ppc -isysroot $SDK $MIN -static -nostdlib -r build/obj/centinela.o build/obj/info.o -lkmod -lcc_kext \
    -o build/CentinelaG5.kext/Contents/MacOS/CentinelaG5
cp kext/Info.plist build/CentinelaG5.kext/Contents/Info.plist
plutil -lint build/CentinelaG5.kext/Contents/Info.plist

# Lector
for a in ppc ppc64; do
    gcc-4.2 -arch $a -isysroot $SDK -mmacosx-version-min=10.5 -O2 -Wall -Wextra -Werror \
        -o build/obj/lector-$a lector/lector.c
done
lipo -create build/obj/lector-ppc build/obj/lector-ppc64 -output build/centinela-lector

# Comprobación: símbolos que la kext pide al kernel; todos deben estar en BSDKernel o Libkern.
E=/System/Library/Extensions/System.kext/PlugIns
nm -g $E/BSDKernel.kext/BSDKernel $E/Libkern.kext/Libkern 2>/dev/null | awk '{print $NF}' | sort -u > build/obj/exportados.txt
nm -u build/CentinelaG5.kext/Contents/MacOS/CentinelaG5 | sort -u > build/obj/pedidos.txt
FALTAN=$(comm -23 build/obj/pedidos.txt build/obj/exportados.txt)
if [ -n "$FALTAN" ]; then echo "FALTAN en el kernel:"; echo "$FALTAN"; exit 1; fi
echo "Símbolos del kernel: todos resueltos ($(wc -l < build/obj/pedidos.txt | tr -d ' '))."
file build/CentinelaG5.kext/Contents/MacOS/CentinelaG5 build/centinela-lector

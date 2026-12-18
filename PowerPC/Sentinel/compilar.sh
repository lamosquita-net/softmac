#!/bin/bash
# Sentinel: compila la kext (ppc), el servicio sentineld (ppc + ppc64) y Sentinel.app (ppc) en build/. Se ejecuta en el Mac PowerPC, sin sudo.
# No instala ni carga nada: para eso, ver README.md.
set -e
cd "$(dirname "$0")"
SDK=/Developer/SDKs/MacOSX10.5.sdk
K=$SDK/System/Library/Frameworks/Kernel.framework/Headers
MIN=-mmacosx-version-min=10.4
if [ -e build ]; then mkdir -p antiguo && mv build "antiguo/build-$(date +%Y%m%d-%H%M%S)"; fi
mkdir -p build/obj build/Sentinel.kext/Contents/MacOS

# Kext: las mismas opciones que usa la plantilla «Generic Kernel Extension» de Xcode 3.1.4 (código de kernel, sin
# biblioteca C ni flotante), enlazada como objeto reubicable, que es lo que cargan Tiger y Leopard en PowerPC.
KCFLAGS="-arch ppc -mkernel -nostdinc -isysroot $SDK -I$K -DKERNEL -DKERNEL_PRIVATE -DDRIVER_PRIVATE -DAPPLE -DNeXT
         -static -fno-builtin -fno-common -finline -fno-keep-inline-functions -force_cpusubtype_ALL -msoft-float
         -Os -std=gnu99 -Wall -Wextra -Wno-unused-parameter -Werror $MIN"
gcc-4.0 $KCFLAGS -c kext/sentinel.c -o build/obj/sentinel.o
gcc-4.0 $KCFLAGS -c kext/info.c -o build/obj/info.o
gcc-4.0 -arch ppc -isysroot $SDK $MIN -static -nostdlib -r build/obj/sentinel.o build/obj/info.o -lkmod -lcc_kext \
    -o build/Sentinel.kext/Contents/MacOS/Sentinel
cp kext/Info.plist build/Sentinel.kext/Contents/Info.plist
plutil -lint build/Sentinel.kext/Contents/Info.plist

# Servicio
for a in ppc ppc64; do
    gcc-4.2 -arch $a -isysroot $SDK -mmacosx-version-min=10.5 -O2 -Wall -Wextra -Werror \
        -o build/obj/sentineld-$a servicio/sentineld.c
done
lipo -create build/obj/sentineld-ppc build/obj/sentineld-ppc64 -output build/sentineld
cp reglas-ejemplo.txt build/

# App de la barra de menús: 32 bits ppc, para Tiger y Leopard
A=build/Sentinel.app/Contents
mkdir -p $A/MacOS $A/Resources
gcc-4.2 -arch ppc -isysroot $SDK $MIN -std=gnu99 -O2 -Wall -Werror -o $A/MacOS/Sentinel app/SentinelApp.m -framework Cocoa
cp app/Info.plist $A/Info.plist
plutil -lint $A/Info.plist
cp recursos/barra-normal.png recursos/barra-bloqueo.png recursos/barra-pausa.png recursos/Sentinel.icns $A/Resources/

# Comprobación: símbolos que la kext pide al kernel; todos deben estar en BSDKernel o Libkern.
E=/System/Library/Extensions/System.kext/PlugIns
nm -g $E/BSDKernel.kext/BSDKernel $E/Libkern.kext/Libkern 2>/dev/null | awk '{print $NF}' | sort -u > build/obj/exportados.txt
nm -u build/Sentinel.kext/Contents/MacOS/Sentinel | sort -u > build/obj/pedidos.txt
FALTAN=$(comm -23 build/obj/pedidos.txt build/obj/exportados.txt)
if [ -n "$FALTAN" ]; then echo "FALTAN en el kernel:"; echo "$FALTAN"; exit 1; fi
echo "Símbolos del kernel: todos resueltos ($(wc -l < build/obj/pedidos.txt | tr -d ' '))."
file build/Sentinel.kext/Contents/MacOS/Sentinel build/sentineld $A/MacOS/Sentinel

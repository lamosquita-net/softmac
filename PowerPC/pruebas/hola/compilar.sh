#!/bin/bash
# Compila y ejecuta los «hola mundo» en el G5 (Xcode 3.1.4, gcc-4.2, SDK 10.5).
# Uso, en el G5: cd PowerPC/pruebas/hola && ./compilar.sh
set -e
cd "$(dirname "$0")"
SDK="-isysroot /Developer/SDKs/MacOSX10.5.sdk -mmacosx-version-min=10.5"

# C: binario universal ppc + ppc64
gcc-4.2 -O2 -arch ppc -arch ppc64 $SDK -o hola-c hola.c
arch -ppc ./hola-c
arch -ppc64 ./hola-c

# Cocoa: SOLO 32 bits (ppc). En Sorbet Leopard, /usr/lib/libsqlite3.0.dylib es solo ppc7400
# y cualquier proceso ppc64 que cargue CFNetwork (Cocoa lo hace) muere al arrancar.
A=HolaCocoa.app/Contents
mkdir -p $A/MacOS
cp Info.plist $A/Info.plist
gcc-4.2 -O2 -arch ppc $SDK -framework Cocoa -o $A/MacOS/HolaCocoa hola.m
rm -f cocoa.log
# open(1) falla por SSH (LSOpenFromURLSpec -10810); el ejecutable directo sí llega al WindowServer
# si el mismo usuario tiene la sesión gráfica abierta. La ventana se cierra sola a los 3 s.
./HolaCocoa.app/Contents/MacOS/HolaCocoa &
sleep 5
cat cocoa.log

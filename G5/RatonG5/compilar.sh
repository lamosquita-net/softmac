#!/bin/bash
# Compila RatonG5 en el G5 (Xcode 3.1.4, gcc-4.2, SDK 10.5, 32 bits ppc).
# Sirve para Leopard y para Tiger (10.4): lo que solo existe en 10.5 se enlaza en débil y se comprueba al usarlo.
# Resultado: build/RatonG5.prefPane (con el agente dentro, en Contents/Resources).
set -e
cd "$(dirname "$0")"
SDK="-isysroot /Developer/SDKs/MacOSX10.5.sdk -mmacosx-version-min=10.4"
CF="-arch ppc -O2 -Wall $SDK"
P=build/RatonG5.prefPane/Contents
mkdir -p $P/MacOS $P/Resources
gcc-4.2 $CF -o $P/Resources/RatonG5Agent agente/RatonG5Agent.c \
    -framework ApplicationServices -framework IOKit -framework CoreFoundation
gcc-4.2 $CF -bundle -o $P/MacOS/RatonG5 panel/RatonG5Pane.m \
    -framework Cocoa -framework PreferencePanes -framework ApplicationServices
cp panel/Info.plist $P/Info.plist
cp panel/RatonG5.tiff $P/Resources/RatonG5.tiff
echo "Compilado: $(pwd)/build/RatonG5.prefPane"
file $P/MacOS/RatonG5 $P/Resources/RatonG5Agent

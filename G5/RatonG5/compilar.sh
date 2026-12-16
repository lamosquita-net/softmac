#!/bin/bash
# Compila RatonG5 en el G5 (Xcode 3.1.4, gcc-4.2, SDK 10.5, 32 bits ppc).
# Sirve para Leopard y para Tiger (10.4): lo que solo existe en 10.5 se enlaza en débil y se comprueba al usarlo.
# Resultado: build/RatonG5.prefPane (con el agente dentro: Contents/Resources/RatonG5Agent.app).
set -e
cd "$(dirname "$0")"
SDK="-isysroot /Developer/SDKs/MacOSX10.5.sdk -mmacosx-version-min=10.4"
CF="-arch ppc -O2 -Wall $SDK"
P=build/RatonG5.prefPane/Contents
A=$P/Resources/RatonG5Agent.app/Contents   # el agente va como app de fondo (ítem de inicio en Tiger)
mkdir -p $P/MacOS $A/MacOS
gcc-4.2 $CF -o $A/MacOS/RatonG5Agent agente/RatonG5Agent.c \
    -framework ApplicationServices -framework IOKit -framework CoreFoundation
gcc-4.2 $CF -bundle -o $P/MacOS/RatonG5 panel/RatonG5Pane.m \
    -framework Cocoa -framework PreferencePanes -framework ApplicationServices
cp panel/Info.plist $P/Info.plist
cp panel/RatonG5.tiff $P/Resources/RatonG5.tiff
cp agente/Info.plist $A/Info.plist
echo "Compilado: $(pwd)/build/RatonG5.prefPane"
file $P/MacOS/RatonG5 $A/MacOS/RatonG5Agent

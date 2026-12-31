# Con «bool» de 1 byte, las cabeceras del SDK 10.5 que lo llevan EN MEMORIA (estructuras y punteros) dejarían de coincidir con Leopard,
# donde ocupa 4. Aquí se cambian, en nuestra copia privada del SDK, por un tipo de 4 bytes: las estructuras se leen bien y un «bool *»
# mal pasado da error al compilar. Por valor (argumentos y resultados) no hay que tocar nada: va en un registro.
# Uso: sdk-bool.py MacOSX10.5.sdk. Se puede repetir; para si una cabecera no es la esperada.
import re, sys
F = "System/Library/Frameworks/"
CABECERAS = {   # fichero: cuántos se cambian
    "usr/include/mach-o/dyld_images.h": 1,
    "usr/include/mach-o/dyld.h": 1,
    F + "ApplicationServices.framework/Versions/A/Frameworks/CoreGraphics.framework/Versions/A/Headers/CGEventTypes.h": 1,
    F + "Foundation.framework/Versions/C/Headers/NSInvocation.h": 1,
    F + "WebKit.framework/Versions/A/Headers/npruntime.h": 1,
    F + "FWAUserLib.framework/Versions/A/Headers/AppleFWAudioUserClientCommon.h": 6,
    F + "FWAUserLib.framework/Versions/A/Headers/FWAUserLib.h": 1,
    F + "IOKit.framework/Versions/A/Headers/avc/IOFireWireAVCLib.h": 2,
}
# Fuera, a propósito: curses.h y menu.h (no se sabe con qué tamaño se compiló la biblioteca), y las del núcleo (IOEthernetController,
# IOEthernetInterface, IONetworkController, IOSCSIMultimediaCommandsDevice), que en un programa normal solo dan constantes.
MARCA = "/* bool de 4 bytes */ int"
for f, veces in CABECERAS.items():
    p = sys.argv[1] + "/" + f; t = open(p, encoding="latin-1").read()
    if t.count(MARCA) == veces: print("ya estaba:", f); continue
    n, k = re.subn(r"\bbool\b(?=\s*\*|[ \t]+\w+[ \t]*;)", MARCA, t)
    if k != veces: sys.exit(f"{f}: esperaba {veces}, hay {k}")
    open(p, "w", encoding="latin-1").write(n); print("cambiada:", f, k)

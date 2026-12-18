#!/bin/bash
# Sentinel: monta el instalador (.pkg), el desinstalador y el DMG a partir de build/ (antes, ./compilar.sh).
# Se ejecuta en el Mac PowerPC, sin sudo. No instala nada. Resultado: build/Sentinel-<versión>.dmg y su sha256.
set -e
cd "$(dirname "$0")"
V=$(sed -n 's/^#define CEN_VERSION *"\(.*\)"/\1/p' comun/sentinel.h)
[ -d build/Sentinel.app ] || { echo "Falta build/: ./compilar.sh"; exit 1; }
R=build/paquete
# El paquete solo escribe en /Applications y en /Library/Application Support (el plist del arranque lo coloca
# postinstall en /Library/LaunchDaemons con root:wheel 644, que es lo que exige launchd)
mkdir -p $R/Applications "$R/Library/Application Support/Sentinel" build/dmg
cp -R build/Sentinel.app $R/Applications/
cp -R build/Sentinel.kext build/sentineld "$R/Library/Application Support/Sentinel/"
cp reglas-ejemplo.txt instalador/net.softmac.sentinel.plist "$R/Library/Application Support/Sentinel/"
plutil -lint "$R/Library/Application Support/Sentinel/net.softmac.sentinel.plist"
# Paquete «de carpeta» (formato de Tiger, que Leopard instala igual): su Info.plist se puede retocar a mano.
# El formato plano de Leopard, retocado y vuelto a empaquetar con pkgutil, no lo abre el Instalador.
K="build/dmg/Instalar Sentinel $V.pkg"
# Un paquete «de carpeta» deja recibo en /Library/Receipts: si ya hay uno, el Instalador lo toma por una
# actualización y solo ejecuta preupgrade y postupgrade. Los mismos guiones para los dos casos.
mkdir -p build/obj/guiones
cp -p instalador/guiones/preinstall instalador/guiones/postinstall build/obj/guiones/
cp -p instalador/guiones/preinstall build/obj/guiones/preupgrade
cp -p instalador/guiones/postinstall build/obj/guiones/postupgrade
/Developer/usr/bin/packagemaker --root $R --id net.softmac.sentinel.pkg --version "$V" --title "Sentinel $V" \
    --scripts build/obj/guiones --target 10.4 --domain system --root-volume-only --discard-forks --out "$K"
# Sin «relocate»: si no, una Sentinel.app que esté en otra carpeta se actualizaría allí, fuera de /Applications
I="$K/Contents/Info.plist"
defaults write "$PWD/${I%.plist}" IFPkgFlagRelocatable -bool NO
defaults write "$PWD/${I%.plist}" IFPkgFlagFollowLinks -bool YES
defaults delete "$PWD/${I%.plist}" IFPkgPathMappings 2>/dev/null || true
plutil -convert xml1 "$I"
plutil -lint "$I"
# Las «fichas» de búsqueda de bundles también sirven para reubicar: fuera (se guardan en build/obj, no se borran)
[ -f "$K/Contents/Resources/TokenDefinitions.plist" ] && mv "$K/Contents/Resources/TokenDefinitions.plist" build/obj/
grep -q IFPkgPathMappings "$I" && { echo "Info.plist: siguen las reubicaciones"; exit 1; }
osacompile -o "build/dmg/Desinstalar Sentinel.app" instalador/Desinstalar.applescript
cp instalador/desinstalar.sh "build/dmg/Desinstalar Sentinel.app/Contents/Resources/"
cp recursos/Sentinel.icns "build/dmg/Desinstalar Sentinel.app/Contents/Resources/applet.icns"
cp instalador/Leeme.txt build/dmg/
hdiutil create -quiet -srcfolder build/dmg -volname "Sentinel $V" -format UDZO -imagekey zlib-level=9 \
    -o "build/Sentinel-$V.dmg"
echo "build/Sentinel-$V.dmg  $(wc -c < "build/Sentinel-$V.dmg" | tr -d ' ') bytes"
echo "sha1: $(openssl sha1 < "build/Sentinel-$V.dmg")  (el sha256 se calcula fuera: Leopard no lo trae)"

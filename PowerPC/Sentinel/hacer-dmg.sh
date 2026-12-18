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
/Developer/usr/bin/packagemaker --root $R --id net.softmac.sentinel.pkg --version "$V" --title "Sentinel $V" \
    --scripts instalador/guiones --target 10.5 --domain system --root-volume-only --discard-forks \
    --out build/obj/sentinel.pkg
# Retoques del Distribution: sin «relocate» (si no, una Sentinel.app que esté en otra carpeta se actualizaría allí,
# fuera de /Applications) y solo en Leopard o posterior con PowerPC
X=build/obj/pkg-abierto
pkgutil --expand build/obj/sentinel.pkg $X
perl -0pi -e 's#\s*<relocate.*?</relocate>##s; s#\s*<locator>.*?</locator>##s; s#title="paquete"#title="Sentinel"#;
    s#(<options [^>]*/>)#$1\n    <allowed-os-versions><os-version min="10.5"/></allowed-os-versions>\n    <installation-check script="es_ppc()"/>\n    <script>function es_ppc() { if (system.sysctl("hw.cputype") == 18) return true; my.result.type = "Fatal"; my.result.message = "Sentinel es para Mac con procesador PowerPC (G4 o G5)."; return false; }</script>#' $X/Distribution
grep -q relocate $X/Distribution && { echo "Distribution: sigue el relocate"; exit 1; }
pkgutil --flatten $X "build/dmg/Instalar Sentinel $V.pkg"
osacompile -o "build/dmg/Desinstalar Sentinel.app" instalador/Desinstalar.applescript
cp instalador/desinstalar.sh "build/dmg/Desinstalar Sentinel.app/Contents/Resources/"
cp recursos/Sentinel.icns "build/dmg/Desinstalar Sentinel.app/Contents/Resources/applet.icns"
cp instalador/Leeme.txt build/dmg/
hdiutil create -quiet -srcfolder build/dmg -volname "Sentinel $V" -format UDZO -imagekey zlib-level=9 \
    -o "build/Sentinel-$V.dmg"
echo "build/Sentinel-$V.dmg  $(wc -c < "build/Sentinel-$V.dmg" | tr -d ' ') bytes"
echo "sha1: $(openssl sha1 < "build/Sentinel-$V.dmg")  (el sha256 se calcula fuera: Leopard no lo trae)"

#!/bin/bash
# Crea una aplicación de Mac completa (Mojave 10.14 o posterior). Cada vez en una carpeta nueva: no borra nada.
set -euo pipefail
B="$(cd "$(dirname "$0")/.." && pwd)"; [ -f "$B/empaquetar/local.conf" ] && . "$B/empaquetar/local.conf"
# Lo propio de cada máquina va en empaquetar/local.conf (no se publica) o en el entorno. Sin nada: firma local y zip junto a la aplicación.
#   COPIAS  carpeta donde dejar el zip (y el DMG), dentro de «versiones»
#   FIRMA   nombre o huella del certificado «Developer ID Application»; sin él, firma local (solo vale en este Mac)
#   NOTARIA perfil de notarytool guardado en el llavero, para certificarla con Apple; solo con FIRMA
#   DMG=1   además del zip, hace la imagen de disco
#   IDENT   identificador de la aplicación
COPIAS="${COPIAS:-}"; FIRMA="${FIRMA:--}"; NOTARIA="${NOTARIA:-}"; DMG="${DMG:-}"; IDENT="${IDENT:-local.alcurnia}"
[ -n "$NOTARIA" ] && [ "$FIRMA" = - ] && { echo "para certificar con Apple hace falta FIRMA"; exit 1; }
F=/Library/Frameworks/Python.framework/Versions/3.11; Q="$B/entorno/lib/python3.11/site-packages"
V="${1:?uso: crear_app.sh VERSION}"; D="$B/aplicaciones/$V"; [ -e "$D" ] && { echo "ya existe $D"; exit 1; }
A="$D/Alcurnia.app/Contents"; R="$A/Resources"; P="$R/python/lib/python3.11"
mkdir -p "$A/MacOS" "$A/Frameworks" "$P/site-packages"
rsync -a --exclude __pycache__ --exclude site-packages --exclude test --exclude idlelib --exclude tkinter --exclude lib2to3 --exclude ensurepip --exclude 'config-*' --exclude turtledemo --exclude '_tkinter*' --exclude '_curses*' --exclude 'readline*' --exclude '_ssl*' --exclude '_hashlib*' --exclude '_ctypes_test*' --exclude '_test*' "$F/lib/python3.11/" "$P/"
cp "$F/Python" "$A/Frameworks/libpython3.11.dylib"; chmod u+w "$A/Frameworks/libpython3.11.dylib"
rsync -a --exclude __pycache__ --exclude '*.pyi' "$Q/shiboken6" "$P/site-packages/"
S="$P/site-packages/PySide6"; mkdir -p "$S/Qt/lib" "$S/Qt/plugins/platforms" "$S/Qt/plugins/styles" "$S/Qt/plugins/imageformats" "$S/Qt/translations"
cp "$Q"/PySide6/{__init__,_config,_git_pyside_version}.py "$Q"/PySide6/{QtCore,QtGui,QtWidgets}.abi3.so "$Q"/PySide6/libpyside6.abi3.6.4.dylib "$S/"
for l in QtCore QtGui QtWidgets QtDBus; do rsync -a --exclude Headers "$Q/PySide6/Qt/lib/$l.framework" "$S/Qt/lib/"; done
cp "$Q/PySide6/Qt/plugins/platforms/libqcocoa.dylib" "$S/Qt/plugins/platforms/"; cp "$Q/PySide6/Qt/plugins/styles/libqmacstyle.dylib" "$S/Qt/plugins/styles/"
cp "$Q"/PySide6/Qt/plugins/imageformats/libq{gif,jpeg,tiff,webp,macheif,macjp2}.dylib "$S/Qt/plugins/imageformats/"; cp "$Q/PySide6/Qt/translations/qtbase_es.qm" "$S/Qt/translations/"
rsync -a --exclude __pycache__ "$B/nucleo" "$R/"; mkdir "$R/prototipo"; cp "$B"/prototipo/{puente,trazado,exportar,editar,fotos,fuentes,papel,genes,adn,comparar,comparar_mapa,haplo,haplo_y,haplo_mt,ancestria,ancestria_paneles,paneles,resultados,ventana}.py "$R/prototipo/"
[ -d "$B/prototipo/paneles" ] && rsync -a --include '*.zip' --exclude '*' "$B/prototipo/paneles/" "$R/prototipo/paneles/"  # los paneles de poblaciones que vienen de serie, cuando los haya
mkdir "$R/prototipo/ejemplos"; cp "$B/prototipo/ejemplos/"*.gramps "$B/prototipo/ejemplos/"*.ged "$R/prototipo/ejemplos/"
cp "$B/empaquetar/icono/Alcurnia.icns" "$R/"  # del dibujo del autor; se rehace con icono/hacer_icns.py
cat > "$A/Info.plist" <<X
<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>CFBundleName</key><string>Alcurnia</string><key>CFBundleExecutable</key><string>Alcurnia</string><key>CFBundleIconFile</key><string>Alcurnia</string><key>CFBundleIdentifier</key><string>$IDENT</string><key>CFBundlePackageType</key><string>APPL</string><key>CFBundleShortVersionString</key><string>$V</string><key>CFBundleVersion</key><string>$V</string><key>LSMinimumSystemVersion</key><string>10.14</string><key>NSHighResolutionCapable</key><true/><key>NSPrincipalClass</key><string>NSApplication</string><key>CFBundleDevelopmentRegion</key><string>es</string><key>CFBundleLocalizations</key><array><string>es</string></array><key>CFBundleDocumentTypes</key><array><dict><key>CFBundleTypeName</key><string>Árbol genealógico</string><key>CFBundleTypeExtensions</key><array><string>ged</string><string>gramps</string></array><key>CFBundleTypeRole</key><string>Viewer</string><key>LSHandlerRank</key><string>Alternate</string></dict></array></dict></plist>
X
install_name_tool -id @rpath/libpython3.11.dylib "$A/Frameworks/libpython3.11.dylib" 2>/dev/null
X="$A/MacOS/Alcurnia"
clang -O2 -Wall -arch x86_64 -arch arm64 -mmacosx-version-min=10.14 -I"$F/include/python3.11" "$B/empaquetar/lanzador.c" "$A/Frameworks/libpython3.11.dylib" -Wl,-rpath,@executable_path/../Frameworks -o "$X"
# Se declara SDK 13, igual que Qt 6.4, para que macOS no aplique aspectos que este Qt no conoce.
vtool -arch x86_64 -set-build-version macos 10.14 13.0 -replace -output "$X" "$X" 2>/dev/null; vtool -arch arm64 -set-build-version macos 11.0 13.0 -replace -output "$X" "$X" 2>/dev/null
"$B/entorno/bin/python" -m compileall -q -j 8 --invalidation-mode unchecked-hash "$P" "$R/nucleo" "$R/prototipo" >/dev/null || true
# Firma: primero las piezas de dentro y al final la aplicación. Con certificado, con sello de tiempo y «hardened runtime», que es lo que pide Apple.
if [ "$FIRMA" = - ]; then O=(-f -s -); else O=(-f -s "$FIRMA" --timestamp --options runtime); fi
find "$A" -type f \( -name '*.so' -o -name '*.dylib' \) -print0 | xargs -0 -P 8 -n 8 codesign "${O[@]}" 2>/dev/null
for l in "$S"/Qt/lib/*.framework; do codesign "${O[@]}" "$l" 2>/dev/null; done
codesign "${O[@]}" --entitlements "$B/empaquetar/permisos.plist" "$D/Alcurnia.app" 2>/dev/null; codesign --verify --deep --strict "$D/Alcurnia.app"
cp "$B/nucleo/COPYING" "$D/LICENCIA-GPL.txt"
W="${TMPDIR:-/tmp}/alcurnia-$V-$$"; certifica() { xcrun notarytool submit "$1" --keychain-profile "$NOTARIA" --wait | tee "$W/apple.txt"; grep -q "status: Accepted" "$W/apple.txt" || { echo "Apple no la ha aceptado: mira $W/apple.txt"; exit 1; }; }
if [ -n "$NOTARIA" ]; then mkdir -p "$W"; T="$W/Alcurnia.zip"; (cd "$D" && ditto -c -k --keepParent Alcurnia.app "$T"); certifica "$T"; xcrun stapler staple "$D/Alcurnia.app"; spctl -a -vv "$D/Alcurnia.app"; fi
# El zip va directo a la carpeta de copias; en el Mac solo queda la aplicación. Sin ella, se queda aquí.
if [ -n "$COPIAS" ] && [ -d "$COPIAS/versiones" ]; then Z="$COPIAS/versiones"; else Z="$D"; echo "AVISO: sin carpeta de copias, el zip queda en $D"; fi
[ -e "$Z/Alcurnia-$V.zip" ] && { echo "ya existe el zip $V"; exit 1; }
# La imagen se hace antes que el zip y fuera de la carpeta, para que dentro lleve solo la aplicación, la licencia y el enlace a Aplicaciones.
if [ -n "$DMG" ]; then G="$Z/Alcurnia-$V.dmg"; [ -e "$G" ] && { echo "ya existe la imagen $V"; exit 1; }
  mkdir -p "$W"; ln -s /Applications "$D/Aplicaciones"; hdiutil create -quiet -volname "Alcurnia $V" -srcfolder "$D" -fs HFS+ -format UDZO "$W/Alcurnia-$V.dmg"; unlink "$D/Aplicaciones"; mv "$W/Alcurnia-$V.dmg" "$G"
  if [ "$FIRMA" != - ]; then codesign -s "$FIRMA" --timestamp "$G"; fi
  if [ -n "$NOTARIA" ]; then certifica "$G"; xcrun stapler staple "$G"; fi; du -sh "$G"; fi
(cd "$D" && ditto -c -k --keepParent Alcurnia.app "$Z/Alcurnia-$V.zip"); du -sh "$D/Alcurnia.app" "$Z/Alcurnia-$V.zip"

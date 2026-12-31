#!/bin/bash
# Monta «FontFly.app» en una carpeta nueva. No instala, no descarga y no borra nada.
#   ./construir.sh CARPETA_NUEVA
# BROTLI=carpeta con el paquete «universal2» de brotli ya abierto, para que el WOFF2 funcione también en los Mac con chip Apple.
# FIRMA=huella de un certificado «Developer ID Application», para firmarla de cara a la revisión de Apple. Sin ella, firma local.
set -euo pipefail
AQUI=$(cd "$(dirname "$0")" && pwd); DEST=${1:?Di una carpeta nueva para montar el programa}
[ -e "$DEST" ] && { echo "«$DEST» ya existe: elige otra"; exit 1; }
PY=/Library/Frameworks/Python.framework/Versions/3.11
SITIO=$(python3 -c 'import fontTools,os;print(os.path.dirname(os.path.dirname(fontTools.__file__)))')
TMP=$(mktemp -d); mkdir -p "$DEST"; APP="$DEST/FontFly.app"; R="$APP/Contents/Resources"; mkdir -p "$APP/Contents/MacOS" "$R/python/bin" "$R/python/lib" "$R/motor" "$R/licencias"

# 1. ventana, para Intel y para Apple
for A in x86_64-apple-macos10.14.4 arm64-apple-macos11.0; do
  xcrun swiftc -O -swift-version 5 -target "$A" "$AQUI"/fuentes/*.swift -o "$TMP/${A%%-*}" &
done; wait
lipo -create "$TMP/x86_64" "$TMP/arm64" -output "$APP/Contents/MacOS/FontFly"

# 2. Python, solo lo que hace falta
cp "$PY/Resources/Python.app/Contents/MacOS/Python" "$R/python/bin/python3"; cp "$PY/Python" "$R/python/lib/Python"
rsync -a --exclude test --exclude tests --exclude idlelib --exclude tkinter --exclude turtledemo --exclude site-packages --exclude ensurepip --exclude lib2to3 --exclude pydoc_data \
  --exclude distutils --exclude unittest --exclude sqlite3 --exclude curses --exclude 'config-*' --exclude __pycache__ --exclude '_ssl.*' --exclude '_hashlib.*' --exclude '_curses*' --exclude '_tkinter*' \
  --exclude '_sqlite3*' --exclude '_test*' --exclude '*_testmultiphase*' --exclude 'xxlimited*' --exclude 'readline*' --exclude '_dbm*' --exclude '_gdbm*' "$PY/lib/python3.11" "$R/python/lib/"
P="$R/python/lib/python3.11/site-packages"; mkdir -p "$P"
rsync -a --exclude __pycache__ --exclude '*.so' --exclude '*.c' "$SITIO/fontTools" "$P/"; B=${BROTLI:-$SITIO}; cp "$B/brotli.py" "$P/"; cp "$B"/_brotli*.so "$P/"
lipo "$P"/_brotli*.so -verify_arch x86_64 arm64 || echo "OJO: brotli es solo para este procesador; usa BROTLI=…"
install_name_tool -id @loader_path/Python "$R/python/lib/Python"
install_name_tool -change "$PY/Python" @executable_path/../lib/Python "$R/python/bin/python3"
cp "$AQUI"/motor/*.py "$R/motor/"; cp "$AQUI/icono/FontFly.icns" "$R/"

# 3. licencias: la nuestra y las de lo que va dentro
cp "$AQUI/LICENSE" "$R/licencias/FontFly.txt"; cp "$AQUI/AVISO.md" "$R/licencias/FontFly-aviso.txt"
cp "$PY/lib/python3.11/LICENSE.txt" "$R/licencias/Python.txt"
for L in fonttools brotli; do F=$(find "${BROTLI:-$SITIO}" "$SITIO" -ipath "*/$L-*.dist-info/*LICENSE*" -type f | head -1); [ -n "$F" ] && cp "$F" "$R/licencias/$L.txt" || echo "OJO: falta la licencia de $L"; done

cat > "$APP/Contents/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>FontFly</string><key>CFBundleDisplayName</key><string>FontFly</string>
<key>CFBundleIdentifier</key><string>net.lamosquita.fontfly</string><key>CFBundleExecutable</key><string>FontFly</string><key>CFBundleIconFile</key><string>FontFly</string>
<key>CFBundlePackageType</key><string>APPL</string><key>CFBundleShortVersionString</key><string>0.11</string><key>CFBundleVersion</key><string>13</string>
<key>LSMinimumSystemVersion</key><string>10.14.4</string><key>NSHighResolutionCapable</key><true/><key>NSPrincipalClass</key><string>NSApplication</string>
<key>CFBundleDevelopmentRegion</key><string>es</string><key>CFBundleLocalizations</key><array><string>es</string></array>
<key>CFBundleDocumentTypes</key><array><dict><key>CFBundleTypeName</key><string>Fuente o carpeta</string><key>CFBundleTypeRole</key><string>Editor</string><key>LSHandlerRank</key><string>Alternate</string>
<key>LSItemContentTypes</key><array><string>org.unifiedfontobject.ufo</string><string>public.data</string><string>public.folder</string></array></dict></array>
<key>UTImportedTypeDeclarations</key><array><dict><key>UTTypeIdentifier</key><string>org.unifiedfontobject.ufo</string><key>UTTypeDescription</key><string>Proyecto de tipografía UFO</string>
<key>UTTypeConformsTo</key><array><string>com.apple.package</string></array><key>UTTypeTagSpecification</key><dict><key>public.filename-extension</key><array><string>ufo</string></array></dict></dict></array>
</dict></plist>
P
plutil -lint "$APP/Contents/Info.plist"

# 4. firma, de dentro hacia fuera
if [ -n "${FIRMA:-}" ]; then CON=(--timestamp --options runtime -s "$FIRMA"); else CON=(-s -); fi
find "$R/python" \( -name '*.so' -o -name Python -o -name python3 \) -type f -print0 | xargs -0 -n 20 codesign -f "${CON[@]}" 2>/dev/null
codesign -f "${CON[@]}" "$APP" 2>/dev/null; codesign --verify --deep --strict "$APP" && echo "firma correcta"
lipo -archs "$APP/Contents/MacOS/FontFly"; du -sh "$APP"
if otool -L "$R/python/bin/python3" "$R/python/lib/Python" "$R"/python/lib/python3.11/lib-dynload/*.so | grep -E '/Library/Frameworks/Python|/usr/local|/opt/'; then echo "OJO: algo depende de este Mac"; exit 1; fi

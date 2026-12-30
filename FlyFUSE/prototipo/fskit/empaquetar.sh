#!/bin/bash
# Prepara build/FlyFUSE.app con el módulo dentro y, si se dan firma y perfil, la firma. No instala, no abre y no registra nada.
#   FLYFUSE_FIRMA=<huella del certificado>  FLYFUSE_PERFIL=<fichero .provisionprofile>  prototipo/fskit/empaquetar.sh
# Antes hay que pasar prototipo/compilar.sh (deja hecho el motor de cada arquitectura).
set -eo pipefail
F=$(cd "$(dirname "$0")" && pwd); P=$(cd "$F/../.." && pwd); B=$P/build; A=${FLYFUSE_APP:-$B/FlyFUSE.app}; M=$A/Contents/Extensions/FlyFUSENTFS.appex; O=$B/fskit-obj
mkdir -p "$A/Contents/MacOS" "$M/Contents/MacOS" "$O"; SDK=$(xcrun --show-sdk-path)
una() { a=$1; N=$B/ntfs-$a; C="clang -arch $a -mmacosx-version-min=15.4 -isysroot $SDK -O2 -Wall -Wno-unused-function -Wno-address-of-packed-member -DHAVE_CONFIG_H ${FLYTRAZA:+-DFLYTRAZA} ${FLYMIDE:+-DFLYMIDE} -I$F/../nucleo -I$N -I$N/include/ntfs-3g -c"
  $C -fobjc-arc "$F/FlyFUSENTFS.m" -o "$O/m-$a.o"; $C "$F/../nucleo/motor_ntfs.c" -o "$O/n-$a.o"
  swiftc -target $a-apple-macos15.4 -sdk "$SDK" -O -parse-as-library -module-name FlyFUSENTFS -application-extension -import-objc-header "$F/puente.h" \
    "$F/modulo.swift" "$O/m-$a.o" "$O/n-$a.o" "$N/libntfs-3g/.libs/libntfs-3g.a" -framework FSKit -framework ExtensionFoundation -Xlinker -e -Xlinker _NSExtensionMain -o "$O/modulo-$a"
  swiftc -target $a-apple-macos15.4 -sdk "$SDK" -O -parse-as-library -module-name FlyFUSE "$F/app.swift" -o "$O/app-$a"
}
(set -e; una x86_64) & p1=$!; (set -e; una arm64) & p2=$!; wait $p1; wait $p2
lipo -create "$O"/modulo-{x86_64,arm64} -output "$O/m"; mv -f "$O/m" "$M/Contents/MacOS/FlyFUSENTFS"; lipo -create "$O"/app-{x86_64,arm64} -output "$O/a"; mv -f "$O/a" "$A/Contents/MacOS/FlyFUSE"   # ficheros nuevos: no se pisa uno en marcha
cp "$F/Info-app.plist" "$A/Contents/Info.plist"; mkdir -p "$A/Contents/Resources"; cp "$F/../recursos/FlyFUSE.icns" "$A/Contents/Resources/"; cp "$F/Info-modulo.plist" "$M/Contents/Info.plist"; plutil -lint -s "$A/Contents/Info.plist" "$M/Contents/Info.plist"
[ -n "$FLYFUSE_FIRMA" ] && [ -f "$FLYFUSE_PERFIL" ] || { echo "Preparada SIN firmar: $A"; exit 0; }
cp "$FLYFUSE_PERFIL" "$M/Contents/embedded.provisionprofile"
security cms -D -i "$FLYFUSE_PERFIL" > "$O/perfil.plist" 2>/dev/null
v() { /usr/libexec/PlistBuddy -c "Print :Entitlements:$1" "$O/perfil.plist"; }
for q in modulo app; do cp /dev/null "$O/$q.ent"; plutil -create xml1 "$O/$q.ent"; plutil -insert 'com\.apple\.security\.app-sandbox' -bool true "$O/$q.ent"; done
plutil -insert 'com\.apple\.developer\.fskit\.fsmodule' -bool true "$O/modulo.ent"
plutil -insert 'com\.apple\.application-identifier' -string "$(v com.apple.application-identifier)" "$O/modulo.ent"
plutil -insert 'com\.apple\.developer\.team-identifier' -string "$(v com.apple.developer.team-identifier)" "$O/modulo.ent"
codesign --force --timestamp=none --options runtime --sign "$FLYFUSE_FIRMA" --entitlements "$O/modulo.ent" "$M"
codesign --force --timestamp=none --options runtime --sign "$FLYFUSE_FIRMA" --entitlements "$O/app.ent" "$A"
codesign --verify --deep --strict "$A" && echo "Firmada y comprobada: $A"

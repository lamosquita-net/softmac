#!/bin/bash
# Módulo de ext2/3/4 para el Finder. Sin nada: lo compila aparte, SIN firmar, en build/fskit-obj/ext. No toca FlyFUSE.app.
#   FLYFUSE_FIRMA=<huella> FLYFUSE_PERFIL_EXT=<fichero .provisionprofile>   además lo firma, lo mete en FlyFUSE.app y firma la app por fuera.
# El módulo de NTFS se queda como está. Antes de meterlo no puede haber ningún volumen de FlyFUSE montado.
set -eo pipefail
F=$(cd "$(dirname "$0")" && pwd); B=$(cd "$F/../.." && pwd)/build; A=$B/FlyFUSE.app; O=$B/fskit-obj/ext; M=$O/FlyFUSEEXT.appex; ID=net.lamosquita.flyfuse.ext; mkdir -p "$M/Contents/MacOS"; SDK=$(xcrun --show-sdk-path)
una() { a=$1; C="clang -arch $a -mmacosx-version-min=15.4 -isysroot $SDK -O2 -Wall -Wno-misleading-indentation -Wno-unreachable-code -DFLYEXT ${FLYTRAZA:+-DFLYTRAZA} ${FLYMIDE:+-DFLYMIDE} -I$F/../nucleo -c"
  $C -std=gnu11 -fobjc-arc "$F/FlyFUSENTFS.m" -o "$O/m-$a.o"; $C -std=gnu11 "$F/../nucleo/motor_ext.c" -o "$O/x-$a.o"; $C -std=gnu11 "$F/../nucleo/ext4_hash.c" -o "$O/h-$a.o"
  swiftc -target $a-apple-macos15.4 -sdk "$SDK" -O -parse-as-library -module-name FlyFUSEEXT -application-extension -import-objc-header "$F/puente.h" \
    "$F/modulo.swift" "$O/m-$a.o" "$O/x-$a.o" "$O/h-$a.o" -framework FSKit -framework ExtensionFoundation -framework CoreFoundation -Xlinker -e -Xlinker _NSExtensionMain -o "$O/modulo-$a"; }
(set -e; una x86_64) & p1=$!; (set -e; una arm64) & p2=$!; wait $p1; wait $p2
lipo -create "$O"/modulo-{x86_64,arm64} -output "$O/m"; mv -f "$O/m" "$M/Contents/MacOS/FlyFUSEEXT"; cp "$F/Info-ext.plist" "$M/Contents/Info.plist"; plutil -lint -s "$M/Contents/Info.plist"
[ -n "$FLYFUSE_FIRMA" ] && [ -f "$FLYFUSE_PERFIL_EXT" ] || { echo "Compilado SIN firmar: $M"; exit 0; }
security cms -D -i "$FLYFUSE_PERFIL_EXT" > "$O/perfil.plist" 2>/dev/null; v() { /usr/libexec/PlistBuddy -c "Print :Entitlements:$1" "$O/perfil.plist"; }
case $(v com.apple.application-identifier) in *.$ID) ;; *) echo "PARADO: ese perfil no es de $ID"; exit 1;; esac
[ "$(v com.apple.developer.fskit.fsmodule)" = true ] || { echo "PARADO: al identificador le falta «FSKit Module»"; exit 1; }
mount | grep -E 'flyntfs|flyext' && { echo "PARADO: hay volúmenes de FlyFUSE montados"; exit 1; }
cp "$FLYFUSE_PERFIL_EXT" "$M/Contents/embedded.provisionprofile"
for q in modulo app; do plutil -create xml1 "$O/$q.ent"; plutil -insert 'com\.apple\.security\.app-sandbox' -bool true "$O/$q.ent"; done; plutil -insert 'com\.apple\.developer\.fskit\.fsmodule' -bool true "$O/modulo.ent"
for k in com.apple.application-identifier com.apple.developer.team-identifier; do plutil -insert "$(echo $k | sed 's/\./\\./g')" -string "$(v $k)" "$O/modulo.ent"; done
codesign --force --timestamp=none --options runtime --sign "$FLYFUSE_FIRMA" --entitlements "$O/modulo.ent" "$M"
D=$A/Contents/Extensions/FlyFUSEEXT.appex; mkdir -p "$B/apartado"; [ -d "$D" ] && mv "$D" "$B/apartado/FlyFUSEEXT-$(date +%H%M%S).appex"; ditto "$M" "$D"
codesign --force --timestamp=none --options runtime --sign "$FLYFUSE_FIRMA" --entitlements "$O/app.ent" "$A"
codesign --verify --deep --strict "$A" && echo "Firmada y comprobada: $A"

#!/bin/bash
# Firma una FlyFUSE.app ya hecha con hacer-app.sh. No la abre, no la registra y no la envía.
#   FLYFUSE_FIRMA=<huella> FLYFUSE_PERFIL=<ntfs> FLYFUSE_PERFIL_EXT=<ext> [SELLO=--timestamp] firmar-app.sh carpeta/FlyFUSE.app
# El sello de tiempo se pide a un servidor de Apple: hace falta para notarizar, no para probar.
set -eo pipefail; A=$1; T=$(mktemp -d); K=(codesign --force ${SELLO:---timestamp=none} --options runtime --sign "$FLYFUSE_FIRMA"); B=/usr/libexec/PlistBuddy
uno(){ local m=$A/Contents/Extensions/$1.appex id=$2 pf=$3 e=$T/$1.ent; security cms -D -i "$pf" > $T/p.plist 2>/dev/null; v(){ $B -c "Print :Entitlements:$1" $T/p.plist; }
 case $(v com.apple.application-identifier) in *.$id) ;; *) echo "PARADO: el perfil no es de $id"; exit 1;; esac; [ "$(v com.apple.developer.fskit.fsmodule)" = true ]; [ "$(plutil -extract CFBundleIdentifier raw "$m/Contents/Info.plist")" = $id ]
 cp "$pf" "$m/Contents/embedded.provisionprofile"; plutil -create xml1 $e; plutil -insert 'com\.apple\.security\.app-sandbox' -bool true $e; plutil -insert 'com\.apple\.developer\.fskit\.fsmodule' -bool true $e
 for k in com.apple.application-identifier com.apple.developer.team-identifier; do plutil -insert "$(echo $k | sed 's/\./\\./g')" -string "$(v $k)" $e; done; "${K[@]}" --entitlements $e "$m"; }
uno FlyFUSENTFS net.lamosquita.flyfuse.ntfs "$FLYFUSE_PERFIL"; uno FlyFUSEEXT net.lamosquita.flyfuse.ext "$FLYFUSE_PERFIL_EXT"
plutil -create xml1 $T/app.ent; plutil -insert 'com\.apple\.security\.app-sandbox' -bool true $T/app.ent; "${K[@]}" --entitlements $T/app.ent "$A"; codesign --verify --deep --strict "$A" && echo "Firmada y comprobada"

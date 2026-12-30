#!/bin/bash
# Notariza el paquete ya firmado, le pega el comprobante, hace el DMG, lo firma y lo notariza.   FLYFUSE_FIRMA=<huella> PERFIL_NOTARIO=<perfil del llavero> notarizar.sh versión
# Envía los ficheros a Apple: no publica nada.
set -eo pipefail; F=$(cd "$(dirname "$0")" && pwd); B=$F/../../build; V=$1; P=$B/FlyFUSE-$V.pkg; D=$B/FlyFUSE-$V.dmg; [ ! -e "$D" ] || { echo "ya existe $D"; exit 1; }
envia(){ xcrun notarytool submit "$1" --keychain-profile "$PERFIL_NOTARIO" --wait --timeout 40m --output-format json | tee /dev/stderr | grep -q '"status" *: *"Accepted"'; xcrun stapler staple "$1"; }
pkgutil --check-signature "$P" >/dev/null; envia "$P"; T=$(mktemp -d); cp "$P" "$T/"; cp "$F/leeme.txt" "$T/Léeme.txt"; cp "$F/../recursos/LICENCIA.txt" "$T/Licencia.txt"
hdiutil create -quiet -volname "FlyFUSE $V" -srcfolder "$T" -fs HFS+ -format UDZO "$D"; codesign --timestamp -s "$FLYFUSE_FIRMA" "$D"; envia "$D"
spctl -a -t install -v "$P" 2>&1 | head -2; spctl -a -t open --context context:primary-signature -v "$D" 2>&1 | head -2; shasum -a 256 "$D"

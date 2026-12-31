#!/bin/bash
# El paquete «lite» no trae las fuentes de las bibliotecas que Linux suele poner aparte. Se traen por carpetas, en el
# commit exacto de DEPS de la 116, sin pisar nada de lo que hay. Uso: completar-lite.sh <base> <carpeta donde archivar>
set -eu
B=$1; A=$2; S=$B/${ARBOL:-arbol}/src; H=$B/bajadas/herr; G=https://chromium.googlesource.com
TAG=refs/tags/116.0.5845.188
traer() { # <nombre> <repo> <commit> <subcarpeta o -> <destino en src>
  local f=$H/$1.tar.gz u
  [ "$4" = - ] && u="$G/$2/+archive/$3.tar.gz" || u="$G/$2/+archive/$3/$4.tar.gz"
  [ -s "$f" ] || { curl -fsS -o "$f.p" "$u"; mv "$f.p" "$f"; sleep 1; }
  mkdir -p "$S/$5"; tar -xkzf "$f" -C "$S/$5" 2>/dev/null || true
  grep -q "herramientas/$1.tar.gz" "$A/ORIGEN.txt" || { cp "$f" "$A/herramientas/"; echo "herramientas/$1.tar.gz  $u" >> "$A/ORIGEN.txt"
    (cd "$A/herramientas" && shasum -a 256 "$1.tar.gz" >> SHA256.txt); }
}
I=e8c3bc9ea97d4423ad0515e5f1c064f486dae8b1
traer icu-e8c3bc9e-common chromium/deps/icu.git $I source/common third_party/icu/source/common
traer icu-e8c3bc9e-i18n chromium/deps/icu.git $I source/i18n third_party/icu/source/i18n
traer icu-e8c3bc9e-datos chromium/deps/icu.git $I common third_party/icu/common
traer libjpeg_turbo-aa4075f1 chromium/deps/libjpeg_turbo.git aa4075f116e4312537d0d3e9dbd5e31096539f94 - third_party/libjpeg_turbo
traer freetype-3829fdaa-src chromium/src/third_party/freetype2.git 3829fdaae5f12590f93807e9bcb866be131a201a src third_party/freetype/src/src
traer freetype-3829fdaa-include chromium/src/third_party/freetype2.git 3829fdaae5f12590f93807e9bcb866be131a201a include third_party/freetype/src/include
traer freetype-3829fdaa-builds chromium/src/third_party/freetype2.git 3829fdaae5f12590f93807e9bcb866be131a201a builds/unix third_party/freetype/src/builds/unix
traer libxml-116-src chromium/src $TAG third_party/libxml/src third_party/libxml/src
blob() { [ -s "$S/$4" ] || { mkdir -p "$(dirname "$S/$4")"; curl -fsS "$G/$1/+/$2/$3?format=TEXT" | base64 -D > "$S/$4"; sleep 1; }; }
traer freetype-116-include chromium/src $TAG third_party/freetype/include third_party/freetype/include
traer snappy-116-mac chromium/src $TAG third_party/snappy/mac third_party/snappy/mac
traer gtm-42b12f10 external/github.com/google/google-toolbox-for-mac.git 42b12f10cd8342f5cb41a1e3e3a2f13fd9943b0d - third_party/google_toolbox_for_mac/src
traer snappy-c9f9edf6 external/github.com/google/snappy.git c9f9edf6d75bb065fa47468bf035e051a57bec7c - third_party/snappy/src
traer icu-e8c3bc9e-stubdata chromium/deps/icu.git $I source/stubdata third_party/icu/source/stubdata
blob chromium/deps/icu.git $I source/stubdata/stubdata.cpp third_party/icu/source/stubdata/stubdata.cpp
grep '/content/test/data/' "$B/registros/faltan.txt" 2>/dev/null | sed 's#^\.\./\.\./##' | while read -r f; do blob chromium/src $TAG "$f" "$f"; done
for f in web_ui_managed_interface_test.html web_ui_managed_interface_test.js web_ui_mojo_test.html web_ui_mojo_test.js web_ui_mojo_ts_test.html web_ui_mojo_native.html web_ui_mojo_native.js; do
  blob chromium/src $TAG content/test/data/$f content/test/data/$f; done
# Iconos de Leo: solo los dibujos y colores, de la copia local de b2-porte-mac (otra versión que la de package.json).
LEO=$HOME/proyectos/b2-porte-mac/src/brave/node_modules/@brave/leo; D=$S/brave/node_modules/@brave/leo
[ -d "$D/icons-skia" ] || { mkdir -p "$D/tokens"; cp -cR "$LEO/icons-skia" "$D/"; cp -cR "$LEO/tokens/skia" "$D/tokens/"; }
ls -l "$H" | awk '{print $5,$9}'

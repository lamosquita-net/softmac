#!/bin/bash
# Baja los datos que leen las pruebas de content_unittests y que no vienen en el código de la 116 (3,7 MB, del repositorio público de Chromium).
# En la 156 parte ya no existe y el resto ha cambiado. Uso: datos-content.sh <carpeta>; luego, DATOS_CONTENT=<carpeta>/content-test-data bash lote.sh …
set -eu
D=$1; V=${V:-116.0.5845.188}; U=https://chromium.googlesource.com/chromium/src/+archive/refs/tags/$V/content/test/data; mkdir -p "$D/tgz"
for d in attribution_reporting aggregation_service browsing_topics cache_storage first_party_sets interest_group private_aggregation sxg mac loader; do
  [ -s "$D/tgz/$d.tgz" ] || { curl -sS -f --max-time 120 -o "$D/tgz/$d.tgz" "$U/$d.tar.gz"; sleep 1; }
  mkdir -p "$D/content-test-data/$d"; tar xzf "$D/tgz/$d.tgz" -C "$D/content-test-data/$d"
done

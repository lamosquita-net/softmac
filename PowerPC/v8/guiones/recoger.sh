#!/bin/bash
# recoger.sh loteN: copia a lotes/ las salidas que trae $ENTREGAS/loteN-resultados.tgz
set -e; . "$(dirname "$0")/entorno.sh"; cd $G5V8; V=$ENTREGAS/$1-vuelta; mkdir -p $V; tar xzf $ENTREGAS/$1-resultados.tgz -C $V
for s in $(find $V -type d -name salida); do d=lotes/$(basename $(dirname $s)); [ -d $d ] && cp -R $s/ $d/salida/ && echo "recogido $d"; done

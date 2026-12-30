#!/bin/bash
# Deja listas las fuentes en $G5V8: Node 24.22.3 (de ahí sale V8 13.6.233.17), powerpc-ports ff1d2c3b y las pruebas de la etiqueta oficial.
# Espera los dos primeros en $G5/descargas (los baja PowerPC/cadena/montar.sh). $G5V8/guiones debe apuntar a esta carpeta.
set -e; . "$(dirname "$0")/entorno.sh"; mkdir -p $G5V8/{ports,node,src,logs,descargas,v8-oficial}; cd $G5V8
T=v8-13.6.233.17.tar.gz; S=9d5c441ffed186900a35287b7620dbe7918bde2679a185aba79a332b57e38925
[ -f descargas/$T ] || curl -fsSL -A curl -o descargas/$T https://codeload.github.com/v8/v8/tar.gz/refs/tags/13.6.233.17
echo "$S  descargas/$T" | shasum -a 256 -c
echo "48ca3aa8a9b02133356922ef4fc80200e00598c80a4ef446f7c39a459222593d  $G5/descargas/node-v24.22.3.tar.xz" | shasum -a 256 -c
tar xzf descargas/$T -C v8-oficial --strip-components=1; /usr/bin/patch -s -p1 -d v8-oficial < guiones/../pruebas/pruebas-32bits-ppc.patch
tar xzf $G5/descargas/powerpc-ports-ff1d2c3b.tar.gz -C ports --strip-components=1
tar xJf $G5/descargas/node-v24.22.3.tar.xz -C node --strip-components=1
[ -d src/v8 ] || { cp -Rc node/deps/v8 src/v8; bash guiones/aplicar-parches.sh $G5V8/src $G5V8/ports/lang/v8-13.6/files | tee logs/parches.txt
  # Los nuestros. PROPIOS=no deja la V8 pública tal cual.
  [ "$PROPIOS" = no ] || for p in guiones/../parches/*.patch; do /usr/bin/patch -p1 --no-backup-if-mismatch -d src < $p; done; }

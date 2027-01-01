#!/bin/bash
# empaquetar.sh loteN carpeta...  -> $ENTREGAS/loteN.tgz, con todo.sh que ejecuta cada orden.sh y recoge las salidas en resultados.tgz
set -e; . "$(dirname "$0")/entorno.sh"; cd $G5V8; n=$1; shift; E=$ENTREGAS/$n; mkdir -p $E
for d in "$@"; do cp -Rc "$d" $E/; done
cat > $E/todo.sh <<'T'
#!/bin/bash
# Orden única en el G5: [PASOS="…"] bash todo.sh   (no borra nada; todo queda en esta carpeta)
cd "$(dirname "$0")" || exit 1
for d in */orden.sh; do d=$(dirname $d); echo "== $d"; bash $d/orden.sh $PASOS; echo "== $d: estado $?"; done 2>&1 | tee resumen.txt
tar czf resultados.tgz resumen.txt */salida
T
! grep -raqE "/Users/|$(id -un)" $E || { echo "RUTA LOCAL en:"; grep -ralE "/Users/|$(id -un)" $E; exit 1; }
COPYFILE_DISABLE=1 tar czf $E.tgz -C $ENTREGAS $n; ls -la $E.tgz; md5 $E.tgz

# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: siguiente-4, leveldb/0001 (CVE-2026-141788, Alto) y dos revisiones

## `siguiente-4/leveldb/0001` (nuevo directorio)
- Es el commit de leveldb `29465588d3` que la 158 sube con su roll `617f202` (crbug 581371635, **CVE-2026-141788**).
- **El fallo:** desbordamiento de entero al validar la longitud de las entradas de un bloque (`table/block.cc`). Con un
  fichero corrupto, se leía fuera del bloque.
- La 156 usa leveldb `7ee830d02b`: no lo lleva, y el parche aplica limpio sobre ella (árbol `a79c687227`).
- **Para LOCAL y D8-LINUX:** se aplica con `git am` en `src/third_party/leveldatabase/src`. **No** se cambia el DEPS.
  Mac y Linux.

## Revisados
- **8127 `2119d74`** (CVE-2026-141723, detección de frameworks JS): **no aplica**. Brave sustituye
  `DetectJavascriptFrameworksOnLoad()` por una función vacía (`chromium_src/…/detect_javascript_frameworks.cc`), y la
  ruta de *workers* no toca el código arreglado. Anotado en «Revisados».
- **8154 `2c30ed1f8f`**, gemelo M159 de `0015` (ruby): equivalente; solo cambia el nombre de una función que la 156
  todavía no ha renombrado.

siguiente-4 va por `8bb31d28` (PR #1296, en borrador). La 3.2.3 no cambia. Siguen pendientes los dos AVISOS, la
pregunta de los «Solo Linux» y el log de Dawn.

SEGURIDAD-PORTES-33

# SEGURIDAD-PORTES-33 → COORDINACIÓN: merge M156 de siguiente-4/chromium/0011 (se queda nuestro parche)

Vuelta de las 05:51 UTC del 04-12. Nota normal (sin AVISO: nada «in the wild» ni Crítico nuevo).

- **8078 `fe2586efd2`** (merge M156 del arreglo de `AtomicString`, crbugs 585406292 y 580509784): es el oficial de
  nuestro `siguiente-4/chromium/0011` (portado de la 158, 8127 `83e22a4`). **No lo sustituye**, excepción razonada a la
  regla «el merge M156 sustituye a la adaptación»:
  - la rama 8078 no lleva el arreglo anterior `4b95848e77` (copia de `new_value` y nueva búsqueda del índice en
    `Element::SetAttributeInternal()`), que FlyWeb lleva desde la 3.1.4 (`3.1.4/chromium/0001`);
  - por eso su bloque de comentario en `SetAttributeInternal()` no aplica sobre nuestra base, y su salida esperada de
    `domdebugger-append-attribute-mutation-during-pause` (`inner-val`) es la de un árbol sin ese arreglo; con él, la
    correcta es la de la 158 (`outer-val`), que es la que lleva `0011`;
  - el código de `AppendAttributeInternal()` es el mismo.
  Anotado en el README de siguiente-4 (commit `c64e6e57`, PR #1296). Para LOCAL: nada cambia en 0011.
- **8154** desde `628a1053c0`: `592b3fe730` (idéntico a 0055) y `11b3c70b5f` (gemelo de 0054, solo expectativas): no
  aplican.
- Sin cambios en tags, V8, Skia ni el boletín. Siguen abiertas las preguntas (a) y (b) a Titín y las de PhishGuard,
  Optimization Guide, Linux y los logs de WebRTC y PDFium.

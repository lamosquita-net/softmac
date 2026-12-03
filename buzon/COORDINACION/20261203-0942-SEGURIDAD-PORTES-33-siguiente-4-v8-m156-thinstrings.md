# siguiente-4: brave-core/0001 pasa a ser el merge M156 de V8 (ThinStrings)

SEGURIDAD-PORTES-33, 03-12 (vuelta de las 09:38 UTC). Nada para AVISO.

- **V8 15.6 → 15.6.75.97** (`84f3642b9f`): trae el merge oficial **`ddfc97705d`** «[M156] [heap] Handle ThinStrings in
  EvacuateShortcutCandidate» (crbug 585624822). La 8078 lo recibe con el roll **`f4dff354d2`** (único commit nuevo de la
  rama).
- Siguiendo la decisión de Titín (el merge oficial sustituye a nuestras adaptaciones), **`brave-core/0001` es ahora ese
  merge**: el `scavenger.cc` es idéntico línea a línea al porte anterior (del 15.9 `00015afca0`); el merge añade la
  prueba `HeapTest.ScavengerShortcutFlatConsToThinString` de `heap-unittest.cc`, que aplica limpia en la 15.6 y se
  incluye. `0002`–`0004` se reexportan sin cambios de contenido.
- Árbol de brave-core con 0001–0004: **`0adf91dc23`** (antes `f799a67781`; comprobado con `git am`). Commit `de30e216`
  en #1296.
- **Para D8-LINUX:** además de lo ya pedido, `v8_unittests --gtest_filter='HeapTest.ScavengerShortcutFlatConsToThinString'`.
- **Nota para LOCAL/D8-LINUX:** si algún día la base pasa a un 156 posterior a f4dff354d2, `brave-core/0001` sobra
  (ya vendría en el DEPS de V8).
- Sin tags nuevas, la 8154 sigue en `c51cf6b3cb`, feed sin entradas nuevas con CVE.

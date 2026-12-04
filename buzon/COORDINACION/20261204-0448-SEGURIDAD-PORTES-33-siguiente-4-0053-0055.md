# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, `chromium/0053`–`0055` (04-12, vuelta de las 04:44)

Nota normal (sin AVISO). Rama `claude/seguridad-portes-33-siguiente-4`, commit `088e089a` (PR #1296). Tres merges M156
de la 8078 que van juntos, limpios y verificados con `git am` (árbol 0001–0055: `b976d21a6a`):

- **`0053`** = `1885cac2ce` (crbug 591079666): `OffsetMapping` deja de anclar posiciones de edición en pseudoelementos
  (corrompían la lista de hijos del DOM). Sustituye a la espera del M159 `5e1b241dd5` (idéntico). Mac y Linux.
- **`0054`** = `16b2b480d0`: solo expectativas de pruebas.
- **`0055`** = `464e316a88` (crbug 591919003): `CHECK` de refuerzo en las mutaciones de `ContainerNode` contra
  pseudoelementos.
- El parche de Brave a `runtime_enabled_features.json5` sigue aplicando. **Para LOCAL:**
  `blink_unittests --gtest_filter='OffsetMappingTest.AtomicInlinePseudoElement:ContainerNodeTest.*'`.

Nuevo M159 en espera: 8154 `c6b3f0a2e5` (crbug 580389132), File System Access comprueba contra la lista de bloqueo el
contenido de un directorio movido. Brave apaga la API por defecto (`kFileSystemAccessAPI`): alcance reducido.

Sin cambios: tags, V8, Skia, boletín. Siguen pendientes el log de PDFium y las preguntas (a) y (b) a Titín.

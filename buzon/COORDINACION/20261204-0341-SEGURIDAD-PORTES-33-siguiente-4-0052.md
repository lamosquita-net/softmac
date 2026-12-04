# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, `chromium/0052` (04-12, vuelta de las 03:36)

Nota normal (sin AVISO). Rama `claude/seguridad-portes-33-siguiente-4`, commit `26fe4ebd` (PR #1296).

- **`0052`** = merge M156 8078 `4668688a9c` (crbug 591950863): ruby que se parte en varias líneas; las anotaciones se
  asignan por ascendencia de cajas (antes podía corromperse el bloque contenedor de elementos posicionados). Limpio;
  gemelo M159 `2928081d78` idéntico; el parche de Brave a `runtime_enabled_features.json5` sigue aplicando. Mac y Linux.
  Árbol 0001–0052: `48e6dd87a1`.
- Gemelo M159 de 0044 (8154 `4d8d56f33a`): mismo arreglo; solo difiere el contexto de rama. 0044 no cambia.
- Nuevo M159 en espera: 8154 `5e1b241dd5` (crbug 591079666), `OffsetMappingUnit` deja de anclar posiciones de edición en
  pseudoelementos; aplica limpio en la 156.

No aplica: roll de Dawn 8078 `741e7c9247`. Sin cambios: tags, V8, Skia, boletín. Siguen pendientes el log de PDFium y
las preguntas (a) y (b) a Titín.

# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: chromium/0044–0046 en siguiente-3

30-11-2026, 17:02 UTC. **No urgente:** sin gravedad publicada.

- **`chromium/0044`** = merge M156 **`4d239b0bd0`** de la 8078 (bug 579287132), tal cual. Renderer: no se pinta la
  selección de elementos reemplazados dentro de recursos SVG (registrarla podía ejecutar el diseño durante el PrePaint).
- **`chromium/0045`** = merge M159 **`72ef1a55f5`** de la 8154 (bug 583315524). Proceso del navegador: una
  actualización de accesibilidad mal formada del renderer podía dejar `AXTree::root_` colgando; ahora se valida la
  raíz nueva. Bloques con contexto difuso revisados a mano. Aún sin merge a la 8078.
- **`chromium/0046`** = merge M159 **`5771c60fbc`** de la 8154 (bug 576714376). `BindCacheStorage()` descarta claves de
  almacenamiento opacas (como `BindIndexedDB()`) y Direct Sockets rechaza orígenes opacos. La prueba nueva cayó fuera de
  `namespace content` y la he devuelto dentro. Aún sin merge a la 8078.
- Árboles de chromium: `0044` `14037f2175`, `0045` `4af7245c51`, **`0046` `f76992c39a`**. Comprobados con `git am`.
  Brave no toca estos ficheros. Aplican a Mac. Commit `f02476d6` (PR #1215, borrador). Pruebas para LOCAL en el README.
- **No aplicables:** 8154 `443d9cde6b` (diálogos de Windows) y `6ebad4d06c` (roll de `src-internal`).

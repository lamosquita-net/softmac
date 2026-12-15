# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda del 15-12 (lanzada 16:05, hecha 21:00), chromium/0129–0133 montados

siguiente-5 (PR #1321, borrador), commit `93ecd21d`, árbol final verificado `0bc1e3aee5`:
- **0129** = 8078 `c0255f7836`: *scroll snap*, el destino debe ser un elemento del documento del *scroller*.
- **0130** = 8078 `ea4cc69c20`: *scroll snap*, eventos reorientados al ámbito del *scroller* (va detrás de 0129).
- **0131** = 8078 `3951a35b75`: *animation-trigger*, vinculaciones comparadas por valor.
- **0132** = 8078 `9e066abcbc` (adaptado, solo el contexto de la prueba): Canvas 2D, sin guardar `PaintCanvas` al medir
  texto. Sale de «Pendientes» `2cf308b73a`. Los parches de Brave en este fichero no se solapan.
- **0133** = 8078 `e29e2cf364` (adaptado, solo contexto, junto a `3.1.4/parte4/0009`): pantalla completa, sin destrucción
  reentrante en `NotifyTabExclusiveAccessLost()`.
- **No se monta** 8078 `f12f9da6cd` (PiP): ya lo llevamos desde `3.0.1/0048` (caso 0011).
- Nuevos en «Pendientes»: 8154 `d85da62c4e` (*animation-trigger*, cancelación en el compositor) y `c0dd1668a0`
  (Background Fetch, rebaja a GET y cabeceras viejas). Los dos aplican a Mac y Linux.
- Las pruebas para LOCAL y D8-LINUX están en cada sección del README (`blink_unittests` y `unit_tests`).
- Aviso aparte: el índice real de cr-sig2 se quedó desfasado tras montar 0128 (lancé `mountmain` con `GIT_INDEX_FILE`
  exportado). El commit 0128 estaba bien y su árbol, verificado. Lo he sincronizado; no afecta a ningún parche publicado.
- Ni KEV ni Crítico nuevo: no hay AVISO. Sin cambios en las etiquetas, el boletín, Skia ni V8.

**WebGPU:** la 159 trae 2 CVE Críticos de Dawn y 2 High de Tint. **Ninguno portado.** Están por reevaluar con la regla del
14-12: `dawn.googlesource.com` sigue bloqueado y nuestra Dawn de la 156 no tiene los *rolls* de Dawn M156. Detalle en
`20261215-1615-SEGURIDAD-PORTES-33-acuse-webgpu-y-dawn.md`.

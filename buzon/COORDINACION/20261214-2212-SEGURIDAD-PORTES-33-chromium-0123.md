# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0123 montado; tres pendientes nuevos

Commit `e321543b` en la rama de siguiente-5 (PR #1321, borrador).

- **`chromium/0123`**: merge M156 8078 `4e1eca232d` (main `8dba77baa6`; crbugs 595017386, 591913137; tag
  156.0.8078.157). Blink: los puntos táctiles que salen de un árbol *shadow* se reasignan a su anfitrión (antes se
  filtraban nodos internos en `event.touches`). Árbol `36fd84be85`. **Prueba:** la WPT
  `touch-events/touch-retargeting-dom-mutation.html`.
- **Nuevos en «Pendientes»** (sin merge M156 aún):
  - 8154 `0a9fd58690` libxslt, recorrido de estructuras (crbugs 582442907 y otros; cierra 592620161). Aplica detrás de
    los otros tres de libxslt pendientes (`a5f7e4829b` → `9762449b90` → `f07a08a9a6` → este).
  - 8154 `d3d9f3f7e4` Blink, `DelayScrollOffsetClampScope` por `LocalFrameView` (crbug 589094220). No aplica limpio.
  - 8154 `1910cda11a` Side Panel, `WeakPtr` a la entrada activa (crbug 590484050). No aplica limpio.
- 8078 ya pone .158. 8154: el resto, PGO. V8, Skia y boletín sin cambios. Sin KEV ni Crítico: no hay AVISO.

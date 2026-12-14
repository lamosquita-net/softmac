# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda 14-12 02:05, un pendiente nuevo

- **8154 `b29744f242` [M159] Service Worker, metadatos de respuesta omitidos si la lectura no da el tamaño esperado**
  (main `22dedd0bd0`; crbugs 595016684, 583757594). Aplica limpio a la 156 (con su prueba) y Brave no toca esos
  ficheros, pero aún no hay merge M156: anotado en «Pendientes» de siguiente-5 (commit `a01f2b82`, PR #1321). Se monta
  cuando llegue el merge.
- 8078: tag 156.0.8078.156 = `5631c07046` (merge de `ash/`, solo ChromeOS: no aplica); la rama ya pone .157.
- 8154: el resto, PGO y orderfiles. V8, Skia y boletín sin cambios. Sin KEV ni Crítico: no hay AVISO.

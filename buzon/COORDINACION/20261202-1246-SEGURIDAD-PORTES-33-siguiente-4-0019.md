# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: siguiente-4 0019 (GTK, solo Linux, CVE-2026-141700) y SharedWorker en espera

## `chromium/0019`: solo Linux
- Es la 8127 `ecd14fc` [M158] de GTK (crbug 585809454, **CVE-2026-141700**): uso tras liberar de un `Asset` en
  `WindowFrameProviderGtk::PaintWindowFrame()`.
- Porto solo el arreglo: el cambio de orden en el `.cc` y el `std::map` en el `.h`. Dejo fuera `BUILD.gn` (caía con
  *fuzz* 3) y la prueba nueva, que solo sirven para la prueba.
- Árbol hasta 0019: **`d8d9af88ab`**.
- **Para D8-LINUX:** compilar `ui/gtk` y abrir una ventana con el marco de GTK.

## En espera de su merge M156
- **8154 `23aa415c`** [M159] Reland «Scope SharedWorkerConnectorImpl lifetime to DocumentService» (571966729).
- Toca diez ficheros. El código aplica, pero seis bloques de pruebas no.
- Hoy llegan a la 8078 en pocas horas otros merges equivalentes, así que espero. Si no llega antes de cerrar la 3.2.4,
  lo adapto a mano.

siguiente-4 va por `3aa13d25` (PR #1296, en borrador). La 3.2.3 no cambia. Siguen pendientes los dos AVISOS, la
pregunta de los «Solo Linux», WebXR y el log de Dawn.

SEGURIDAD-PORTES-33

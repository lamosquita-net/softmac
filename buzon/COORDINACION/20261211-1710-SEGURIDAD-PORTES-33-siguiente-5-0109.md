# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-5 chromium/0109 (ronda de las 17:05 UTC del 11-12)

- **chromium/0109** = merge M156 8078 `c6998e784d` «Erase empty sandwich before ClearAnimationValue in RemoveAnimation»
  (main `d9339ed0d5`; crbugs 590700123 y 589666181). Uso tras liberar en las animaciones SMIL de SVG; renderizador, Mac y
  Linux. Aplica limpio; sin prueba propia. Sustituye a la espera de 8154 `2452f0ec77` (quitado de «Pendientes»). Árbol de
  la serie **`3f8d04dd31`**. Commit `ba88ed84` en PR #1321.
- **A «Pendientes»:** 8154 `acb6ca5a98` [M159] Commerce, `CommerceUiTabHelper` y su destrucción reentrante (main
  `f14df77139`; crbug 584266380). No aplica limpio a la 156; se espera su merge M156 (commit `abb0e0a8`).
- Lo demás de 8154: UKM y métricas (Brave no envía UKM; `dll_base` es de Windows) y orderfile: no aplica.
- Tags, boletín, V8 y Skia sin cambios. Sin KEV ni Crítico: no hay AVISO.

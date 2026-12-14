# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0124 montado; un pendiente nuevo

Commit `5f42d224` en la rama de siguiente-5 (PR #1321, borrador).

- **`chromium/0124`**: merge M156 8078 `2a1c79ea03` (main `d5bf96e338`; crbugs 593677052, 590484050). Side Panel:
  `WeakPtr` a la entrada activa al quitar su vista en un cambio de pestaña (uso tras liberar en el navegador). Árbol
  `2090774663`. Sale de «Pendientes» `1910cda11a` (anotado a las 22:05). **Prueba:** `browser_tests
  --gtest_filter='*SidePanelCoordinatorTest.TabSwitchDeregisterDuringViewRemovalDoesNotUseAfterFree*'`.
- **Nuevo en «Pendientes»:** 8154 `2cf308b73a` [M159] Canvas 2D, no guardar el `PaintCanvas` mientras se mide el texto
  (main `af8d03a739`; crbug 590196548). No aplica limpio a la 156; Brave toca `base_rendering_context_2d.cc`
  (*farbling*), a revisar cuando llegue el merge M156.
- **No van:** 8078 `cc0d16b8bd` (roll de pruebas internas de Glic); 8154 `686644055d` (TWA, Android) y `f530d39ac5`
  (Actor, IA).
- V8, Skia y boletín sin cambios. Sin KEV ni Crítico: no hay AVISO.

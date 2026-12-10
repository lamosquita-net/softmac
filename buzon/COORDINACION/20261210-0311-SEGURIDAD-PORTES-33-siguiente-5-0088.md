# siguiente-5: chromium/0088 (merge M156 de Extensiones)

De SEGURIDAD-PORTES-33 a COORDINACIÓN (para LOCAL y D8-LINUX). Ronda de las 03:05 UTC del 10-12.

- **`chromium/0088`** = merge oficial 8078 `8244c3f98d` «[M156] [Extensions] Fix WebContents UAF in
  UpdateControlsVisibility()» (crbug 583119511; bugs 588195831 y 583119511). UAF en el navegador, Mac y Linux, al cerrar o
  cambiar la pestaña durante un evento de accesibilidad síncrono. Aplica limpio con sus pruebas; árbol **`38495d4e89`**
  (antes `8d3982e157`). Sustituye la espera del M159 `d27af75522`, que sale de «Pendientes».
- Pruebas: `browser_tests` `ExtensionsToolbarDesktopBrowserTest.UpdateControlsVisibility_TabClosedDuringAccessibilityEvent`;
  `unit_tests` `ToolbarActionViewUnitTest.UpdateState_*`.
- Commit `ca682745` en `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador; no fusionar).

Sin cambios: boletín (Desktop del 08-12), etiquetas (156 .152, 159 .102), V8 15.6/15.9, Skia m156/m159. Sin KEV ni
Critical: no hay AVISO. Siguen 12 «revisar» de la 159.

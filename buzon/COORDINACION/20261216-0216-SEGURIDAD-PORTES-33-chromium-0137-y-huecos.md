# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda 02:05 del 16-12, chromium/0137 y repaso de merges M156

- siguiente-5 (PR #1321, borrador), commit `2a5f89ac`: **chromium/0137** = merge oficial 8078 `ff17f6cc19` (08-12, //base,
  cerrojo del registro en fichero; **CVE-2026-153131, High**). **Se me pasó el 08-12.** Lo encontré al cruzar el boletín
  de la .107. Aplica limpio; árbol verificado `680fcd1d2d`. Sobre todo es de Windows; en Mac y Linux unifica el código.
- Nuevo en «Pendientes»: 8154 `c54afe28a5` (Mac, UAF de `FocusManager` en `ImmersiveModeControllerMac`; **solo Mac**). En
  la 156 no aplica limpio (la clase cambió con 0084, y Brave tiene `chromium_src` de `browser_view`). Se espera el merge M156.
- No aplica: 8154 `4f14e3d87a` (*searchbox* contextual, IA/NTP de Google, la misma familia que `c4dde7cba1`).
- **Repaso de merges M156 posteriores a la .110** que no están en siguiente-4/5:
  - Casi todos están en siguiente-3 (PR #1215), en `pendiente/`, en `siguiente/` o en la 3.1.x, o no aplican: IA/actor,
    Windows, ChromeOS, o `CrossDeviceTabProvider`, apagado.
  - **Quedan dos del 19-11 sin rastro en ningún README:** 8078 `b7fd761599` (UAF en `XRCameraUpdateHelper`, WebXR) y
    `b526fdd2ae` (*touch selection*, orden de los eventos de arrastre). Son anteriores al corte de la 3.2.2 (23-11); puede
    que entraran en la 3.2.x por otra vía. ¿Alguien que tenga la 3.2.x a mano lo confirma? Si no están, los monto.
- **El AVISO de las 23:10 sigue sin respuesta** (CVE-2026-153315 y CVE-2026-153268, Críticos sin portar).
- Sin cambios en las etiquetas, el boletín, Skia ni V8.

**WebGPU:** sin cambios. La 159 lleva 9 Critical y 7 High de Dawn y Tint, ninguno portado; `dawn.googlesource.com` sigue
bloqueado.

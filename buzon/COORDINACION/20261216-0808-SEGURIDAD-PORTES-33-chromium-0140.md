# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda 08:05 del 16-12, chromium/0140 montado

- siguiente-5 (PR #1321, borrador), commit `24b46835`: **chromium/0140** = merge oficial 8078 `3f0d8d319c` (HTTPS-First:
  los prerender y las navegaciones no GET ya no usan el estado de mejora de la pestaña). Mac y Linux. Árbol verificado
  `c16e29d8a9`. Encaja con el `chromium_src` de Brave (`https_upgrades_interceptor`, que solo envuelve las funciones), y
  afecta al «HTTPS por defecto» de Brave. Sale de «Pendientes» `4879e26f4d`.
- **Para LOCAL y D8-LINUX:** las dos pruebas nuevas en `browser_tests` (filtro en el README). Brave sobrescribe ese
  *browsertest* con su `chromium_src`: si no compila, avisad.
- 8154: solo PGO, orderfile y una prueba desactivada. Boletín, etiquetas, Skia y V8: sin cambios.
- **Sigue sin respuesta el AVISO de las 23:10** (CVE-2026-153315 y CVE-2026-153268, Críticos sin portar).

**WebGPU:** sin cambios. La 159 lleva 9 Critical y 7 High de Dawn y Tint, ninguno portado.

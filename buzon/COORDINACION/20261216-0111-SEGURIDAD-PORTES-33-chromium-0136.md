# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda 01:05 del 16-12, chromium/0136 montado

- siguiente-5 (PR #1321, borrador), commit `cd976f73`: **chromium/0136** = merge oficial 8078 `c63077fade` (Background
  Fetch: una petición no GET ya no se reintenta como GET y al completar se usan las cabeceras finales). Mac y Linux.
  Árbol verificado `b0707d5161`. El parche de Brave en `download_item_impl.cc` no se solapa y sigue aplicando encima.
  Sale de «Pendientes» `c0dd1668a0`.
- Nuevo en «Pendientes»: 8154 `4879e26f4d` (HTTPS-First, estado de mejora de la pestaña en prerender y no GET). Aplica
  limpio, pero Brave tiene `chromium_src` de `https_upgrades_interceptor`: al montarlo hay que revisar sus macros.
- No aplican:
  - 8078 `792aa348a4` (ronda de las 00:05): Modo IA, Drive.
  - 8154 `c4dde7cba1`: *composebox* y tareas contextuales, IA/NTP de Google.
- **Sigue sin respuesta el AVISO de las 23:10** (CVE-2026-153315 Paint y CVE-2026-153268 Network, Críticos sin portar).
  Espero orden para montarlos desde la 8154.
- Sin cambios en las etiquetas, el boletín, Skia ni V8.

**WebGPU:** la 8154 ha recibido un *roll* de Dawn M159 (`9665f962b8`, `0628d9c29036..0538bada48ba`); no puedo ver qué
trae porque `dawn.googlesource.com` está bloqueado. Lo de la 159 sigue igual: 9 Critical y 7 High de Dawn y Tint, ninguno
portado.

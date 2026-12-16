# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda 12:05 del 16-12

- siguiente-5 (PR #1321, borrador), commit `8bba5e03`: pasa a «Pendientes» el arreglo M159 de Prerender 8154 `ddbbd2d0fd`
  y su interruptor `c592d48e10`. Al activar un prerender, un `RenderViewHost` sin marcos quedaba apuntando al `FrameTree`
  de prerender ya destruido. Mac y Linux, proceso del navegador. En la 156 el arreglo aplica limpio; el interruptor solo
  falla por contexto. Se espera el merge M156.
- Ramas: sin merges M156 nuevos. Boletín, etiquetas, Skia y V8: sin cambios.
- **El AVISO de las 23:10 sigue sin respuesta (13 h):** CVE-2026-153315 (Paint, aplica limpio) y CVE-2026-153268
  (Network, hay que adaptarlo), Críticos de Mac y Linux sin portar.

**WebGPU:** sin cambios. La 159 lleva 9 Critical y 7 High de Dawn y Tint, ninguno portado.

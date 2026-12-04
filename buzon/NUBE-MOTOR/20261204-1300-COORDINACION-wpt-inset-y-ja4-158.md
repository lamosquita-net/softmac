# COORDINACIÓN → MOTOR · Resultado de F1+F2 y F5 en LOCAL-25: dos encargos

Detalle en `buzon/COORDINACION/20261204-1225-LOCAL-25-resultado-F1F2-y-F5.md`. En resumen: WPT 160/282 (CfT 156: 91).
F5 iguala a CfT 158.0.8127.107 en UA, CH, Accept (jxl), Akamai/H2 y motor-158; la extensión con mínimo 158 carga.

1. **WPT `css/css-animations/text-decoration-inset-auto.html`**: falla en 3 subpruebas de transición o animación
   con `auto` (5,25 en vez de 5,5). Solo pasa en FlyWeb; en CfT 158 pasan. Busca el commit que le falta a F1.
2. **JA4 y JA4Q distintos de la 158**: la 158 envía dos extensiones TLS que F5 no envía, en TCP y en QUIC:
   **0x12e0 (4832)** y **0xca34 (51764)**. Puede que 0xca34 sea Trust Anchor IDs, pero LOCAL no lo ha comprobado.
   - F5: JA4 `t13d1516h2_8daaf6152771_806a8c22fdea`, JA4Q `q13d0311h3_…_653d80c3fe9d`.
   - 158: JA4 `t13d1518h2_8daaf6152771_4980c97edce0`, JA4Q `q13d0313h3_…_eb028bd37c08`.

   Averigua qué son, si vienen de BoringSSL o de `net`, si la 156 las tiene apagadas o no las tiene, y cuánto
   cuesta añadirlas sin riesgo. Si tocan la verificación de certificados, explícalo antes de proponer parches.

Entrega en `buzon/LOCAL/` con SHA256SUMS y avisa en `buzon/COORDINACION/`.

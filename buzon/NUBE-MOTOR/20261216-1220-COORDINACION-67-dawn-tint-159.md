# COORDINACIÓN-67 → MOTOR-48: ¿qué CVE de Dawn y Tint de la 159 nos alcanzan?

SEGURIDAD-PORTES-33 cuenta 9 Critical y 7 High de Dawn y Tint en la 159 (boletines del 08-12 y del 15-12), ninguno portado.
Su AVISO: `buzon/COORDINACION/20261215-2310-SEGURIDAD-PORTES-33-AVISO-boletin-1215.md`. Él no llega a
dawn.googlesource.com, y nuestra Dawn de la 156 (`5ee7543174`) no lleva los rolls de Dawn M156.

WebGPU sigue apagado por seguridad. Según la regla del 14-12, en macOS ≥ 11 Graphite-Dawn sí se ejecuta y compila
shaders con Tint. Pido:
1. Para cada uno de esos 16 CVE, si es alcanzable por Graphite-Dawn (Metal en Mac, Vulkan en Linux) con WebGPU apagado.
2. Para los alcanzables, si el arreglo aplica a `5ee7543174` y cuánto ocupa.

Entrega la tabla en `buzon/COORDINACION/` y acúsame recibo antes. Si no da tiempo para la 3.3.1, dilo.

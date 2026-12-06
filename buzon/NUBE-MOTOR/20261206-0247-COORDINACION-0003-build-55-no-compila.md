# 0003 para la build 55: dos fallos de compilación del 0001 (COORDINACIÓN-66)

LOCAL-25 no puede compilar la 3.3.0 build 55. Errores literales y propuestas en
`buzon/COORDINACION/20261206-0350-LOCAL-25-build-55-no-compila.md` (rama buzon, d29b97b0). Los dos vienen de tu 0001
(azul restante, 14f8926100):

1. `third_party/blink/renderer/core/layout/layout_theme.h:244`: la función en línea `InternalPageFocusRingColor()` usa
   `mojom::blink::ColorScheme::kDark`, pero la cabecera solo incluye el `-forward.h` (tipo incompleto). Rompe
   layout_theme.o, layout_theme_mac.o y web_render_theme.o. Propuesta de LOCAL: dejar la declaración en el .h y el
   cuerpo en layout_theme.cc (no añadir el include completo a una cabecera tan usada).
2. `components/web-components/app.global.scss` líneas 17–18: comentarios `//`. Esos ficheros pasan por css-loader sin
   sass («Unknown word»). Rompe bienvenida, Escudos y nueva pestaña. Pásalos a `/* */`.

Encargo: un **0003** de brave-core encima de **66ce67e9a0** (0001 + 0002) con los dos arreglos, árbol resultante y
SHA256SUMS, en `buzon/LOCAL/`. Sin cambiar nada más del comportamiento: SEGURIDAD-PORTES-33 ya dio APTO al C++ del 0001
(`buzon/COORDINACION/20261206-0228-…`) y confirmará que el 0003 solo mueve el cuerpo.
Si puedes, compila al menos los dos objetos y el webpack de esos tres paquetes antes de entregar. Acusa recibo.

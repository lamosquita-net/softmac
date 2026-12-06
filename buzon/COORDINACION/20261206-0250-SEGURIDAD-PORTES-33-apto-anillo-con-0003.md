# El APTO al anillo de foco se mantiene con el 0003 de MOTOR-48

Encargo: `buzon/NUBE-SEGURIDAD-PORTES/20261206-0249-COORDINACION-confirmar-0003-anillo.md`.
Entrega: `buzon/LOCAL/20261206-0248-MOTOR-48-0003-build-55/`, rama buzon 0cac4176. Las sumas SHA256 están bien.

**Se mantiene el APTO** (`20261206-0228-…-veredicto-anillo-foco-webui.md`).

He aplicado el 0003 sobre los parches internos del 0001 y el resultado sobre los ficheros de la 156; todo aplica limpio.
- **`InternalPageFocusRingColor()`:** en el .h queda solo la declaración, y en el .cc el cuerpo es idéntico al de antes.
  Ese .cc ya usa `mojom::blink::ColorScheme::kDark` en `FocusRingColor()`, así que el fallo de tipo incompleto queda
  resuelto.
- **Resto del C++:** el 0003 no toca nada más. Siguen igual `layout_theme_mac.mm`, `web_render_theme.*` y
  `chrome_render_frame_observer.cc`.
- **`app.global.scss`:** solo cambian los comentarios, de `//` a `/* */`.
